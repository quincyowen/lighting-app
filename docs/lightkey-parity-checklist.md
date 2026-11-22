# Lightkey parity checklist

Source: `lighting-app-notes/lightkey-manual-behavior-spec.md` (Lightkey User Guide citations in brackets). Status is `done`, `partial`, `missing`, or `deferred`. ProPresenter and Live Triggers stay deferred on purpose.

## Live board — faders [UG p.83, p.205–208, p.216]

- [done] Master fader is a full-height control on the left of Live, with a percent readout. [UG p.83]
- [done] Drag the master. Double-click resets it to 100%. Click the percent and type a new value. [UG p.83]
- [done] Group masters are the same fader, one per group, under Advanced. They scale intensity and do not cover a Design override. [MA3 group master; UG frame modifier p.205]
- [done] A selected frame has a modifier fader of the same size. It scales the intensity of the cues in that frame. [UG p.205–208]
- [partial] Fader buttons on the page scale that cue's intensity. Non-fadeable properties do not yet flip at 50% on these faders. [UG p.204, p.216]
- [missing] Modifier icons on the button itself, press-drag to change, dot when non-neutral. [UG p.217]

## Live board — edit mode [UG p.180–189]

- [done] Edit / Done. Output keeps running while editing; buttons do not fire in edit mode. [UG p.180, p.215]
- [done] Add a button, a fader, or a frame. [UG p.181–182]
- [done] Drag to move. Position snaps to an 8-point grid. [UG p.184]
- [done] Resize from the corner handle, snapped to the grid. [UG p.185]
- [done] Duplicate and delete the selection. [UG p.186]
- [done] Inspector: name, Toggle / Flash / Fader, priority, color, fade time, and which preset is assigned. [UG p.204–205]
- [done] Pages: add, rename, reorder, set priority, delete. [UG p.177–178]
- [done] Undo and redo (Show menu) cover these edits. [UG p.44]
- [done] Drag a preset from the palette onto the page to create a button. Drop it on a fader to assign that preset. [UG p.181]
- [partial] Touching buttons in the same frame are one exclusive group. The grid snap keeps shared edges touching. [UG p.184–185]
- [missing] Background smart guides, text labels from the + T tool, shrink-wrap, and step arrows on frames. [UG p.182–186]
- [missing] Always-active is stored and honored, but the inspector does not yet show the checkbox. [UG p.205]

## Live board — playback rules [UG p.177–179, p.215–216, p.223–224]

- [done] Only the visible page outputs. Leaving fades it out. Returning restores the buttons that were on. [UG p.177–178]
- [done] Separate buttons stack by page, then frame, then button priority. A tie goes to the latest press. [UG p.223–224]
- [done] Design overrides beat palette presets, and presets beat cues. [UG p.223]
- [done] Toggle and Flash. [UG p.204, p.215]
- [partial] Attached buttons release together. The crossfade uses each cue's fade, not one shared curve. [UG p.185, p.209]
- [missing] "Deactivate cues before switching pages" setting. [UG p.178]
- [deferred] Live Triggers / ProPresenter: channel 16, page-scoped notes, program change, cue-list CC. [UG p.294–299]

## Design view [UG p.71–123]

- [done] Controls follow the selected fixtures. Dimmer, zoom, focus, and prism use the full fader. [UG p.81, p.102]
- [done] Color is a ring: angle is hue, distance from the center is saturation. [UG p.83–86]
- [done] A dot by a property shows an override. Blue means every selected fixture, gray means some. Click the dot to clear it. [UG p.80]
- [done] Save preset from Design stores the current overrides. [UG p.125]
- [partial] Position pad, shutter Open/Closed/Strobe/Pulse, and a numbered gobo row. [UG p.87–99]
- [missing] Gobo and color wheels drawn from the profile, favorites, fanning HUD, letter shortcuts, and absolute/relative apply. [UG p.87–123]
- [missing] Design shows only overrides, not the live cue value. [UG p.80]

## Preset palette [UG p.124–145]

- [partial] Folder tree. Click applies the preset to the selection. Drag onto Live creates a button. [UG p.127, p.181]
- [missing] Activate so the preset outputs above cues, edit/update, sequences, and mutually exclusive groups in the palette. [UG p.127–141]

## Plot, patch, output, assign [UG p.52–70, p.237–266, p.277–293]

- [partial] Stage and house plots, fixture shapes with color glow, vector artwork, storage count. [UG p.52–58]
- [missing] Plot edit mode, image artwork, beam calibration, fixture storage strip. [UG p.53–70]
- [missing] Fixture manager grid, universe tabs, and profile editor. [UG p.237–252]
- [partial] Art-Net and sACN settings, with a note that this show was saved for ESP Net. [UG p.253–262]
- [partial] Right-click Assign Control learns a key, MIDI note, or OSC address. [UG p.279–280]
- [missing] The full External Control window, feedback, and the Lightkey OSC namespace. [UG p.280–316]

## grandMA3 additions kept behind Advanced

- [done] Pin a frame on every page. [MA3 Auto Fix]
- [done] Group master faders. [MA3 group master]
- [partial] Move in black toggle for the selected playback. The engine already pre-positions dark fixtures when the flag is on. [MA3 MIB]
