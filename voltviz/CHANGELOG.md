# Changelog

## [0.52.1] - 2026-12-24

- VoltViz now also starts when Music Assistant is not running or not installed. Before, it stopped with an error, for example after a reboot. You can connect as soon as Music Assistant runs, without restarting VoltViz.
- The previews of **Split Flap**, **Ink Marbling** and **Event Horizon** no longer have a gray bar at the top.

## [0.52.0] - 2026-12-23

- Choose the look, colors and figures of many visualizers in **Settings**. Uploading your own image or logo has moved there too.
- Seven new visualizers:
  - **Ferrofluid**: glossy magnetic liquid rises in spikes to the music and falls flat on a drop.
  - **Nixie Clock**: glowing neon tubes show the time, dance to the music and spell the title of a new song.
  - **VU Meter 3D**: two glowing VU meters behind glass.
  - **Split Flap**: a rattling departure board that announces your track.
  - **Ink Marbling**: kicks drop ink on water, and every song leaves its own pattern.
  - **Event Horizon**: a burning black hole that bends space on every kick.
  - **Code Rain**: glowing code falls onto black water and freezes in mid-air on a drop.

## [0.51.0] - 2026-12-21

- **Sendspin** syncs by default. Adjust device and group volume separately or choose **Visualize only** for silent playback.
- **Music Assistant 2.11+** connects faster and keeps group queues, covers and favorites in sync.
- Skip 15 seconds, play a track next, edit the queue or control playback from the lock screen.
- **VU Meter**, **Data Dashboard** and other visualizers respond better to loud music.
- **Radio** keeps station names from Webradiostreams.nl playlists.

## [0.50.0] - 2026-12-20

### Audio and playback
- Choose **Local File** or **Radio** from the audio source menu, which also includes Sendspin, System Audio and Microphone. Switch sources without losing your visualizer or settings.
- Local files play in their original format. VoltViz prepares beat and drum timing on your device and processes long tracks in chunks to use less memory. Seek on the waveform, adjust **Settings → Visual timing** or skip preparation for live analysis.
- Radio supports direct streams and M3U and PLS playlists. You can save and rename stations on this device.
- Collapse the Local File, Radio or Sendspin player to a tab showing the current track or station.
- Sendspin loads when you open the connection dialog. Bare server names now use HTTPS. The add-on’s relative proxy address and explicit HTTP and WebSocket addresses still work.
- Turn off **Settings → Sendspin artwork** to hide covers in visualizers while keeping them in the player. Uploaded backgrounds stay in place.

### Interface
- Choose a visualizer before starting playback. To shuffle, select at least two visualizers in the picker, choose an interval and select **Start shuffle**. Stopping shuffle clears the selection and keeps the current scene.
- **Settings → Camera view** lets you select an angle, hold the current view or return to automatic cuts. VoltViz remembers each scene’s view as you switch or shuffle. Shared links include the view and artwork settings.
- The Modern skin uses Plus Jakarta Sans and an animated record behind the source chooser. You can pause the record, and it stays still with reduced motion enabled.
- The phone header groups the source and visualizer controls together. **Hide UI** now hides the version number too.

### Visualizers added or updated
- **Arc Loom** weaves the waveform into glowing threads, and **Hex Tide** sends ripples across glass columns.
- Five more scenes join the picker with **Smoke Rings**, **Fault Cathedral**, **Eclipse Rings**, **Pendulum Wave** and **Prism Bloom**.
- **Cymatics Sand Plate** adds a tongue drum, vinyl record and glass radio dial alongside the violin. **Kintsugi** can show the current Sendspin cover beneath the glaze and gold repairs.
- **Tesla Coil** keeps your chosen flash colour through drops.

## [0.40.0] - 2026-12-16

### Changed
- Fireworks Show adds reflections on water, rings on snares, double bursts on strong downbeats and golden willows on sustained notes.
- Moss Ball, Trails Stream, Sheet Music, Sungalizer, Inside Quantum, Anunaki Sphere, Hex Globe and 3D Equalizer have updated visuals and picker previews.
- Disney Drone Show brings back the golden Mickey silhouette, castle, heart and fairy dust spiral alongside the moth, seed and orchid over the lake.
- The two maps are now called Dutch Grid and Dutch Grid Classic. Existing links still work.

### Fixed
- Blur Image now follows the current Sendspin cover. If you upload your own background, it stays in place across track changes.
- Blur Image, Background Image, Glitch Background and Vinyl show the standard cover when artwork is missing or fails to load.
- Halftone Pulse and Particles Stream retry unavailable artwork when it returns later in the queue.

## [0.39.0] - 2026-12-12

### Added
- Liquid Smoke draws swirling smoke rings that move with the music.

### Changed
- Audio analysis uses less CPU and responds faster in browsers that use the fallback audio processor.
- Rebuilt Tunnel, Circular, Cosmic Particles, Cyber Grid Canvas, Fluid Smoke, Disney Drone Show, Cyber City and Defqon Mainstage.

### Fixed
- Caustics Pool and Kinetic Pin-Mirrors could freeze on a drop.
- Circular crossfades could stall on slower GPUs.
- Steady bass and soft chords triggered too many kick effects. The Acoustic, chill, ballads setting now applies stricter checks.
- Enabling AI Beat Tracking during playback could shift the beat.

### Removed
- Psychedelic Skull. Existing links open the default visualizer.

## [0.38.0] - 2026-12-11

### Added
- **Cymatics Sand Plate**: 262,144 simulated grains of sand on a plate that is being played (raw WebGL2). The figures are the solved vibration modes of real free plates (Ritz's method): a brass square, a black lacquer disc, a glass hexagon on a light table and the spruce top of a violin. The pitch picks the figure and the bar switches it, kick and snare send a ring through the plate that throws the sand up, and a drop empties the plate in slow motion and puts the lights out, so that only the moving sand glows. `?plate=`, `?shot=`, `?figure=` and `?dark=1` hold a plate, a camera, a figure and the dark.
- **Kintsugi**: a glazed plate that breaks on the beat and is mended with gold (raw WebGL2). Every hit cuts real shards out of the plate, gold flows after the crack, the snare flashes through the seams, the hi-hat lets crazing creep through the glaze and the bass tips the loose shards. Lost shards come back as solid gold or as a piece of another pot. When the plate is full, the song changes or the music stops, fresh glaze pours over it. `?damage=0..1` starts with a mended plate, `?glaze=celadon|ink|oxblood` holds a glaze.
- **Caustics Pool**: light that is really refracted by simulated water (raw WebGL2). The music shapes the water, and the water draws with light. Ridges and standing waves in the surface work as lenses, so the floor shows mandalas that snap into focus on the beat, flowers, spirals, the spectrum as rings and the waveform with its past behind it. The kick drops into the water, the snare chops it, hi-hats are rain, and left and right send waves from their own edge. A drop is one huge splash in slow motion whose wave carries the next colours outwards. Seven shots above and below the surface, seven drawings, six looks; `?shot=`, `?figure=`, `?look=` and `?drop=1`.
- **Murmuration**: 65,536 starlings over a Dutch polder at dusk that move as one animal and hear the music (raw WebGL2, flocking on the GPU). The flock flies along a path that is written while the music plays, so its body is the last ten seconds of the song: the tune lifts and bends it, loudness widens it, bass pulls it into a dark, tight mass. Each bird keeps the speed of its neighbours and its distance in the crowd; dark folds and light veils come from the sheet itself. A kick is a falcon strike that runs through the flock as a wave, the snare splits it, hi-hats make the edges flutter, a drop blows it up into a ball that swirls back into shape while the evening jumps ahead. The flock grows with the arrangement, and in silence it funnels down into the reeds. Six moments from the last sun to moonlight and dawn, a mill, ditches and flooded fields that mirror the birds, six shots; `?shot=`, `?sky=` and `?form=` hold one.
- **Lamp Theatre**: a shadow puppet stage lit by a single flame where the puppets play the track (raw WebGL2). Jointed puppets of cut and dyed leather between a lamp and a cloth. The shadows are really projected from the flame, so a puppet at the cloth is sharp and one near the lamp is huge and soft. A hare drums the kick, an elephant strikes the gong, a fox plays the lute, a dancer moves to the beat, a crane and a dragon fly. The cast grows with the arrangement, a drop sends all of them towards the lamp and changes the set, and in silence only a moth circles the flame. Four sets, eight shots; `?act=`, `?shot=` and `?cast=1..5`.
- **Kinetic Pin-Mirrors**: a wall of 5,152 mirrors on springs that draws with light in the dark (raw WebGL2). Every mirror throws its own patch of light, at the angle it really has. Together they draw a ring, a star, the live spectrum or the waveform on a floor of black glass, or aim at the lens and blaze. Two colours flow across the wall. The kick strikes it from behind and the wave runs through mirrors and drawing alike, the snare snaps the rows like a venetian blind, and on a drop all light meets in one point before it runs out as a ring. Nine shots, fourteen drawings, six looks; `?shot=`, `?figure=`, `?look=` and `?focus=1` hold one.
- **Tesla Coil**: a concert for two coils in a hall with an organ (raw WebGL2). The concert hall is a real model with an organ, balconies and a chandelier, lit by the lightning itself: physically based materials, bolts that are reflected in polished chrome and brass, shadows through the haze, a wet stage that mirrors everything, depth of field and temporal antialiasing. Two coils play the left and right channel, the string between them is the live waveform, and every kick takes its current for a strike to earth with a burst of sparks. Nine shots change on the bar. A drop strikes the lens and blows the fuses, so that for a moment only the lightning lights the hall. `?shot=` and `?gas=` hold a shot and a colour.

### Changed
- **Kinetic Pin-Mirrors** is now the default visualizer (was Halftone Pulse).

## [0.37.0] - 2026-12-08

### Changed
- **Pulsar, Oscilloscope, Daybreak and Blob Tracker now render with WebGL2 instead of WebGPU**, so they work on plain-http pages (a self-hosted VoltViz or Home Assistant at an `http://` address), in Firefox and on browsers without WebGPU. They look the same: with the same seed and audio, Pulsar, Daybreak and Oscilloscope render pixel-identical frames to the WebGPU versions, and Blob Tracker differs only by the frame-to-frame jitter its tracker already had. They are also faster: less GPU time per frame in every scene measured (Blob Tracker about 4×), and less CPU time per frame. The picker no longer tags them "(WebGPU)".
- **Oscilloscope stays phosphor green.** It no longer swaps to a blue, cyan or amber tube now and then on a mode change; the colour only changes with the hue setting (or `?phosphor=`).
- **Fourteen heavy visualizers are faster and look the same.** The same frames render with less wasted work per pixel or per frame (skipped back faces, buildings and steps that cannot add anything, per-frame constants moved out of the shaders, one draw instead of hundreds, repainting only what changed). With the same seed and audio, every frame checked matches the old one to within a couple of colour levels on at most a few pixels. GPU + CPU time per frame at 1920×1080 on an Intel N-series laptop GPU:

  | Visualizer | Before | After |
  |---|---|---|
  | Fractal Orb | 174 ms | 53 ms |
  | Cyber City | 103 ms | 61 ms |
  | Inside Quantum | 80 ms | 71 ms |
  | Laser Show | 62 ms | 24 ms |
  | Shambhala | 53 ms | 49 ms |
  | Holo Blinds | 42 ms | 33 ms |
  | Aurora Waves | 39 ms | 32 ms |
  | Anunaki Sphere | 32 ms | 22 ms |
  | Aurum Leaf | 30 ms | 14 ms |
  | Trails Stream | 28 ms | 24 ms |
  | Hex Globe | 18 ms | 8.6 ms |
  | MS Defrag | 14 ms | 0.3 ms |
  | Glitch Databend | 11 ms | 6.5 ms |
  | CRT Terminal | 10.4 ms | 10.1 ms |
- Technical: the app calls Home Assistant's Supervisor on its own Unix socket instead of over the network with a token, and no longer gets that token. Newer Supervisors warn about apps that still use the network, which will stop working in a future release.

## [0.36.1] - 2026-12-02

### Changed
- Updated dependencies: `@sendspin/sendspin-js` 6.1.0 (keeps buffered audio before `from_timestamp` on `stream/clear` so replacing the next track no longer silences the end of the current track), `nginx` 1.31.10 (`CVE-2026-132779`).
- Sendspin URL dialog and visualizer picker now use the native `<dialog>` element (light-dismiss on backdrop click, Escape/back-gesture dismissal, focus containment and restoration).
- Technical: bashio 0.20.0.

### Fixed
- Pressing Enter in the Sendspin URL dialog while composing text with an IME no longer submits prematurely.
- The CRT skin's flicker animation now respects `prefers-reduced-motion`, and retro skin range sliders now render consistently in Firefox with visible keyboard focus outlines.

## [0.36.0] - 2026-11-23

### Changed
- **Breaking:** port 8099 is off by default. Open VoltViz in Home Assistant (**Open web UI** or the sidebar). To keep opening it without Home Assistant, for example on a TV, set a port, such as 8099, on the Configuration tab under **Network** (select **Show disabled ports**).
- **VoltViz no longer contains any tracking.** Until now the page reported each visit to the Matomo server behind voltviz.com, also when opened in Home Assistant. That is gone: the page only talks to Home Assistant and to the Sendspin or Music Assistant server you connect to.
- Updated dependencies; nginx 1.31.9.
- Technical: Docker's init process starts the app, as Home Assistant advises for images without S6 overlay. bashio 0.19.0. The upstream nginx config includes `/etc/nginx/site.d/*.conf` (empty in this app).

## [0.35.3] - 2026-11-17

### Changed
- Updated dependencies. `@sendspin/sendspin-js` 6.0.0 speaks the Sendspin 1.0 release-candidate protocol and requires `aiosendspin` 10.x on the server: **Music Assistant 2.10.7 or newer**. Older Music Assistant versions close the connection during the handshake.
- A Sendspin server URL may also be given as `ws://` or `wss://`.
- New default artwork for the visualizers that show a picture before a track's cover arrives (Vinyl, Background Image, Blur Image, Glitch Background, Particles Stream).
- **Vinyl** crops a non-square image to its centre instead of squashing it.
- The upload and style buttons of a visualizer start hidden behind its eye button, so a fresh app shows only the visualizer.

### Fixed
- Disconnecting from Sendspin releases the player's audio output instead of keeping it open.
- Hide UI also hides the upload and style buttons of visualizers.
- The WebGPU visualizers explain that they need HTTPS or localhost when opened over plain http, instead of suggesting another browser ([#35](https://github.com/sanderdw/voltviz/issues/35)).

## [0.35.0] - 2026-10-16

### Added
- **Pulsar (WebGPU)**: a black-and-white space montage cut to the beat: a pulsar and its magnetosphere, eclipses, a sunrise over a planet, a beam through curtains of gas and a cellular star in front of the Milky Way.

### Changed
- Updated dependencies.

## [0.34.0] - 2026-10-14

### Added
- **Oscilloscope (WebGPU)**: an analog CRT scope drawn by a simulated electron beam, with phosphor afterglow.

### Changed
- Updated dependencies.

## [0.33.0] - 2026-10-11

### Added
- **Blob Tracker (WebGPU)**: the first WebGPU visualizer.
- **Daybreak (WebGPU)**: soft light geometry in a two-tone film look.

## [0.32.0] - 2026-10-04

### Added
- **Laser Show**: mirrored laser emitters fan beams and wide smoky beams through a hazy room, with looks that follow the beat, the mids and the highs.
- **Kaleidoscope**: neon-edged 3D blocks tumble in a mirrored 4-, 8- or 12-fold snowflake that punches out on the beat and changes look every 16 strong beats.

### Changed
- **Vinyl**, **Glitch Background** and **Background Image** show the cover of the Sendspin track and accept an uploaded image; the separate Sendspin versions are merged into them.
- Updated dependencies.

## [0.31.1] - 2026-09-30

### Changed
- **Calm music stays calm.** On music without a steady beat (ballads, piano, soft acoustic songs), beat effects now pulse gently on the hits that stand out, at most about twice a second, instead of flashing at full strength on every note. One-off effects (switching an icon or a look, fireworks) wait for a real beat. Raw Audio shows these accents and their strength.
- Updated dependencies.
- The app runs with an AppArmor profile, which raises its security rating.
- The app image is now a single signed multi-arch image (`ghcr.io/sanderdw/hassio-addons/ha-voltviz`).

## [0.31.0] - 2026-09-29

### Added
- **Extended Sendspin controls**: progress bar with seeking, album name, a hideable player, and, when opened from the Home Assistant sidebar, Music Assistant's queue, a Start list (playlists, recently played, search) and a favorite button.
- **Mobile support**: the visualizer now works on phones, including Android.

## [0.30.0] - 2026-09-28

### Added
- **New audio engine** (0.23.0): one audio pipeline for the whole app, so visualizers react on the beat you hear and use less CPU.
- **AI Beat Tracking** (Settings, off by default): an on-device AI model that keeps the beat on tricky music. It now also finds the first beat of every bar.
- **Auto Gain** (Settings, off by default): a quiet microphone reacts as strongly as loud system audio.
- **Halftone Pulse** visualizer (now the default) and **Raw Audio** visualizer showing everything the engine hears.
- **Music style** (Settings, Auto by default): tell the beat tracking what kind of music is playing. Link it with `?style=`.
- **Song changes** are detected, so the beat is searched again for the new song.


### Removed
- The Ghost Rainbow, Neon Hex Tunnel, Festival Stage and ASCII visualizers due too quality reasons.

## [0.22.3] - 2026-08-31

### Fixed
- VoltViz and Music Assistant's built-in web player no longer collapse into a single Music Assistant player whose name flips between "VoltViz" and "Web (Chrome on Windows)" on every reconnect, freezing playback when both are open in the same browser. Both apps use the same Sendspin SDK, which stored its identity key under the same browser-storage key, and under Home Assistant Ingress both apps share that storage. VoltViz now keeps its identity under its own key, so it registers as its own, stable player. If you previously connected VoltViz from outside Ingress it will show up once as a new player; the old one can be removed in Music Assistant.

## [0.22.2] - 2026-08-30

### Fixed
- 0.22.1's "wait for activation" check could still report connected on a bare socket open; it now waits for real server state, shows a clear error after 10 seconds against an incompatible server, and stops the endless silent reconnect loop. The visualizer also no longer starts on a silent stream before activation.

## [0.22.1] - 2026-08-30

### Fixed
- The VoltViz player shows up in Music Assistant 2.10.x again: 0.22.0 advertised a product name Music Assistant does not recognize as a web player, so MA classified VoltViz as a protocol endpoint and wrapped it in a hidden auto-created "universal player" with no working transport controls. VoltViz now advertises itself as a web player again.
- The player is automatically unhidden *and* exposed to Home Assistant once Music Assistant has actually registered it (with retries), instead of a single racy fire-and-forget call right after the socket opened.
- The UI no longer claims "connected" on a bare WebSocket open; it waits for the server to activate the player and reports an error after 10 seconds if that never happens (e.g. an incompatible Music Assistant version).

### Known limitations
- Sendspin mode requires Music Assistant 2.10.0b14 or newer (verified against 2.10.1); older builds close the connection silently during the encryption handshake.

## [0.22.0] - 2026-08-30

### Changed
- Dependency bumps

### Fixed
- Sendspin player registration is now stable across page reloads and reconnects: the Sendspin SDK persists a long-lived identity keypair in browser storage and uses it as the Music Assistant player id, so each browser re-registers as the same player.
- Mobile playback now unlocks audio before connecting, satisfying mobile browser autoplay policies for seamless playback.

### Known limitations
- Sendspin mode requires Music Assistant 2.10.0b13: upstream pins `@sendspin/sendspin-js` to 4.0.0 to match the `aiosendspin` 7.0.0 encryption/pairing spec, so it cannot connect to Music Assistant 2.9.x stable.

## [0.21.1] - 2026-08-01

### Fixed
- Visualizer preview thumbnails in the gallery picker now load correctly through Home Assistant ingress (upstream now builds with relative asset URLs).

## [0.21.0] - 2026-08-01

### Added
- Visualizer gallery picker – the header dropdown is replaced by a modal with preview screenshot cards for every visualizer.
- Shuffle mode – toggle in the settings panel that switches to a random visualizer at a selectable interval (15s–10m), persisted via `shuffle`/`shuffleTime` URL params.
- Seamless crossfade between visualizers – the previous visualizer keeps rendering while the next one loads and warms up, then fades in; applies to shuffle switches and manual selection.
- Transition style setting (Crossfade / Quick cut / Instant) in the settings panel, persisted via the `transition` URL param – lighter modes for low-end hardware.
- Sungalizer visualizer – retro amber-phosphor CRT quad analyzer: 2D spectrum, 3D depth-trace waterfall, scrolling spectrogram, and oscilloscope, plus a hardware-style side panel with reactive VU needle and knobs (Canvas 2D).

### Changed
- Visualizer registration consolidated into a single manifest; new visualizers need just one entry plus a generated thumbnail.
- Dependency bumps

## [0.20.0] - 2026-07-06

### Added
- Particles Stream visualizer - flies a luma-sliced pixel-particle field of the album artwork toward the camera with afterimage motion blur; bass-reactive speed and brightness, with image upload (Three.js/WebGL).

### Changed
- Dependency bumps

## [0.19.1] - 2026-06-17

### Added
- Holo Blinds visualizer – raymarched twisting gyroid confined to a squashed sphere core with audio-reactive brightness, twist speed, and detail (Three.js/WebGL).
- Inside Quantum visualizer – full-screen KIFS fractal with volumetric raymarching, asymmetric folding, domain warping, and accumulated glow (Three.js/WebGL). Audio-reactive warp amplitude, rotation speed, and ray thickness.

### Changed
- Dependency bumps

## [0.18.0] - 2026-05-23

### Added
- Skins system – switch the entire UI between **Modern**, **Win95**, **Winamp**, and **CRT** themes (via `?skin=` URL parameter).
- ASCII visualizer – Canvas 2D audio-reactive ASCII art renderer.
- Cyber City visualizer – raymarched neon-grid cityscape flythrough with audio-driven scan pulses, fog, and dot density (Three.js/WebGL).
- Audio Debug visualizer – diagnostic view with waveform, FFT spectrum, kick detection, stereo correlation meter, and rolling spectrogram (Canvas 2D).
- Aurum Leaf visualizer – tentacled energy bloom with particles, kick-reactive bloom bursts, and UnrealBloom post-processing (Three.js/WebGL).
- Sphere visualizer – raymarched KIFS-folded sphere with auto-rotation and audio-reactive brightness/zoom (Three.js/WebGL).
- Trails Stream visualizer – bending tube-trail stream with blur, bloom, and audio-reactive exposure (Three.js/WebGL).
- Shambhala visualizer – voxel tunnel raymarcher with space-folding, glow, and audio-reactive exposure (Three.js/WebGL).

### Changed
- FractalOrb: refactored audio analysis and visual response for tighter reactivity.
- Vite: raised `chunkSizeWarningLimit` from 550 to 600 to accommodate the new shader-heavy visualizers.
- Dependency bumps

## [0.17.0] - 2026-05-13

### Added
- Music Assistant player visibility: Sendspin player is now automatically unhidden in Music Assistant after connecting, so it is visible in the UI.
- Moss Ball visualizer.
- Razor 1911 visualizer.

### Changed
- Updated Sendspin correction mode from `sync` to `quality-local`.
- Dependency bumps

## [0.16.0] - 2026-05-08

### Added
- Aurora Waves visualizer – raymarched fractal wave field with glowing volumetric accumulation, audio-reactive wave amplitudes, glow, and time scaling (Three.js/WebGL).
- MS Defrag visualizer – nostalgic Microsoft Defragmenter screen with cluster grid, audio-driven reading/writing/optimizing events, progress bar, and elapsed clock (Canvas 2D).
- Fractal Orb visualizer – raymarched fractal energy sphere with audio-reactive density, internal animation speed, glow, chromatic aberration, and pulsing scale (Three.js/WebGL).
- Dependency bumps

### Added
- MilkDrop Warp visualizer – deep-tunnel feedback variant with vortex spiral warp, radial frequency bars, waveform spirals, concentric depth rings, and cross-shaped energy flare (Three.js/WebGL).
- MilkDrop visualizer – audio-reactive feedback-warp visualizer with ping-pong framebuffers, per-pixel motion vectors, kaleidoscopic symmetry, and psychedelic color cycling (Three.js/WebGL).
- Dependency bumps
- Remove patches because of [sendspin-js 3.1.0](https://github.com/Sendspin/sendspin-js/releases/tag/3.1.0) release

## [0.14.0] - 2026-04-22

- Hex Globe visualizer – audio-reactive hexagonal globe inspired by https://github.com/wehwayne2/x-challenge-geo (Three.js/WebGL).
- Fixed error messages being hidden behind the Sendspin connect dialog by rendering the error toast at the root level with a higher z-index.
- Reduced MusicGrid internal sensitivity by 0.8× damping factor to lower over-reactivity to audio.
- Dependency bumps

## 0.13.3

- Initial Home Assistant add-on release
- Based on VoltViz 0.13.3
- Home Assistant Ingress support
