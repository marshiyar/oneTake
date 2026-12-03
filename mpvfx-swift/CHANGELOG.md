# Changelog

All notable changes to oneTake. Versions follow `mpvfx-swift/packaging/VERSION`; a `v<version>` tag publishes that
version's installers as the latest release. Changes that have landed on `main` since the last release collect under
Unreleased; nightly builds of `main` are published as pre-releases named `nightly-<commit>` (see
[`docs/PACKAGING.md`](docs/PACKAGING.md)).

## Unreleased

Landed on `main` after 0.1.0 (the media engine is now pinned at 0.2.0 in `binaries.lock`); no version tag yet.

### Editing
- Camera moves: a `camera-moves` clip effect shakes, punches in and pushes a layer, the same in preview and export; a
  shake is repeatable from its seed and covers its own edges. Controls and beat punch-ins follow (#308).
- Nested sequences in the project file and the plans behind Nest, Un-nest and Make unique (no shortcut or screen yet;
  nested clips are not drawn until a later change).
- A clip can hold several grade layers, drawn in order with a switch each, in preview and export; a project with one
  grade opens and saves exactly as before. The layers panel comes next.
- A clip can be set to play backwards in the project file (`reversed`, and `reverseAudio: false` to mute it): preview and
  export show it from its out point to its in point and the sound plays backwards. The Reverse switch comes next (#295).
- Dockable panels throughout: a program Scopes panel, a Markers panel and an audio Mixer open from Window / Panels
  and dock beside the preview; Design groups can be dragged out into their own panels.
- A Transitions browser: a dockable panel with a search field and stars lists dissolve, dip, wipe and push, plays each
  one on the clips around the selected cut, and applies it on Return, a double click or a drop on a cut.
- Sequence markers: M drops a named marker at the playhead; the Markers panel jumps, renames, recolours and deletes
  them, each edit one undo step.
- Caption lane: the caption track shows under the tracks; drag a cue to move it, drag its ends to trim it,
  double-click to retype it, + adds one at the playhead.
- Caption look: the preview shows the caption on screen with the track's font, size, outline, plate, position and
  safe area; a cue over two lines is badged on the lane.
- Caption list: a Captions panel with a row per cue; keyboard edits, frame nudges, split and join, and find and replace
  across all cues (Replace all is one undo step); rows read too fast are badged.
- Cut transitions grow up: directional wipe and push join dissolve and dip, with direction, softness and duration
  in Design > Transition.
- Corner-pin distort: a Distort tool beside Crop (or D) drags the four corners of a picture into a perspective
  shape; Apply is one undo step, Shift+Enter keys the corners, and preview and export draw the same shape.
- Background generator clips (solid, linear gradient, radial gradient) from the Media panel menu, edited under
  Design > Background; canvas fills behind clips that do not cover the frame.
- Align and distribute selected visual clips against the frame or the selection.
- Grouped text looks in the Media sidebar (title, name strap, rolling credits, fade in/out, vertical-video styles)
  that land as ordinary editable text.
- A Look section in the Text group: outlines, drop shadow, glow, plate and gradient fill, with keyframes on outline
  width, shadow offset and blur, glow strength, plate opacity and the gradient angle.
- Eight starter text styles (lower third, bold title, subtitle plate, quote, label, outline title, soft shadow, mono caption).
- A per-user text style library: the Text group's Style menu shows each saved style as a sample, applies it to the
  selected text layers (⌥⌘1…9), and saves the current layer as a style (⌥⌘S).
- Layer moves (in, out, loop) evaluated the same in preview and export.
- Audio FX rack meters: input and output level bars on every module and a gain-reduction bar on the compressor,
  limiter, gate and de-esser, following the sound you hear while playing. The audio engine can also analyse a
  module's input and output spectrum for the parametric EQ's live display.
- Every audio effect's preset menu offers factory settings beyond its defaults (gain, de-esser, noise reduction and
  phaser gained theirs).
- Parametric EQ in the audio rack: up to eight bands (bell, shelves, low and high cut at 12, 24 or 48 dB per octave,
  notch), each with its own frequency, gain and Q; drag a band's point on the graph, Alt-drag it for Q, double-click
  the graph to add a band, Delete to remove one.
- Voice-over punch-in: with the I and O points set, Record voice plays from a pre-roll before I (Settings > Voice
  pre-roll, default 2 s), records exactly I to O and stops at O, landing as one clip covering that range.
- Even Out: a new effect in the audio rack's Dynamics family that lifts quiet passages and holds loud ones down with a
  single Amount (default 65 %), the same in preview and export.
- Each clip with sound shows its integrated loudness in the Media group, measured in the background and updated when the
  clip volume changes.
- Export loudness: the Renders tab takes a Loudness target (Off, −14, −16, −18, −23, −24 LUFS) and a true-peak ceiling
  (−0.5 to −3 dBTP, default −1). Export measures the exported span (only the range for a range export), applies one gain
  to reach the target, and the limiter with a 4x true-peak check keeps the mix under the ceiling; if the ceiling stops it
  reaching the target, the file is quieter than asked. Off leaves the mix and its history record unchanged.
- Text reveals: a text layer can arrive and leave per character, word or line (fade, rise, grow or type on, with an
  optional blinking cursor), in forward, backward, centre-out or seeded random order, the same in preview and export.
  The controls come in a later change; the project file already stores them.
- Text look grows a glow, a background plate (behind each line or the whole block, with padding and rounded corners)
  and a two-colour gradient fill, drawn the same in preview and export. The controls come in a later change.
- F6 and Shift+F6 move the keyboard focus between panels, the focused panel is outlined, and Tab past the last
  control of a side panel moves on to the next panel instead of stopping.
- Export versions (⇧⌘R): tick several export presets and render them one after another, each saved as
  "<project> – <preset>" without replacing an existing file; a preset can render at its own composition size.
- Person matte groundwork: a clip can carry a `person-matte` effect drawn from a cached per-frame matte (edge shrink,
  soften and invert) in preview and export; export refuses a clip whose matte is not analysed. Analysis itself
  arrives in a later change.

### Grading
- Saved looks: name, rename, delete and re-apply a grade from Design > Saved looks.
- The Grade group opens on its controls: Looks, Primary, Color wheels, Curves, Secondary color, Custom LUT and Finish fold
  from their headers (mouse, or Tab then Enter / Space) and remember it between launches; Looks start folded and name the
  active look. A look shows as active only while the grade still matches it ("Custom" after any edit), and its tile
  previews what a click applies on top of the clip's own grade.
- Auto balance and reference-clip look matching fit exposure, warmth, tint, contrast and offset from frame
  statistics in one undo step.
- Clip blend modes, a colour key with hue-following spill, and spill/GPU parity coverage.
- The media bin keeps its filter and sort between launches.
- Curves and secondary corrections can be animated: one stopwatch keys all points of the shown curve, and each
  secondary setting has its own.

### Fixes and polish
- Stage system cursors stay synchronised with the transform box without pointer motion.
- The mask rasterizer meets its 1080p budget; Windows gains an on-device speech-to-captions adapter.

## 0.1.0

The first official release: one native editor for macOS (Apple silicon), Windows 10/11 x64 and Linux (Ubuntu 24.04+,
Debian 13), with a clean-room media engine and no FFmpeg.

### Editing
- Multi-track timeline with move, trim, split, ripple, multi-select and undo/redo that survives a restart.
- Keyframes with a stopwatch on every animated inspector row and Edit Easing… from the keyframe menu (#54).
- Clip copy and paste across tracks and projects (media and LUTs come along), Duplicate, and a "Keep audio pitch"
  option for clip speed (#54).
- Clips show their content and timecode on the timeline (#61).
- Composition sizes 16:9, 9:16, 1:1, 4:5, 4K or custom; colour grade and stylize effects on Metal, Vulkan or
  Direct3D 11, with a CPU fallback.
- Loop playback stays on the audio clock, and moving the loop range reaches the audio at once (#52, #54).

### Projects and media
- Open any project with File > Open (Cmd/Ctrl+O) and reopen recent ones (#76).
- A Settings window (Cmd/Ctrl+,) for appearance, audio output, preview cache size and default export folder (#77).
- Import Ogg Vorbis and SILK Opus; CELT and hybrid Opus are refused with a reason (#5).
- Imports stay in the selected library when another project is open (#70); preview decoding stays within its cache
  (#69).
- A getting started guide and a sample project (#59).
- Delete a library project or event from the Media panel's "…" menu, after a confirmation that says what goes with it; the
  library's media and linked originals are kept when a project goes, and a library always keeps one event (#40).

### Look
- Studio palette with clips coloured by kind (#30), flat panels with tab strips and a status line (#64), and a light
  mode with visible seams and outlined fields (#72).

### Installers
- macOS disk image (Developer ID signed), Windows per-user setup.exe and portable zip, Linux .deb and archive. Every
  shipped binary is stripped (#12).
- The macOS disk image may not be notarized yet: the first time, right-click MpVFX and choose Open.
- The Windows installer is not code-signed yet: SmartScreen asks for "More info > Run anyway" (#75).

### Known issues
- WebM and HDR export are not supported.
- The clipboard is the app's own, not the system clipboard.
