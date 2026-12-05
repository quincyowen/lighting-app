# LightEngine

Headless lighting control engine for a venue console. It is the core that a future macOS app can put a Design view and a Live view on top of. The engine itself has no church-specific concepts: fixtures, groups, cues, and playbacks work the same in any room.

This package builds and tests on Linux and macOS. It has no GPL dependencies. Output is Art-Net 4 and sACN (ANSI E1.31), aimed at network-to-DMX nodes such as an ENTTEC Storm10 (10 universes, Art-Net or sACN). A loopback output is included so tests never touch the network.

```bash
swift build
swift test
swift run lightctl dump Samples/sample-show.json
swift run lightctl run Samples/sample-show.json --protocol artnet --ip 10.0.0.50
swift run lightctl run Samples/sample-show.json --protocol sacn --multicast
```

`swift test` runs 48 tests covering priority stacking, tracking, fades, move in black, ownership readback, linked cues, fixture import, and the Art-Net and sACN packet layouts.

## Architecture

```
show JSON  ->  ShowIndex (patch, validation)
                    |
                    v
cue GO  ->  CueCompiler (tracking, timing, move in black)
                    |
                    v
playbacks  ->  Merger (priority, HTP dimmers, release fades)
                    |
                    v
effects  ->  safety (park, grand master, blackout)
                    |
                    v
DMX buffers  ->  Art-Net / sACN / loopback     and a state snapshot
```

The host owns the clock. Call `Engine.tick()` about 44 times a second (the DMX frame rate). Tests set `engine.time` and call `tick()` or a transport method, so fades are deterministic. The `lightctl` CLI is that host for a terminal.

Pages are only a view. Changing the page does not stop playbacks.

## Data model

Values inside the engine are normalized **0...1**. DMX scaling happens at the output: 8-bit channels use 0...255, 16-bit channels use a coarse/fine pair and 0...65535.

| Thing | What it is |
| --- | --- |
| Fixture type | A personality: one or more modes, each a list of channels. |
| Channel | Attribute name, kind, 8- or 16-bit, fade or snap, default. |
| Fixture | A type and mode patched at a universe and a 1-based address. |
| Group | A named set of fixtures. Cues can store one value for the whole group. |
| Preset | A named block of values a cue can reference. Cue values win over the preset. |
| Cue | The values it actually stores, plus timing. It does not have to mention every fixture. |
| Playback | One cue, or a list, with a priority, a fader, and a button mode. |
| Page | Which playbacks a screen shows. Not part of the output math. |

Attribute kinds are `intensity`, `color`, `position`, `beam`, `gobo`, `control`, and `other`. Only `intensity` is scaled by the grand master, forced off by blackout, and used for the "is this fixture dark?" check. Give every fixture a dimmer channel if the master and blackout should affect it. Color channels are the mix, not the master.

A cue cell is a number, the string `"release"`, or an object with `value` plus optional `fade`, `downFade`, and `delay`.

Cue flags:

- **full rig** — start from fixture defaults for everything in scope (the whole patch, or one group), then apply the stored values. This is how a baseline look owns the rig.
- **cue only** — the cue's values are live while it is current and do not track into later cues.
- **release** — drop that attribute from the playback so whatever is underneath shows through.
- **don't pre-position** — this cue opts out of move in black.
- **blackout while moving** — a list of fixtures that should dim out, move, then fade back up.

Playbacks default to **tracking off** (each cue is only what it stores) and **move in black on**.

A cue or a playback can carry `links`. Each link is a verb (`activate`, `toggle`, `release`, `go`, `back`, `goto`, `fader`), a target playback and optional cue, a delay in seconds, and `when` of `activate` or `release`. Activating A runs A's activate links. Activating B does not run A's links. The engine remembers the chain that started the step and will not enter a cue or playback that is already in that chain, so A → B → A runs once and stops. Delayed links wait until `tick()` reaches their due time.

### Bringing fixtures in

`FixtureImport.openFixtureLibrary` reads [Open Fixture Library](https://open-fixture-library.org) JSON (MIT). It understands `availableChannels`, mode channel lists, `null` gaps, fine-channel aliases (those become 16-bit), capability ranges, and the top-level `physical` object. Matrix `repeatFor` blocks and template channels are not expanded. The OFL catalog is not bundled.

`ShowImport` also reads a GDTF 1.2 `.gdtf` zip (`description.xml`, DIN SPEC 15800), QLC+ `.qxf`, and a best-effort `.lightkeyproj` archive. Cues store attributes such as `dimmer` and `red`, not raw DMX slot numbers. A Lightkey import matches make, model, and mode against GDTF and OFL personalities already in the library. Native effects and other unmapped classes are listed instead of failing the import. grandMA2, grandMA3, Avolites D4, Freestyler, Hog, and MVR are named hooks only. Nothing from those consoles is bundled, and encrypted libraries are not decrypted.

`FixtureImport.lightkeyTable` reads a CSV or TSV. Lightkey does not publish a stable fixture-export schema, so this is a documented subset:

```text
fixture    mode    channel    attribute    kind    fade    default    resolution
LED Par    rgbw    1          dimmer       intensity fade  0          8
```

`lightctl import-ofl` and `lightctl import-lightkey` print the resulting fixture type as JSON you can paste into a show.

## Priority rules

For each fixture attribute, the engine picks one winner. Higher in this list always beats lower.

1. **Safety.** Park replaces the value. Then the grand master scales intensity, and blackout forces intensity to 0. Parked lights still go out when blackout is on.
2. **Programmer**, when it is enabled. Blind values (programmer off) do nothing. This is the live edit buffer a Design view will use later.
3. **Active playbacks.** Higher priority number wins. The same priority goes to whichever playback was activated most recently. A playback only competes for attributes its current cue actually defines (tracking can keep earlier ones — see below).
4. **Fixture default**, from the mode.

**Dimmer HTP** is optional per playback. For intensity only, that playback competes by level: a higher dimmer wins even against a higher-priority playback. Color and position stay latest-takes-precedence. Non-HTP dimmers still use priority.

**Release** does not snap back to the fixture default. The playback fades from its current level to whatever the new winner underneath is, using the cue's fade-out time (or the playback's `releaseTime`). Other playbacks are left alone.

**Fader, master mode.** Timed fades run on GO. The fader scales intensity only. Snap attributes are not scaled.

**Fader, manual mode.** The fader is the crossfade from the previous level to the cue. Fadeable attributes follow the fader. Snap attributes switch at 50%.

**Buttons.** `go` advances the list. `toggle` turns the playback on or off. `flash` is instant full level while held. `temp` runs the cue while held and releases with the fade-out when let go. Playbacks in the same `exclusiveGroup` are radio buttons: starting one releases the others.

**Programmer priority** is fixed above any playback. Playback priorities must be below 1,000,000.

Relative effects (sine, square, ramp) are added after the winner and before safety, so blackout still wins.

### Live effect pad

The effect pad is a finger-paint canvas in the same 0...1 stage space the visualizer uses. Dot mode stamps a soft disk. Swipe mode stamps the stroke and sends a wave along the flick. Burst mode stamps a core and throws particles that keep painting until they die. The buffer decays with a half-life (the trail time). The pad master scales the layer; it does not change the picture on screen.

Each frame the canvas is sampled at every fixture's stage position (bilinear, the same point `StagePlacement` gives the stage view). That sample becomes a `PadOutputLayer`. `Engine.render` merges it after playbacks, palette presets, the programmer, and desk scaling, and before the grand master and blackout:

- **Intensity is HTP.** The pad level, times the master, competes with the dimmer already chosen. A darker stroke does not pull a playback down.
- **Color blends.** Red, green, and blue move toward the paint by that same post-master level: `out = underneath * (1 - w) + paint * w`. A full stroke takes the paint color. A fading trail eases back to the playback color. A dark sample leaves color alone. The older one-fixture-per-cell pad still replaces color instead of blending.
- **Park wins.** A parked attribute is restored after the pad merges, so paint cannot cover a park. Blackout then forces intensity to 0, and the grand master scales intensity with the rest of the rig.

The canvas writes the attributes `dimmer`, `red`, `green`, and `blue`.

NDI is an interface only. `PixelFrameSource` is an incoming picture, `PixelFrameSink` is an outgoing one, and `NDILoopback` holds a frame in memory. `NDICanvas` paints a source onto the effect pad and publishes the canvas to a sink. Nothing links an NDI SDK.

## Timing

Every cue has:

- `delay` — hold before the fade
- `fadeIn` — fade up, and any non-intensity move
- `fadeOut` — separate time for an intensity channel that is going down
- `snapDelay` — when a snap attribute jumps

A per-attribute `fade`, `downFade`, or `delay` overrides the cue for that one cell. Fades start from the current output (the level the audience sees, before the grand master), not from a stored default.

Tracking **off** (the default): the playback asserts exactly the cue. Attributes it was asserting that the new cue does not store are released.

Tracking **on**: walking the list keeps earlier values until a later cue changes them. A cue-only cue does not stick. A full-rig cue replaces the tracked state for its scope with defaults plus its stored values. GOTO rebuilds tracking from the top of the list through that cue.

GO on a fresh playback starts at cue 1. GO after that advances. At the end of the list, GO does nothing unless wrap-around is on (a one-cue playback restarts). After a full release, GO continues at the next cue, or restarts if you released the last one. BACK steps one cue. Cue numbers on GOTO are 1-based.

## Move in black

Per playback, on by default. Show-wide timing lives in settings: delay 1 second, fade 3 seconds, darkness threshold 0.02.

When a cue will bring a fixture's intensity up, and that fixture's **actual output** (every playback, after the grand master and blackout) is dark:

- Non-intensity attributes that this cue changes, and that this playback is allowed to take, move first (snap attributes jump, fadeable ones use the MIB fade).
- Intensity stays dark until that move has finished, then fades up with the cue's fade-in.

It will not pre-position an attribute a higher-priority playback, the programmer, or a park currently owns. A lower-priority playback, such as a full-rig baseline sitting under the cue list, does not block it: the fixture is dark, so the move is not visible, and this playback is about to own the attribute anyway. Checking the merged output, rather than the playback's own dimmer, is what stops the engine from moving a light another playback is actually showing.

Two opt-outs: a cue can say `dontPrePosition`, and a fixture can say `neverMoveInBlack`.

**Blackout while moving** is separate. It is for a fixture that is already up and has no "blackout during movement" mode channel. Mark the fixture on the cue. The engine dims it out (fade-out time), moves while dark (fade-in time), then fades intensity back up. A fixture that does have that mode channel just stores it like any other attribute; the sample moving head has `blackoutMode` for that.

## Output

Universes in the show are **1-based**, matching sACN.

| Protocol | Where it goes |
| --- | --- |
| Art-Net 4 | UDP 6454, unicast `ArtDmx`, protocol version 14. Port-address = show universe + `artNetUniverseOffset` (default -1, so show universe 1 is Art-Net 0). `ArtPoll` discovery is `lightctl discover`. |
| sACN | UDP 5568, unicast or multicast `239.255.(universe>>8).(universe & 0xFF)`. The packet priority field (0...200, default 100) is the source priority nodes use. It is not the playback priority. |
| Loopback | Keeps the last frame in memory. |

Both encoders are checked against the spec in tests: Art-Net opcode, version, little-endian port-address, and length; sACN root/framing/DMP flags and lengths (`0x726E`, `0x7258`, `0x720B`), priority at byte 108, universe at byte 113, start code at byte 125, 638 bytes for a full universe.

On a Storm10, map each port to the same sACN universe number as the show, or to the Art-Net port-address after the offset. Ten ports is ten universes.

## Triggers and feedback

The engine does not open CoreMIDI (that is Apple-only and belongs in the macOS app). It accepts notes that something else already decoded:

- `handleMIDI(channel:note:velocity:noteOn:)` — channel is 1...16
- `learnMIDI` — the next note-on is stored and not fired
- `handleOSC` — a small OSC 1.0 codec (`i`, `f`, `s`, `T`/`F`, and bundles)

OSC addresses:

```text
/light/playback/<id>/go
/light/playback/<id>/back
/light/playback/<id>/release
/light/playback/<id>/toggle
/light/playback/<id>/goto          int, 1-based
/light/playback/<id>/fader         float
/light/playback/<id>/flash         int or bool
/light/playback/<id>/temp
/light/go                          string cue name
/light/cue/<name>/go               name may contain slashes
/light/blackout
/light/master
/light/page
```

Cue-by-name matches a cue name or id exactly, so `song-3/chorus` is one cue name. `playback/cue` works when the cue name itself does not match the whole string.

`StateStream` publishes a snapshot every tick: master, blackout, page, and each playback's active flag, cue, fader, and fade progress. `feedbackOSC()` turns that into `/light/feedback/...` messages for a control surface.

The sample show binds MIDI note 60 on channel 1 to GO on the overlay playback.

## CLI

```text
lightctl dump <show.json>
lightctl run <show.json> --protocol artnet --ip 10.0.0.50
lightctl run <show.json> --protocol sacn --ip 10.0.0.50
lightctl run <show.json> --protocol sacn --multicast
lightctl run <show.json> --protocol loopback --seconds 2 --commands "go overlay; sleep 3; release overlay"
lightctl discover --seconds 3
lightctl import-ofl fixture.json
lightctl import-lightkey fixture.tsv
lightctl mcp <show.json>
lightctl mcp <show.json> --read-only
lightctl mcp <show.json> --http 53721
```

While `run` is going, type `go`, `back`, `goto`, `release`, `fader`, `flash`, `temp`, `toggle`, `blackout`, `master`, `cue`, `programmer`, `park`, `show`, or `quit`.

## MCP server

`lightctl mcp` speaks [Model Context Protocol](https://modelcontextprotocol.io) on stdio, one JSON-RPC message per line, so Claude Desktop or Cursor can drive the show. The macOS app serves the same tools over Streamable HTTP at `http://127.0.0.1:53721/mcp` while it is open. The status bar shows that address, or another port if 53721 is taken. Tools are marked read-only or mutating. Song energy is a fraction `0...1` or a mark `2...10` (8 is a chorus). `set_color`, `set_gobo`, and `set_position` take fixture or group ids. `build_song_cues` names one cue per section (intro, verse, chorus, bridge).

Stdio, for Claude Desktop (`~/Library/Application Support/Claude/claude_desktop_config.json`) or Cursor (`.cursor/mcp.json`):

```json
{
  "mcpServers": {
    "lighting": {
      "command": "/path/to/lightctl",
      "args": ["mcp", "/path/to/show.json", "--protocol", "loopback"]
    }
  }
}
```

Add `"--read-only"` to refuse tools that change the show. For the running app, point the client at HTTP instead:

```json
{
  "mcpServers": {
    "lighting": {
      "url": "http://127.0.0.1:53721/mcp"
    }
  }
}
```

`lightctl mcp show.json --http 53721` serves that same HTTP endpoint from the command line. Stdio stays open either way.

`Samples/sample-show.json` is a generic room: three front-wash pars, two house dimmers, two moving heads.

- **Baseline** (priority 10) comes up on launch as a full-rig house look. Move in black is off, because this look should be on immediately.
- **Front Overlay** (priority 50) is only the front wash, cue name `song-3/chorus`, 3 second fade. Releasing it fades back to the house look. The movers and house dimmers stay where baseline put them.
- **Movers** (priority 30) is a two-cue list with move in black on.

## macOS app

`App/LightingApp.xcodeproj` is the console. It is one SwiftUI app, macOS 14 or later, with Design and Live on the same show file. The Import menu brings in GDTF, MVR, Open Fixture Library JSON, QLC+ .qxf, a Lightkey CSV/TSV, or a .lightkeyproj file. Powered by GDTF. Design patches fixtures, edits groups, presets, cue lists, timing, tracking, full rig, move in black, and blackout-while-moving, and sets Art-Net or sACN output including a 10-port Storm10 map. Profiles builds fixture types: modes, coarse and fine channels, defaults, highlight, snap or fade, invert, and DMX ranges for gobos, colors, strobe, and wheel spin. Imported and built-in personalities are read-only. Edit creates a copy named like “Original Name (Custom)” and opens it, leaving the original unchanged. The copy keeps every mode, channel, range, wheel, and beam, plus a link to the source. Leaving the editor asks whether to update fixtures that still use the original: Yes keeps their universe and address, matches the mode by name, and shows any fixture whose channel count would overlap another address before applying. No leaves those fixtures on the original. Undo puts them back. A beam grid can be dragged so a multi-cell bar matches the real fixture, and the stage draws each cell. Profiles save under Application Support and export as JSON or a minimal GDTF zip. Built-in gobos, approximate gels, prisms, frost, color temperatures, and generic templates ship with the app. Gels and color temperatures are calculated approximations, not a commercial swatchbook. Cue and preset effects (color, dimmer, and movement, including per-beam) run with the cue. Live is the volunteer surface: pages of playback buttons, a cue list with GO and BACK, faders, grand master, blackout, a priority stack, and a stage plot. Each fixture is drawn in its output color with an outline in the color of the playback that owns it. Lock hands the desk to a volunteer; the show's admin code (default `2468`) unlocks programming.

A group is a named, colored set of fixtures in a fixed order. You can build one from the current selection, put groups inside other groups, and lay the members out as a grid for a pixel bar. One click selects that group in Design and in Live. Dimmer (and any other attribute the engine accepts) can be set for the whole group at once: one value, a relative nudge, or a fan from the first fixture to the last. Color, dimmer, and movement effects can run across a group with a phase offset, a spread, a direction, wings, blocks, and groups of N. Cues, presets, and cues fired by a link all use that same ordered membership, including nested groups. Changing a fixture's address or swapping it onto a copied profile leaves it in its groups, because membership is the fixture id. `Engine.fixtures(inGroup:)` and `Engine.adjustGroup(_:attribute:change:)` are the calls a later MCP server, Companion page, or Stream Deck can use.

Each fixture keeps an X, Y, and Z position and a rotation in the room, in millimetres and degrees. A multi-cell fixture can store a position for every beam. The 2D plot, the 3D stage, and MVR import and export all read that same pose. Design has a Grid view for dropping fixtures onto metre squares when there is no plot yet. Linear sweeps, ripples, gradients, and image maps use those positions rather than patch order, so a group of mixed fixture types can run one effect. Speed, width, and direction are on the effect. A higher-priority cue keeps the attributes it owns when a lower cue's effect is also running. A wave can run at any angle across the floor or up through the room, from the floor to the truss. A ripple can stay in the plan or expand as a sphere. A clock sweep and a spiral turn around an axis. The same effect can drive dimmer, color, or pan and tilt. Preview plays it on the plot and the 3D stage, and that same output is what Send to visualizer transmits, so BlenderDMX shows the effect while you edit it. Drag the yellow dot to move the origin and the arrow to aim the wave.

RDM over Art-Net speaks ArtTod and ArtRdm, the packets an ENTTEC Storm 10 already understands. Discovery is per universe. A reply can carry manufacturer, model, mode, footprint, address, lamp hours, temperature, sensors, and errors. The patch can match that to a profile and warn when the address, mode, or channel count disagrees. Setting the address, the mode, or identify is a write: it is refused until you confirm, and a running show asks a second time. USB RDM interfaces are not wired up yet.

The Desk section covers the everyday console actions: highlight, solo, identify, blind, freeze, copy, paste, and clear, plus store, update, and merge from the programmer. A fixture can be disabled or set to ignore the grand master, and the patch can record a pixel count. Presets can be exclusive and can sit live above cues. Sequences step through presets by hand, by seconds, or by the tap tempo. Cues can hold and then advance, and a modifier can scale dimmer, shift hue, stretch the fade, or offset pan and tilt. Live can open on a second display. Undo and redo cover show edits. Save a Copy leaves the open file where it is, and each save keeps a timestamped backup. MIDI input understands notes, control change, program change, pitch bend, 14-bit values, jog wheels, and beat clock. A DMX input change can be learned. sACN priority can be set per universe.

Right-click a cue, cue list, group, effect, preset, fader, grand master, or linked-cue macro and choose Assign Control. The card listens for the next computer key, MIDI note or CC from something like ProPresenter or Ableton, OSC address, or Stream Deck button sent as `/companion/` or `/streamdeck/` OSC. Choose press, hold, or toggle, and clear or replace what is already on that item. Assigned controls show as small badges. Keys opens one Controls list, which is the same store as the keyboard hotkeys.

Live accepts computer-keyboard hotkeys while the app is in front. Each key can be a single press, a hold that lasts until you let go, or a toggle. A key can go, flash, toggle, temp, or swap a playback, release it, select a group, start or stop an effect, set the grand master, black out, or run a cue's linked actions. Keys opens the map. Learn waits for the next key. The map marks a key that macOS or this app already uses, and a key that is assigned twice. Lock the map so a volunteer can still press the keys but cannot change them. The assignments are stored in the show. A show with none uses the optional global set in Application Support, and you can save the current map as that set. Background hotkeys, which work while another app is in front, are off until you turn them on. macOS asks for Accessibility permission before those can run. Space still runs GO when nothing else is using it.

The engine ticks at the show's `refreshHz` (44 by default) on a background queue. CoreMIDI notes feed `handleMIDI`, including learn. OSC arrives on the show's UDP port (default 8000) and uses the same addresses as `lightctl`, including cue-by-name. Shows are JSON. The app autosaves the open file, or `~/Library/Application Support/Lighting/Autosave.json` until the first Save As. Output defaults to loopback, which does not transmit. Art-Net and sACN send only after you apply a target in Output.

```bash
xcodebuild -project App/LightingApp.xcodeproj -scheme Lighting -destination 'platform=macOS' -derivedDataPath .build/app build
open .build/app/Build/Products/Debug/Lighting.app
```

`xcodebuild test` on that scheme runs the console unit tests and a UI test that switches Design and Live, presses GO, and checks the volunteer lock. Pass `-LightingSample` as a launch argument to open the bundled sample and skip autosave.

## GDTF and MVR

Personalities and scenes follow DIN SPEC 15800 (GDTF 1.2) and DIN SPEC 15801 (MVR 1.6), the files a CAD plot, a previz, and a console can pass around. A GDTF import keeps `description.xml` and the resource files (models, thumbnails, wheel images). Export writes that package back, updating the fixture name, so geometry, wheels, physical data, DMX modes, and channel functions survive import, a custom-copy edit, and export. An MVR import reads layers, fixtures and their embedded GDTF, matrices, patch addresses, classes, focus points, and trusses or scene objects. Those positions land on the stage plot. MVR export writes the scene again.

MVR-xchange shares an MVR file on the network. TCP packets follow the spec (header 778682, version 1, big-endian, JSON or file payload). WebSocket mode uses the same JSON as a text frame. Discovery is mDNS `_mvrxchange._tcp` with the group name as the subname. The built-in exchange listens on localhost so two stations can trade a scene without advertising on the LAN.

libMVRgdtf (https://github.com/mvrdevelopment/libMVRgdtf) is the GDTF group's C++ library. Its MVR SDK License 1.0 allows commercial, closed-source use if you keep the license, notices, and mark changes, and if derivative works follow DIN SPEC 15800. Wrapping it would pull a C++ toolchain and a large object model into a Swift app that already owns its show file. The native parser keeps the original XML, which is what makes a round trip lossless, so the app does not link libMVRgdtf.

GDTF Share's public API allows an application to log in with a user-supplied account, list revisions, and download a file. The app builds those requests and shows the required “Powered by GDTF” credit. It does not store a password, and it does not ship a GDTF catalog.

The Plot section draws top and front views from the live patch, with each fixture labelled by purpose, universe, address, mode, and channel count. The symbol size comes from the GDTF model. A PDF holds the plot and the instrument schedule. The same positions feed a SceneKit stage: room size, pipes, truss, focus points, and fixture meshes from a GDTF 3DS or glTF file when one is in the package, otherwise the model bounding box. Volumetric beams are left to an external visualiser on the Art-Net or sACN output. The 3D reader is original Swift, not BlenderDMX.

## BlenderDMX

BlenderDMX stays a separate program. This app does not include it, and none of its code is copied. Install Blender 4.2 or newer, then install the addon from [blenderdmx.eu](https://blenderdmx.eu/). The two programs share files and DMX, nothing else.

**Scene.** In this app, export an MVR file. In Blender, choose Setup → Import → Import MVR Scene and open that file. The file contains each fixture’s GDTF, its mode name, its address, and its position in millimetres. An MVR saved by BlenderDMX imports here the same way: Import → MVR, or drop the file on the import menu. If a fixture has an address but no visible body, that is a limit of the GDTF inside the file. BlenderDMX’s own guide says to edit the fixture and pick a GDTF. Do the same there. Do not expect this app to embed Blender.

**DMX.** Output has a “Send to visualizer” preset. It turns on a second Art-Net stream to 127.0.0.1 and leaves the Storm10 ports where they are. Show universe 1 is Art-Net universe 0, which is BlenderDMX’s first Art-Net universe. To use sACN instead, set the visualizer link to sACN and the same universe numbers on both sides. For a visualizer on another computer, type that computer’s address. The desk output is unchanged.

Start BlenderDMX first and enable Art-Net or sACN input before this app starts sending. BlenderDMX’s Art-Net input listens on 0.0.0.0. If two Art-Net programs on one Mac still fight over port 6454, run Blender on another machine and put that machine’s address in the visualizer field.

**MVR-xchange.** BlenderDMX can already exchange MVR files with other stations on the local network. Stations share a group name made of plain letters. This app speaks the same TCP messages (`MVR_JOIN`, `MVR_REQUEST`) and the same `_mvrxchange._tcp` service name. It does not advertise itself on the network by itself. When you want a live scene sync, put both programs in one group and exchange the MVR file. WebSocket mode uses those same messages on a `wss://` server, which is the routed option BlenderDMX documents.

## What's next

- A Bitfocus Companion module and a Stream Deck plugin, both TypeScript, talking to the OSC surface above.
