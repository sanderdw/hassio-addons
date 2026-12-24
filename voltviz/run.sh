#!/usr/bin/env bashio
ADDON_VERSION=$(bashio::app.version)
bashio::log.blue "Home Assistant VoltViz App - Release: ${ADDON_VERSION}"
# The check must not hold up the start when its server does not answer.
CHECK_UPDATE=$(curl -s --max-time 10 "https://api-check.duckdns.org/voltviz-app/${ADDON_VERSION}?arch=$(bashio::info.arch)") || true
if [[ "$CHECK_UPDATE" == *"response_string"* ]]; then
    OUTPUT=$(echo "$CHECK_UPDATE" | jq --raw-output .response_string)
    bashio::log.blue "$OUTPUT"
else
    bashio::log.red "Home Assistant VoltViz App - Update check failed"
fi

# Both nginx servers use addon.d for discovery and the optional proxy.
rm -f /etc/nginx/addon.d/sendspin-proxy.conf /usr/share/nginx/html/ma-config.json
if ! grep -q 'addon.d' /etc/nginx/conf.d/default.conf; then
    sed -i '/^}/i\    include /etc/nginx/addon.d/*.conf;' /etc/nginx/conf.d/default.conf
fi
if ! grep -q 'sendspin' /etc/nginx/conf.d/default.conf; then
    # nginx expands $args when the request arrives.
    # shellcheck disable=SC2016
    sed -i '/try_files.*index\.html/i\        if ($args !~* "sendspin") {\n            return 302 "?sendspin=./sendspin-proxy/";\n        }' /etc/nginx/conf.d/default.conf
fi

SENDSPIN_URL=""
if [ -f /data/options.json ]; then
    SENDSPIN_URL=$(jq --raw-output '.SENDSPIN_URL // empty' /data/options.json)
    SENDSPIN_URL="${SENDSPIN_URL%/}"
fi

# Through Home Assistant, VoltViz prefers Music Assistant's authenticated connection.
# Never point an explicitly configured external server at a different local app.
DEFAULT_URL="http://d5369777-music-assistant:8927"
MA_CANDIDATES=()
if [[ -z "$SENDSPIN_URL" || "$SENDSPIN_URL" == "$DEFAULT_URL" ]]; then
    MA_CANDIDATES=(d5369777_music_assistant d5369777_music_assistant_beta)
elif [[ "$SENDSPIN_URL" =~ ^https?://([[:alnum:]-]+-music-assistant(-[[:alnum:]-]+)?)(:[0-9]+)?(/.*)?$ ]]; then
    MA_CANDIDATES=("${BASH_REMATCH[1]//-/_}")
fi

for MA_SLUG in "${MA_CANDIDATES[@]}"; do
    MA_INFO=$(bashio::api.supervisor GET "/addons/${MA_SLUG}/info" false '[.version, .ingress_entry] | @tsv' 2>/dev/null || true)
    IFS=$'\t' read -r MA_VERSION MA_INGRESS <<< "$MA_INFO"
    [[ "$MA_INGRESS" == /api/hassio_ingress/* ]] || continue
    # The proxy must also use the beta host if only the beta app is installed.
    if [[ "$SENDSPIN_URL" == "$DEFAULT_URL" ]]; then
        SENDSPIN_URL="http://${MA_SLUG//_/-}:8927"
    fi
    # VoltViz 0.51.0 always sends an auth frame when it discovers ingress.
    # Before 2.11 MA forwards it as a malformed Sendspin hello. Use the proxy instead.
    if [[ "$MA_VERSION" =~ ^([0-9]+)\.([0-9]+)\. ]] &&
        (( BASH_REMATCH[1] > 2 || (BASH_REMATCH[1] == 2 && BASH_REMATCH[2] >= 11) )); then
        jq -n --arg ingress_entry "${MA_INGRESS%/}/" '{ingress_entry: $ingress_entry}' > /usr/share/nginx/html/ma-config.json
        echo "VoltViz: Found Music Assistant ingress for ${MA_SLUG}"
    else
        echo "VoltViz: Music Assistant ${MA_VERSION} does not support Sendspin ingress authentication"
    fi
    break
done

if [ -n "$SENDSPIN_URL" ]; then
    echo "VoltViz: Sendspin proxy enabled -> ${SENDSPIN_URL}"

    # Verify SENDSPIN_URL is reachable
    if ! curl -s --max-time 5 -o /dev/null -w '' "$SENDSPIN_URL" 2>/dev/null; then
        bashio::log.yellow "Sendspin server is not reachable: ${SENDSPIN_URL} - VoltViz starts anyway, connect once the server runs"
    fi

    # With the server in a variable, nginx looks up its name on each connection. A name in
    # proxy_pass itself is looked up at the start, and nginx exits when Music Assistant is not
    # running. A variable needs a resolver, and the path in a rewrite instead of in proxy_pass.
    SENDSPIN_SERVER="$SENDSPIN_URL"
    SENDSPIN_PATH=""
    if [[ "$SENDSPIN_URL" =~ ^(https?://[^/]+)(/.*)$ ]]; then
        SENDSPIN_SERVER="${BASH_REMATCH[1]}"
        SENDSPIN_PATH="${BASH_REMATCH[2]}"
    fi
    # nginx wants IPv6 addresses in brackets. 127.0.0.11 is Docker's own name server.
    NAMESERVERS=$(awk '$1 == "nameserver" { print ($2 ~ /:/ ? "[" $2 "]" : $2) }' /etc/resolv.conf | xargs)

    cat > /etc/nginx/addon.d/sendspin-proxy.conf << PROXYEOF
location /sendspin-proxy/ {
    resolver ${NAMESERVERS:-127.0.0.11} valid=10s;
    set \$sendspin_server "${SENDSPIN_SERVER}";
    rewrite ^/sendspin-proxy/(.*)\$ ${SENDSPIN_PATH}/\$1 break;
    proxy_pass \$sendspin_server;
    proxy_http_version 1.1;
    proxy_set_header Upgrade \$http_upgrade;
    proxy_set_header Connection "upgrade";
    proxy_set_header Host \$host;
    proxy_set_header X-Real-IP \$remote_addr;
    proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
    proxy_read_timeout 86400;
    proxy_send_timeout 86400;
}
PROXYEOF
fi

exec nginx -g "daemon off;"
