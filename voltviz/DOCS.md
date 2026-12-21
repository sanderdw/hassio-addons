# Home Assistant App: VoltViz

## Installation

1. Add the repository to Home Assistant: `https://github.com/sanderdw/hassio-addons`
2. Install the **VoltViz** App
3. Start the App
4. Click **OPEN WEB UI** to access VoltViz via Ingress
5. Connect to Sendspin (For Music Assistant)
6. Press play
7. Select the VoltViz player (automatically visible in Music Assistant after connecting)

Youtube Video: [https://youtu.be/ONP__FHpd-M](https://youtu.be/ONP__FHpd-M)
<source src="https://uto-mix.sanwil.net/install-voltviz.mp4" type="video/mp4" />

## Configuration

| Option | Description |
|--------|-------------|
| **Sendspin URL** (`SENDSPIN_URL`) | (Optional) Internal URL of your Sendspin server for server-side proxying. Example: `http://d5369777-music-assistant:8927` |

## Ingress

This App uses Home Assistant Ingress for seamless integration. Click "OPEN WEB UI" in the app panel to access VoltViz directly within Home Assistant.

### Without Home Assistant

To open VoltViz in a browser that is not logged in to Home Assistant, such as a TV, give it a port
on the app's Configuration tab, under **Network** (select **Show disabled ports**), for example
`8099`. VoltViz then answers on `http://homeassistant.local:8099`, without a login. The port is off
until you set it.

## Sendspin / Music Assistant

VoltViz supports [Music Assistant](https://music-assistant.io/) through [Sendspin](https://www.sendspin-audio.com/).

### Using Music Assistant in Home Assistant

Open VoltViz from the sidebar, keep `./sendspin-proxy/` in the Sendspin dialog and
select **Connect**. VoltViz looks for the stable Music Assistant app first, then the
beta. With Music Assistant 2.11 or later it uses your Home Assistant session for
playback, queue controls and favorites. Earlier versions use the Sendspin proxy
for playback only. After upgrading Music Assistant, restart VoltViz to enable
the extra controls.

Select **Visualize only** for a silent screen. The volume slider controls this
device. Open the speaker button for group volume, speaker delay and **Keep screen awake**.

### Using a different server

Set **Sendspin URL** to the server's internal HTTP or HTTPS address and restart
VoltViz. Keep `./sendspin-proxy/` in the browser so the add-on makes the connection.
An external address takes precedence over local Music Assistant discovery.

Leave **Sendspin URL** empty to disable the add-on proxy. Music Assistant 2.11
or later still works through Home Assistant. For direct access without a Home Assistant
session, enter a server address in the browser.

### Direct connection

Alternatively, click the Sendspin button and enter the server URL directly (e.g. `http://192.168.1.100:8927`). This requires HTTP access from the browser to the server.

## Deep-Link Support

You can link directly to a specific visualizer with custom settings using URL parameters:

| Parameter   | Description                         | Default |
|-------------|-------------------------------------|---------|
| viz         | Visualizer name (e.g. tunnel, polysphere) | halftonepulse |
| sensitivity | Audio reactivity multiplier (0.1–3.0) | 1.0     |
| speed       | Animation speed multiplier (0.1–3.0) | 1.0     |
| hueShift    | Color shift in degrees (0–360)      | 0       |
| scale       | Element scale multiplier (0.5–3.0)  | 1.0     |
| skin        | UI theme: modern, win95, winamp, crt | modern |
| agc         | 1 enables Auto Gain                 | off     |
| aibeat      | 1 enables AI Beat Tracking (extra CPU) | off  |
| style       | Music style: electronic, hard, bass, hiphop, band, chill | auto |
| shuffle     | 1 switches to a random visualizer at an interval | off |
| shuffleTime | Shuffle interval in seconds (15, 30, 60, 120, 300, 600) | 60 |
| shufflePool | Comma-separated visualizer ids to shuffle between | all |
| transition  | crossfade, quickcut or instant      | crossfade |
| sendspin    | Sendspin server URL                 |         |

## More info

- [VoltViz website](https://voltviz.com/)
- [VoltViz GitHub](https://github.com/sanderdw/voltviz)
