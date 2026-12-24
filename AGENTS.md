# Agent guide

Home Assistant add-ons (apps). Most add-ons wrap an upstream Docker image; release updates have
skills in `.claude/skills/` (for example `voltviz-release-update`).

## Ground rules

- Never commit, push or open a PR unless the user asks for it in that turn. In the VoltViz loop
  below, ask once per round ("push and redeploy?") and then run the whole deploy.
- Create branches with `git switch --no-track -c <branch> origin/main`. A branch created from
  `origin/main` with tracking pushes to `main` on a plain `git push`.
- For the user's real Home Assistant instance (its URL, the add-on slugs), read `CLAUDE.local.md`
  when it exists, or ask the user. That file is not in git; save those details there when the user
  agrees. Never write a Home Assistant token to a file.
- After changing a workflow in `.github/workflows/`, run `actionlint` (without arguments it checks
  them all). It also checks the shell in `run:` steps when `shellcheck` is installed. Install both
  with `brew install actionlint shellcheck` if they are missing.
- Every app's workflow uses Home Assistant's builder actions (`prepare-multi-arch-matrix`,
  `build-image`, `publish-multi-arch-manifest`). Each architecture builds on its own runner
  (aarch64 on `ubuntu-24.04-arm`, no QEMU), and the Cosign-signed multi-arch image is
  `ghcr.io/sanderdw/hassio-addons/ha-<app>` (per architecture `<arch>-ha-<app>`). A version
  branch publishes `<version>` and `latest`; `main` skips a version that already exists, so only
  version branches (re)publish. A branch with another name publishes nothing: run the workflow
  on it by hand (`gh workflow run <name> --ref <branch>`) before a merge bumps a version.
- A Dockerfile names its base image as the default of `ARG BUILD_FROM`. Since Supervisor
  2026.04.0 the Supervisor does not pass `BUILD_FROM`, and the builder actions do not either.
- Every app has an AppArmor profile (`apparmor.txt`), worth 1 point of the security rating (8 of
  8). When a new upstream version needs more access, add `complain` to the profile's flags, run
  the app's tests, read what AppArmor would have blocked with
  `./e2e/haos.mjs ssh "journalctl _TRANSPORT=audit -g 'apparmor=\"ALLOWED\"' --no-pager"`, add
  that to the profile and remove `complain` again.
- Add-ons support `aarch64` and `amd64` only. The Supervisor logs a warning for `armhf`, `armv7`
  and `i386` in `config.json`, because Home Assistant no longer supports 32-bit systems.

## End-to-end tests (local Home Assistant OS)

`e2e/` runs Home Assistant OS in a VM (Docker with KVM) with an emulated smart meter on a USB P1
cable (`/dev/ttyUSB0`) and builds add-ons from the working tree. Read `e2e/README.md` first.

The VM is separate from the user's real instance; use it freely. It needs
Docker with `/dev/kvm` and Node 22 or newer, and nothing else.

### Test an add-on

1. `./e2e/haos.mjs up` starts the VM (about half a minute; about 10 minutes on a new disk).
   `./e2e/haos.mjs status` shows whether it runs and which add-ons are installed.
2. Run the add-on's test file: `./e2e/haos.mjs test e2e/tests/dsmr-reader.test.mjs`. Without a
   file, `test` runs everything in `e2e/tests`.
3. For an add-on without a test file, or to look at it yourself: `./e2e/haos.mjs install <add-on dir>`
   builds it from the working tree and installs it as `local_<slug>`. Then configure and start it
   through the Supervisor API (helpers below) or in Home Assistant at http://127.0.0.1:18123
   (user `e2e`, password `e2e-password`).
4. Keep the VM running between runs within a task, but always stop it with `./e2e/haos.mjs down`
   when you are done with it, before you report back. `down` keeps its disk, so the next `up`
   takes about half a minute; `reset` deletes the disk.

Every add-on has a test file in `e2e/tests/`. A file reinstalls its add-on, stops the add-ons it
does not need and leaves its own running.

| Add-on | Test file | What it needs in the VM |
| --- | --- | --- |
| `dsmr_reader` | `dsmr-reader.test.mjs`, and `dsmr-reader-mqtt.test.mjs` for the `MQTT_HOME_ASSISTANT` option | TimescaleDB. The MQTT test removes and installs the Mosquitto broker app and Home Assistant's MQTT integration. |
| `dsmr_datalogger` | `dsmr-datalogger.test.mjs` | DSMR Reader as its API server (`startDsmrReaderAsServer()` in `e2e/lib/dsmr-reader.mjs`). |
| `metabase` | `metabase.test.mjs` | TimescaleDB. Its port is off by default; the test opens host port 7778, on http://127.0.0.1:17778, ingress at http://127.0.0.1:18123/app/local_metabase. It uses 1.3 GB of the VM's 4 GB. The fonts and the pin map through ingress need a browser check (see Metabase below). |
| `voltviz` | `voltviz.test.mjs` | Music Assistant (`ensureMusicAssistant()`). Its port is off by default; the tests give it host port 7777. The visualizer in the browser is not covered. |

### Before a release

The release skills run the add-on's test files on the release branch:

- If a test fails, stop: report the failing test and the add-on's log, and do not publish.
- Read the add-on's and the Supervisor's log (see Read the logs) and report every warning that is
  not listed there. A new upstream version can add one.
- If the VM cannot run (no Docker or `/dev/kvm`), say so and ask the user before publishing
  untested.
- Put the results in the PR body.

### Read the logs

- An add-on: `./e2e/haos.mjs ha apps logs local_<slug> --lines 2000` (`logs <slug>` follows it).
- The Supervisor: `./e2e/haos.mjs ha supervisor logs --lines 5000`. It logs add-on problems that
  the add-on's own log does not show: deprecated `config.json` values, exit codes after a stop,
  start timeouts.
- The logs span every test run since the VM started. Compare timestamps with the last
  `Build local/amd64-addon-<slug>:<version> done` line in the Supervisor log before you blame the
  current build.
- Warnings that the tests cause on purpose, or that come from outside this repository:
  - `No valid ingress session`: the test "refuses a visitor without an ingress session".
  - `Update check failed` on every start: the VM never reaches `api-check.duckdns.org`, which
    counts add-on starts as usage (`refuseUpdateServer()` in `e2e/lib/vm.mjs`).
  - `Home Assistant has no MQTT service` from DSMR Reader: the MQTT test starts it without Mosquitto.
  - `could not open port /dev/ttyUSB0` and DSMR Datalogger exit code 1: the cable was unplugged.
  - `App DSMR Datalogger exited with non-zero exit code 1` in the Supervisor log, with
    `DATALOGGER_NETWORK_PORT` in the app's log: the test "stops with an error that names the
    missing network port".
  - `Connection refused` to `local-dsmr-reader` from DSMR Datalogger: the next test file stopped
    DSMR Reader before the Datalogger.
  - `Ingress error: Cannot connect to host …:8099` once, seconds after Metabase starts: the test
    asks ingress for the starting page before nginx listens.
  - `Sendspin server is not reachable` and `d5369777-music-assistant could not be resolved` from
    VoltViz: the test starts it without Music Assistant.
  - `TimescaleDB did not handle SIGTERM (exit code 143)`: a test stopped the store add-on, which
    then shows "error".
  - `No API token provided for /core`: Music Assistant starting.
  - `Can't update PulseAudio data`: the VM has no sound.
- Warnings in DSMR Reader's own log that need no fix, from its base image:
  - `Could not chmod /dev/ttyUSB0 to 666`: the Supervisor mounts `/dev` read-only. The add-on
    runs as root, so it reads the cable anyway.
  - `defining user bundles in /etc/s6-overlay/s6-rc.d is deprecated`
  - `DJANGO_ALLOWED_HOSTS not set, defaulting to '*'`: Ingress needs `*`.
  - `Default DSMRREADER_ADMIN_PASSWORD detected` and `Default DJANGO_SECRET_KEY detected`: the
    add-on's default options.
- To read a base image's own scripts: `docker create --name base <image>`, then
  `docker cp base:/etc/s6-overlay <dir>` and `docker rm base`.

### Write a test file

Add `e2e/tests/<add-on>.test.mjs`. Tests use Node's test runner (`node:test`, `node:assert/strict`)
and no packages. The order that works:

1. In `before`: `requireVm()`, `waitForSupervisor()`, `stopOtherAddons([<slugs to keep>])`,
   install what the add-on depends on (`ensureTimescaleDb(['<database>'])`,
   `installStoreAddon(slug, repositoryUrl)`), then `uninstallAddon('local_<slug>')` and empty its
   data, so every run starts the same.
2. `installLocalAddon('<add-on dir>')`, then `configureAddon(slug, { boot: 'manual', options: {…},
   network: { '<port>/tcp': 7777 } })`. Options replace the stored ones.
3. Start it with `secondsToStart(slug, ready)`: it restarts the add-on, waits until `ready()` is
   true and returns the seconds that took. It fails at once when the add-on stops with an error.
4. Assert on what a user would see: the add-on's HTTP API on `addonUrl(7777)`, its pages through
   ingress with `openIngress(info.ingress_url)`, rows in the database with `psql()`, files with
   `addonExec()`. On a failure, add `addonLogs(slug)` to the error message.

5. Start it once more inside `withServerUnreachable(UPDATE_SERVER, …)`: every add-on here asks
   `api-check.duckdns.org` for a newer version at its start, and must start without an answer.
6. Assert `stateAfterStop(slug)` is `stopped`. Home Assistant shows "Error" after a stop when the
   container exits with another code than 0 (Java: 143) or is killed after the stop timeout (137).

The helpers are in `e2e/lib/`: `vm.mjs` (`ssh`, `supervisor`, `waitFor`, `addonUrl`, the P1 cable),
`addons.mjs`, `homeassistant.mjs` (`openIngress`, `callWS`, `haApi`, adding a discovered
integration), `timescaledb.mjs`, `dsmr-reader.mjs`, `music-assistant.mjs` and `mosquitto.mjs`.

### The smart meter and faults

- The meter sends one DSMR 5 telegram per second on `/dev/ttyUSB0`. Each value is a function of
  the timestamp: `readingAt(unixSeconds)` in `e2e/p1/telegram.mjs` gives what the meter sent, so a
  test compares stored values exactly.
- Pull the cable out and plug it back in with `unplugP1Cable()` and `plugP1Cable()`, or
  `./e2e/haos.mjs usb unplug|plug`.
- The meter also sends its telegrams on TCP port 2001. Add-ons cannot resolve its name `p1`: use
  the address from `p1Address()`.
- Make a server on the internet unreachable for add-ons with `withServerUnreachable(hostname,
  action)`. By hand: `./e2e/haos.mjs ssh 'iptables -I FORWARD 1 -d <ip> -j DROP'`, and remove the
  rule with `-D FORWARD` afterwards.
- The update server `api-check.duckdns.org` counts every add-on start as usage. The VM refuses
  it on `up`, `install` and in every test file (`refuseUpdateServer()`); never let a test reach
  it.

### Pitfalls

- An add-on with a Docker health check stays in state `startup` until that check passes, which
  can be minutes after it answers. Wait for the add-on's own answer first, then for `started`.
- The Supervisor waits 120 seconds for a start. A slower start still succeeds but logs a timeout,
  so measure the start time in the test.
- Set `boot: 'manual'` on add-ons under test. An add-on with `boot: 'auto'` starts with the VM and
  can hold up `./e2e/haos.mjs up`.
- Only host ports 7777 to 7779 of add-ons are forwarded, to 17777 to 17779 on this machine.
  DSMR Reader and VoltViz both get 7777 from their tests: stop one before starting the other by
  hand, or the start fails with "port 7777 is already in use".
- To see what the user sees, open http://127.0.0.1:18123/config/app/local_<slug>/info in the
  chrome-devtools browser (user `e2e`, password `e2e-password`).
- For a start that takes longer than a minute, block the add-on's database for 70 seconds with
  `withServerUnreachable(<ip_address of the database add-on>, …)`. `docker pause` does not work
  for this: Docker marks a paused container unhealthy.
- Containers are named `app_<slug>` on the current Supervisor (`addon_<slug>` on older ones). Use
  `containerName(slug)`, `addonExec()` and `addonLogs()` instead of a fixed name.
- The staged copy has no `image` in `config.json`, so the Supervisor builds the working tree's
  Dockerfile instead of pulling the published image.
- Test files run one after another, because they share the VM. Two add-ons that read the P1
  cable at the same time each get parts of a telegram, so stop the other one first.
- An option that has a default cannot be removed: leaving it out of `options` brings the default
  back. Set it to an empty string instead (VoltViz's `SENDSPIN_URL`).
- `newestReadingAge()` and other database checks need the add-on's tables: wait for the add-on to
  be ready before the first query.

## Release announcements

`announcements/<app directory>/<version>.md` is the post for the app's thread on the Home Assistant
forum. After a release is merged, the workflow "Announce" waits for the app's workflow on `main` and
posts the file as `sanderdw`. Merging the PR approves the text. No file for the version in
`config.json` means no post.

- Write one when a release has something users notice or must do: new features or visualizers, a
  fix they ran into, a changed default. Skip releases with only small fixes or dependencies; the
  next announcement covers them.
- Cover everything since the previous announcement, not only the last version. The newest file in
  the app's directory is that one, unless the thread has a newer post.
- First line: `**{date}: VoltViz v0.53.0**`. The script fills in the date. The app's own version
  comes first, and the upstream version may follow: `**{date}: Metabase App v1.9.0, Metabase 0.67.1**`.
- Write for users. What they must do before or after the update comes first. Say what they see or
  can do, not how it works: no internals, dependencies, measurements or developer fixes. End with a
  link to the full changelog. Follow the existing files.
- An image, such as a collage of new visualizers, goes next to the file as
  `announcements/voltviz/0.53.0.jpg`, with
  `![New visualizers](https://raw.githubusercontent.com/sanderdw/hassio-addons/main/announcements/voltviz/0.53.0.jpg)`
  in the text. VoltViz has a preview of every visualizer in `src/images/previews/`.
- Check that instructions work from the version people have now, not only from the last release.
- Show what would be posted with `node announcements/announce.mjs --dry-run`. A PR that changes
  `announcements/` does this too; the text is in the summary of its "Dry run" job.
- After the merge, check that the run of "Announce" succeeded, and give the user the link to the post.
- A failed post does not affect the release. Rerun the failed job, or run "Announce" by hand with
  **dry_run** off. A version that is already in the thread is never posted twice.
- `HTTP 403` with "Just a moment..." is the forum's Cloudflare bot check, which blocks some of
  GitHub's servers. Rerun the job once; it gets another server. If that fails too, ask the user to
  post from this machine: on an up-to-date `main`, `set -a; . ./.env; set +a`, then
  `node announcements/announce.mjs <app>`. Do not work around the check.
- The API key is the secret `DISCOURSE_USER_API_KEY` of the GitHub environment `forum`, which only
  allows `main`, and is in `.env` for local use. It can post, edit and delete as the user: never
  print it, and never post without `--dry-run` from this machine unless the user asks for it.

## Metabase through ingress

`metabase/rootfs/etc/nginx/` serves Metabase on ingress port 8099; Metabase's own port 3000 is
not changed. nginx rewrites `<base href>`, allows Home Assistant's frame, keeps the session
cookie below the ingress path and drops `X-Metabase-Embedded`: in a frame Metabase otherwise
makes a session for frames on other sites, which refuses requests without an anti-CSRF header,
such as the `<img>` tiles of pin maps. `ingress.js` points the two links that ignore
`<base href>` below the ingress path: the Lato fonts (`/app/fonts/`) and the pin-map tiles
(`/api/tiles/`). Do not set `MB_SITE_URL`: its path would apply to port 3000 as well.

In a frame, Metabase hides its gear menu (Admin settings), search and "New"
(`isWithinIframe()`). nginx serves Metabase's main bundle as `ingress/app-main.*.js`, with
`return window.self!==window.top` replaced by `return false`. The separate path keeps browsers
from reusing a copy without that change: Metabase's ETag stays the same. The e2e test fails when
a new Metabase version no longer has that exact check.

A Docker health check on `/api/health` keeps the app in state `startup` until Metabase answers,
so Home Assistant shows "Open web UI" only then (it needs state `started`). The Supervisor's
start request waits for that check, so time the add-on's own script from Docker's log
timestamps, not from the start request. Until port 3000 answers, nginx shows
`starting.html` (status 503, reloads itself) instead of "502 Bad Gateway".

After a new Metabase version, check in the chrome-devtools browser: open Metabase in Home
Assistant (http://127.0.0.1:18123/app/local_metabase, Metabase login `e2e@example.com`,
`e2e-Password-1` after the test), open the x-ray "A look at Accounts" of the sample database and
check that the gear menu with Admin settings, search and "+ New" are there, that the Lato fonts
and the pin map "By coordinates" load, and that no request leaves the ingress path. The `onerror` Content-Security-Policy errors in the console come from Metabase
itself; they appear on port 7778 too.

Browsers keep cookies per host, not per port: a login on http://127.0.0.1:17778 is also sent to
ingress on port 18123. Use a separate browser context for each, or the result is mixed.

## VoltViz: where things live

- The app (React, Vite, Tailwind, Sendspin, Music Assistant controls) lives upstream in
  `~/git_personal/voltviz` (github.com/sanderdw/voltviz). Make feature and UI changes there.
- `voltviz/` here only wraps `ghcr.io/sanderdw/voltviz:<version>`. `run.sh` sets up the Sendspin
  proxy (`./sendspin-proxy/`) and writes `ma-config.json` (Music Assistant's ingress entry).
- Upstream's workflow "CI" publishes the images. A push to `main` with a new `package.json` version
  releases it: `ghcr.io/sanderdw/voltviz:X.Y.Z`, `X.Y.Z-ha` and a GitHub release. Those tags never
  change afterwards. Version branch `X.Y.Z` publishes only the release candidates `X.Y.Z-rc` and
  `X.Y.Z-rc-ha`.
- Here `voltviz-X.Y.Z` publishes the Cosign-signed `ghcr.io/sanderdw/hassio-addons/ha-voltviz:X.Y.Z`
  (multi-arch; per-arch `{arch}-ha-voltviz`) with Home Assistant's builder actions (workflow
  "VoltViz"). The base image is `ghcr.io/sanderdw/voltviz:<config.json version>-ha`. On `main` the
  workflow skips versions that already exist, so only version branches (re)publish.

## VoltViz fix-and-verify loop

1. **Reproduce**, live when possible (see Live checks). Otherwise read the source at the pinned
   versions: Music Assistant server, `aiosendspin`, `node_modules/@sendspin/sendspin-js`.
2. **Fix upstream.**
   - Every skin key must exist in all four skins in `src/skins.ts` (modern, win95, winamp, crt).
   - For on and off states, use complete alternative class strings, not a base class plus an
     override for the same property. Tailwind's CSS order decides, not the class order.
   - Keep logic in SDK-free modules with vitest tests (`tests/unit/`).
   - Test the UI with Playwright through the dev-only hook `window.__voltvizSendspin`
     (`src/app/sendspinDev.ts`), which fakes Sendspin and Music Assistant.
3. **Verify upstream.** Run `npm run lint`, `npm run test:unit`, `npx playwright test` and
   `npm run build`. Then run `grep -r __voltvizSendspin dist/`: it must find nothing. Check
   visually with the chrome-devtools browser against `npx vite --port 3200`, in all four skins
   (`?skin=`) and at phone width.
4. **Version and changelogs.** A released version never changes, so a fix goes in the next version:
   work on upstream's version branch `X.Y.Z` with that version in `package.json`. Add the change to
   the upstream `CHANGELOG.md` entry for that version. The release skill copies it to
   `voltviz/CHANGELOG.md` here.
5. **Ask**, then commit and push the upstream version branch. Wait for its workflow "CI"
   (`gh run list -R sanderdw/voltviz --branch X.Y.Z`, then `gh run watch <id> --exit-status`). It
   publishes the candidate `ghcr.io/sanderdw/voltviz:X.Y.Z-rc-ha`.
6. **Build the add-on's candidate.**
   - First round: create `voltviz-X.Y.Z-rc` from `origin/main`, set `version` in
     `voltviz/config.json` to `X.Y.Z-rc`, run `e2e/tests/voltviz.test.mjs`, then commit and push.
     The workflow "VoltViz" publishes `ha-voltviz:X.Y.Z-rc` and leaves `latest` alone.
   - Next rounds: run `gh run rerun <id>` on the latest "VoltViz" run of that branch and watch it.
     An upstream push alone does not rebuild the add-on.
   - Never merge this branch: `main` would offer the candidate to every user.
7. **Install the candidate** in Home Assistant from that branch (snippet below). It is a separate
   app next to the released VoltViz, which keeps running with its own settings. In the next rounds
   reinstall it: the version stays the same, and a restart keeps the old image. Then check that the
   served `assets/index-*.js` changed.
8. **Live check** the fix on the real instance, then clean up: stop playback, close test pages.
9. **Report** what changed, what was verified live, and what was not. Tell the user to reload
   VoltViz, since a reinstall restarts it.
10. **Release** when the user asks for it: merge upstream's version branch, which publishes `X.Y.Z`,
    then follow the skill `voltviz-release-update`. Afterwards uninstall the candidate, remove its
    repository and delete the branch `voltviz-X.Y.Z-rc`.

## Live checks (chrome-devtools MCP browser)

The user logs in to Home Assistant once in that browser. From a Home Assistant page:

```js
const hass = document.querySelector('home-assistant').hass;
const call = (endpoint, method = 'post', data) =>
  hass.callWS({ type: 'supervisor/api', endpoint, method, ...(data ? { data } : {}), timeout: null });
const REPO = 'https://github.com/sanderdw/hassio-addons#voltviz-X.Y.Z-rc';
// First round: add the branch as an app repository
await call('/store/repositories', 'post', { repository: REPO });
const repo = (await call('/store/repositories', 'get')).find((r) => r.source === REPO).slug;
const slug = `${repo}_voltviz`;
// Next rounds: remove the previous candidate first, with its settings
await call(`/addons/${slug}/uninstall`);
// Every round
await call(`/store/addons/${slug}/install`);
await call(`/addons/${slug}/options`, 'post', { boot: 'manual' });
await call(`/addons/${slug}/start`); // ingress answers 502 for the first seconds
const { ingress_url } = await call(`/addons/${slug}/info`, 'get');
// After the release
await call(`/addons/${slug}/uninstall`);
await call(`/store/repositories/${repo}`, 'delete');
```

- **Open VoltViz** at `<ingress_url>?sendspin=./sendspin-proxy/` and click Connect. This browser's
  VoltViz identity is a test player in Music Assistant. Reuse it (keep its localStorage) instead
  of creating new players.
- **Silent playback:** pass `initScript` to `navigate_page` so every media element plays muted:
  `const p = HTMLMediaElement.prototype.play; HTMLMediaElement.prototype.play = function () { this.muted = true; return p.call(this); };`
- **Phones:** use `emulate` with a phone viewport and an Android user agent. The Sendspin SDK
  plays differently on Android and iOS user agents, and Chrome's device toolbar sends one.
- **Music Assistant's API:** open a WebSocket to `<ingress_entry>ws` (from `<ingress_url>ma-config.json`).
  The command reference is at `http://<music-assistant-host>:8095/api-docs/commands.json`.

## Known pitfalls

- Over `http://`, browsers have no `navigator.mediaDevices` (no microphone or screen capture) and
  no WebCodecs. Sendspin still works: it falls back to FLAC or PCM.
- On Android the Sendspin SDK plays straight to the AudioContext, not through VoltViz's audio
  element. VoltViz taps the SDK's output gain node instead (`src/audio/sources/sendspinOutput.ts`).
- Music Assistant links images on its own port (`http://<host>:8095/imageproxy/…`). Load them
  through ingress (`<ingress_entry>imageproxy/…`), or they fail on https pages and away from home.
- Music Assistant 2.10 sends shuffle and repeat over Sendspin only with the next track. Inside the
  add-on, its queue (`queue_updated` events) is the source.
