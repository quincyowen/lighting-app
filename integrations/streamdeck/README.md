# Lighting App Stream Deck plugin

Elgato Stream Deck SDK plugin (`@elgato/streamdeck` 3). It calls the console control API on `127.0.0.1` port `8721`.

Actions:

- **Fire Cue** shows the cue name and switches state while that cue is active.
- **Toggle Button** fires a live button when it is off and releases it when it is on.
- **Fader Dial** turns a playback fader. Pressing the dial sets it to full. The touch strip shows the level.

```bash
cd integrations/streamdeck/com.lightingapp.control.sdPlugin
npm install
```

Then install `com.lightingapp.control.sdPlugin` with Stream Deck. The plugin folder has to keep its `node_modules` so the SDK can load.

```bash
cd integrations/streamdeck
npm test
```

The unit tests cover the request and appearance logic. Stream Deck itself is macOS or Windows, so the plugin process is not launched on Linux.
