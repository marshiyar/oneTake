# Feature inventory
Save frame (#293): File > Save frame… on macOS and ⇧⌘E (Ctrl+Shift+E on Linux/Windows) save the composited playhead frame at composition size as quality-95 JPEG. Uses the export painter and durable exclusive publication; existing files are never replaced. PNG awaits a still-image encoder in the pinned media engine. Covered by `SaveFrameTests`.

Timeline controls (#165): Fit button and ⇧Z; fit is the zoom-out limit; the zoom readout follows the ruler's major interval. S/M/L rows are 32/48/72 px with pressed state. Clip edits shorten an explicit sequence duration together with their undo step (omitted durations stay inferred). The pre-zero gutter has no identity fill; clips show `fx N` pills and quiet effect strips; toolbar hover names reach the status line in readable text. Native CoreGraphics timeline fixture captures cover 1440×900 and 1280×800 in both themes; full shell/GPU captures remain unverified.
Text style model and commands (#282): project `textStyles` records and optional clip links share typography while
keeping each layer's words. Save, apply to multiple layers, update from a layer and detach are validated atomic
editor commands with undo/redo. Cross-project clip paste detaches a resolved typography snapshot so missing or
colliding style IDs cannot change the appearance; same-project paste keeps the live style link. Inspector edits
override only the changed fields; nil can explicitly restore a field's default, and Reset removes the override to
follow the project style again. Preview and export resolve through `resolvedText`; detaching retains the same pixels. Newer
style/link versions and kinds remain serialized and undrawn with an open notice. Covered by `NativeTextStyleTests`,
`TextStyleEditTests` and `TextStyleRenderingTests`.
Look section in the Text group (#281): up to two outlines (width, colour, outside or centre), a drop shadow (offset x and y, blur,
colour), a glow (radius, strength, colour), a plate (per line or whole block, padding, corner radius, opacity, colour) and a two-colour
gradient fill (colours, angle). Every row is a slider or hex field reached by Tab; sliders nudge with the arrow keys (Shift for ten),
take typed values and reset. Outline widths, shadow offset and blur, glow strength, plate opacity and the gradient angle carry the keyframe
gutter: a value is stored in the look until it is animated, then in a clip parameter track (`text.look.outline.0.width`,
`text.look.shadow.x`, `text.look.glow.strength`, `text.look.plate.opacity`, `text.look.fill.angle` and so on); preview and export read the
track at each frame through the same composition and the exporter accepts these ids. Stopping the stopwatch keeps the value at the
playhead in the look as one undo step; removing a part removes its keys; only the last outline can be removed. A linked text style keeps its
link and the look becomes a local override. Values that overshoot their range between keys are held to it when drawn. Covered by
`TextLookRowsTests`, `NativeTextLookParameterTests`, `TextLookAnimationRenderingTests` and `TextLookExportAuditTests`.
Starter text styles (#284): eight styles ship with the app (Lower third, Bold title, Subtitle plate, Quote, Label, Outline title,
Soft shadow, Mono caption) as a JSON document with the copyright block (`TextStarterStyles`). They use the generic Sans and Monospace
families only, so no font file is added, and each sets its text against an outline or a plate that keeps a 4.5:1 contrast on a white, a
black and a mid-grey frame. They follow the user's own styles in the Style menu (and in ⌥⌘1…9), and a project copies one on first use.
The JSON is embedded in the source rather than a Swift Package resource, because the resource bundle is unverified on Windows and Linux.
Covered by `TextStarterStylesTests` and `TextStarterStylesRenderingTests`; Swift tests pending compilation.
Text style library and Style menu (#283): `<userData>/text-styles.json` (written through the durable writer) keeps the user's
styles for every project. The Text group's Style button opens a menu of those styles, each drawn as a sample with the text
painter, then the project's own styles the library lacks; picking one applies it to the selected text layers and copies it
into the project on first use (the project's copy of the same id wins afterwards), as one undo step. Save current as style
(named by the Style name field, else "Text style N"), Update style, Detach and Delete from my styles (the project keeps its
copy and layers keep their look) complete the menu. A corrupt or newer file is reported with its path, left untouched, and
the menu still opens. ⌥⌘S saves the selected text layer as a style (with no text layer selected it still splits scenes) and
⌥⌘1…9 apply the first nine styles; all are listed in the shortcuts card. Covered by `TextStyleLibraryTests` and
`NativeTextStyleTests`; Swift tests pending compilation.

Text reveals (#277): `clip.text.reveal` and `clip.text.unreveal` (`"v": 1`; unit characters, words or lines; style fade,
rise, grow or typeOn with an optional blinking cursor; stagger and unit length in frames; order forward, backward, center
or random with a seed) make a text layer arrive at the start of its clip and leave at its end. Units come from
`TextLayout.units`, so wrapping, letter spacing and right-to-left reading order match the static text; punctuation
arrives with the word before it. When the two reveals do not fit the clip both are compressed by the same factor
(`NativeTextRevealTiming.isCompressed`). A frame that shows every letter is drawn as plain text, so a layer without
a cursor is drawn unit by unit only while it animates. Reveals belong to the layer, not to a text style. Values outside the document rules
are typed validator issues; a reveal from a newer version is kept unchanged, not drawn, and noticed on open.
`TimelineEditor.setTextReveal` edits them in one undo step; the Moves-group rows are a later slice. Covered by
`NativeTextRevealTests`, `TextRevealTests` and `InspectorTextAuditTests`.

Text look, glow, plate and gradient (#280): `clip.text.look` also holds `glow` (radius, strength 0 to 1, colour), `plate`
(mode line or block, horizontal and vertical padding, corner radius, colour with alpha) and `fill` (a two-colour gradient
with an angle). The plate follows the line boxes of `TextLayout`: a line with no text gets none, and plates of neighbouring
lines that touch or overlap join without a seam. The gradient spans the ink of the whole text, so a
letter keeps its colour while the rest of a reveal arrives. A glow of strength 0 draws exactly as no glow. A look
that holds only an idle glow is no look at all. Sizes are in composition pixels and scale with the layer and the export
resolution. `TimelineEditor.setTextLook` validates and applies them in one undo step; the Look section is a later slice.
Covered by `NativeTextLookTests` and `TextLookFinishTests`.

Every user-facing ability of the MpVFX editor, with its status at this revision. The editor is native on every
host: it is drawn on its own 2D canvas and edits one JSON project document; nothing runs HTML, CSS, JavaScript
or a web view. The design audit in §11 is the floor for how the editor looks.

Status words:

- **done**: implemented natively, wired into the running editor, covered by tests.
- **partial**: some of it works; the gap is named.
- **missing**: no native code yet. The owner lane named after it is who builds it.
- **dropped**: deliberately not built. Each one says why.
- **n/a**: no user-facing behaviour of its own.

Owner lanes: **panels** (side panels behaviour: left sidebar, inspector, Renders tab), **panels-visual** (the look
of `Sources/MpvfxPanels`), **timeline**, **preview** (player/stage), **export**, **backend**, **color-engine**
(`Sources/MpvfxColor`), **audio**, **mac-shell** (hosts, dialogs, menus), **unowned** (nobody has it yet).

Visual match (last column): **exact** = drawn from the design tokens with the design's sizes, spacing, type
and states; **close** = tokens and layout match, a detail (icon glyph, animation, metric) differs; **n/a** = not
drawn yet. Panel visuals are being re-matched pixel by pixel by panels-visual (6f7c223 left sidebar, 6f8e67e right
panel); rows marked exact for panels are its target, checked by its snapshot tests.

Design tokens live in `Sources/MpvfxPanels/PanelTheme.swift` and `Sources/MpvfxTheme/ThemeTokens.swift` (the
`studio.*` / `panel.*` colours, the Tailwind neutral/zinc palette and the body type).

## 1. Shell layout

The shell is `[left sidebar | preview | right panel]` over a full-width timeline (`PanelFit`).

| Ability | Swift status | Visual |
| --- | --- | --- |
| Three-column top row over full-width timeline | done (`PanelLayout`, `EditorShellLayout`) | exact |
| Panel width fitting (preview floor 360, left 200…384, right 280…424, 40% cap, seams 3 px) | done | exact |
| Auto-collapse to rails below 860 / 700 px, "reopened" override | done | exact |
| Drag-resize seams (13 px hit zone, 52 px hairline, hover/active tints) | done | exact |
| Keyboard nudge of a focused seam (±16 px) | missing (panels) | n/a |
| Collapse / show sidebars (rail with show button), "Hide sidebar" | done | exact |
| Persist widths, collapsed state, right tab, left tab | done (`<userData>/panel-layout.json`) | n/a |
| Dockable Scopes panel (Window / Panels → Scopes), Program frame at the playhead, waveform / parade / vectorscope / histogram; Tab/Enter and arrows choose the kind, saved with panel layout preferences | done (`DockedScopesPanelTests`, `ScopesDockShellTests`); closed by default, dock beside the preview or anywhere in the workspace | n/a |
| Timeline height resize (min 100, preview floor 200), persisted | done (shell router, `panel-layout.json`); arrow-key resize missing | close |
| Splash ("Starting video editor…", "Connecting to project…") | missing (mac-shell) | n/a |
| Toasts (dismiss, technical details) | partial: player toasts (recording, remove silence); no technical-details expander (preview) | close |
| Save queue paused banner ("Retry saving") | missing: save failures raise an error dialog (mac-shell) | n/a |
| External file conflict banner (keep / reload, copy or download the draft) | partial: native reload-or-keep dialog on external change (e6aa32a); copy/download of the draft missing (mac-shell) | n/a |
| Error boundary ("Something went wrong", Reload Studio) | n/a (no React tree); crash reporting missing | n/a |

## 2. Left sidebar

| Ability | Swift status | Visual |
| --- | --- | --- |
| Media-first header row: the library ▸ event switcher (one menu of libraries and events), Import (the primary button) and "…" | done (panels UI over `DesktopBackend` libraries; `LeftSidebarPanel+Header.swift`, `MediaPanelTests`) | n/a |
| "…" menu: New library, Open library, New event, Import into the event (copy into library / link originals), Show library in Finder (Files, File Explorer), Rename event, Delete event, the event's projects (switch), Rename project, Delete project, New project, Open project…, Open existing standalone project, Recent projects | done (`LeftSidebarPanel+Menus.swift`, `testMoreMenuRunsEveryLibraryAndProjectAction`, `LibraryDeleteNavigatorTests`) | n/a |
| Library media (files of the event not yet in this project) and Exports as grid sections and filter choices; add to the timeline, relink and Save to… on the tile (hover button, context menu, Enter) | done (`MediaSections.swift`, `testLibraryMediaAndExportsAreSectionsWithoutDuplicates`, `testTileHoverActionAddsAttachesAndSaves`) | n/a |
| Export records "Save to…" | done: a finished export's tile saves with the export extension and reports errors without replacing an unapproved destination (`LibrarySaveToTests`, `LibraryServiceTests`) | n/a |
| The standalone project status | done: the switcher's tooltip and status-line hint | n/a |
| Tab bar Media / Scenes / Elements (Scenes only with sub-compositions, Elements only with blocks) | done (Elements never shows: blocks dropped) | exact |
| Tab persisted, ←/→ and ⌘1/⌘2 tab switching | done | n/a |
| "+ Import media" button (file dialog) | done | exact |
| Drag-and-drop import from Finder / desktop onto the bin | done: MacCanvasHost (file URLs) and GtkCanvasHost (text/uri-list) hand dropped files to the session, which imports them through the backend (the bin lists them); dropped over the timeline's tracks the clips are also placed from the drop time on, one after another, with the drop outline while hovering (`EditorSession+AssetDrag.swift`). The import probes each picture's natural size (sample aspect, rotation, JPEG EXIF orientation) so the first frame drawn is already the fitted box on every insert path; a clip whose size is still probing is not drawn | close |
| Grouped text looks in the Media sidebar: title, name strap, rolling credits, animated in/out and vertical-video styles | done: six plain-data recipes; click/Enter or drag adds editable text at the playhead, one undo; only the platform default installed sans-serif, no unimported resources (`TextLookPresetTests`, `TextLookSidebarSessionTests`, `TextLookPresetRenderingTests`) | shared text painter |
| Search media, filter menu (kind, timeline use, order) with its summary line and Clear, "No media matches", Clear search / Clear filters; the choice is kept between launches (`media-bin.json` in the user-data folder) and the Filter button opens from the keyboard (Tab, Enter) | done (`testFilterNarrowsByKindAndTimelineUseAndSorts`, `testEmptyStatesOfferTheWayBack`, `MediaBinFilterPersistenceTests`) | n/a |
| Sections Video / Images / Audio / Fonts / Library media / Exports with counts, timeline media first by default | done | n/a |
| Tiles on one inset and grid (2 columns at 280 and 364 pt, 3 at 409 pt): thumbnails filling a 16:9 tile, duration badge, a check when in the timeline, "Missing" for a library file whose original is gone, names on two end-truncated lines with the full name in a tooltip; hover, selection and focus states | done (shared `MediaThumbnails`; `MediaPanelLayoutAuditTests`, `MediaPanelSnapshotTests`) | n/a |
| Keyboard: Tab through the header and into the grid, arrows across and down the grid, Enter adds, Shift+Enter opens the tile's menu, Escape clears | done (`testKeyboardMovesTheSelectionAndRunsTheAction`, `testTabWalksTheControlsThenTheGrid`) | n/a |
| Audio rows: icon, name, duration, waveform bars | done | exact |
| Asset preview overlay / audition (play an asset) | missing (panels) | n/a |
| Drag from bin to timeline (insert at drop time/track) | done: a 4 px drag starts it, the drop inserts at the pointer's time on the track under it when the kind fits and the track is unlocked (`EditorSession+AssetDrag.swift`); while over the tracks the drop outline shows (1 px accent/60 inside the tracks area, `AssetDropOutline`); edge auto-scroll during the drag is missing | close |
| Option/Alt-drop a bin card onto a clip to replace its media | done: keeps timing, trim, transform, grade, moves and keyframes; reports missing source frames when too short; one undo step includes adding a new asset (`TimelineReplaceMediaTests`, `ReplaceMediaDragTests`). Keyboard replacement and a clip-menu chooser are not implemented | n/a |
| Drag from bin to stage | done: the shell router keeps pointer capture and converts to player points; the player highlights the drop and inserts at the playhead | close |
| Asset context menu: Add at playhead, Copy path, Rename, Delete (+ remove placements, undoable) | done | exact |
| Double-click / Enter adds asset to timeline | done | n/a |
| Scenes tab: list compositions, select, add, render, delete | partial: the native document has one sequence; the tab lists it | close |
| Elements (blocks) tab, block search/categories, add at current time, block params | dropped: no native equivalent | n/a |
| Empty state "Drop media files here" | done | exact |

## 3. Right panel (inspector + renders)

The flat inspector is the one inspector: one accordion group open at a time.

| Ability | Swift status | Visual |
| --- | --- | --- |
| Header: hide button + Design / Renders (n) tabs | done | exact |
| Empty selection: the Composition section | done: with nothing selected the Design tab edits the composition size (preset select: Landscape 16:9, Portrait 9:16, Square 1:1, Vertical 4:5, 4K 16:9, Custom; W and H fields; the current size and ratio). One undo step, saved in `project.json`; untouched media clips refit, placed clips and text keep their size and offset from the centre (`InspectorPanel+Composition.swift`, `TimelineEditor.setCanvasSize`, `NativeCompositionSize.swift`) | close |
| Multi-select card with Group / Hide | partial: count and clear; Group and Hide missing (panels) | close |
| Element header: kind icon, name, meta, reset all, clear selection | done | close |
| Header hide toggle, Ungroup (⌘⇧G) | missing (panels) | n/a |
| Accordion: one open group, others as summary rows | done | exact |
| Value tiers (default / explicit default / custom + reset ↺) | done | exact |
| Convert layer moves to keyframes (`TimelineEditor.convertMovesToKeyframes`) | conversion API implemented: one undo step, existing keys retained; sparse move segments with frame samples where combined animation needs them (#275). Swift regression tests added; not run in the authoring environment; user-facing command entry remains to be wired | exact at project frames, pending CI |
| Transform: X, Y, W, H, rotation, scale | done (undoable, keyframes at the playhead when animated; audit tests 0996b1e) | exact |
| Transform: lock size / scale ratio | implemented (#450): shared per-clip lock beside Size and Scale X/Y; coupled edits preserve the current ratio, key at the playhead and undo together; stored as optional `scaleRatioLocked`. Swift tests added; not run in the contribution environment (toolchain unavailable) | close |
| Transform: layer order | done: the Layer order field writes the clip's `layout.zIndex`, the stacking key preview and export share (the stage menu's z-order writes the same key); empty / reset returns to track order; test | close |
| Transform: flex align/justify/direction/gap | dropped: flex layout of web containers has no native counterpart | n/a |
| Keyframe diamond and prev/next per property | done: with the stopwatch (start / stop animating, keeping the playhead's value) on the same row | close |
| Keyframe easing presets (hold / linear / ease in/out) | done (setOutgoing) | close |
| Keyframe easing custom curve handles, per-segment ease list, apply to all | done in the Keyframe Easing panel (the right panel's Easing tab; the inspector's "Easing…", the keyframe menu's "Edit Easing…", the ☰ menu and macOS View > Keyframe Easing open it): value and speed graphs with draggable speed handles, zoom and pan, the segment curve with handles and a motion preview, presets plus the project's own (saved in `project.json`), copy / paste, influence and speed numbers, F9 / ⇧F9 / ⌘⇧F9 easy ease; every edit applies to every selected key in one undo step. Separate dimensions (#193) converts straight position keys to independent scalar X/Y tracks in one undo step; exact rejoin requires matching key times and easing. Spring and bounce (#192) remain disabled (`docs/KEYFRAME_EASING.md`) | close |
| Ease curve editor (cubic bezier handles, spring, bounce params) | partial: cubic bezier handles work; spring and bounce parameters are missing (panels) | close |
| Arc motion (needs 2+ position keyframes; auto-rotate; reset control points) | done: Transform group rows (the note under 2 keyframes, Arc Motion switch, Auto-Rotate, curviness 0-3 per segment) write `setMotionPath` / `setAutoRotate`; preview and export draw the same curved path, and export now adds the auto-rotate tangent like the preview (it ignored it before); one audit test per control. Not ported: Reset of hand-placed bezier control points (no stage handles for them) | close |
| 3D transform: tilt X/Y, roll, depth, perspective, scale; cube widget; keyframe; reset orientation | missing (panels; recording writes 3D rotation, the inspector has no rows) | n/a |
| Style: opacity | done | exact |
| Style: blend modes (Normal, Multiply, Screen, Overlay, Add, Soft light, Darken, Lighten) | done: a Blend select beside Opacity in the Style group, one undo step per pick, reset back to Normal; saved as `clip.style.blend` (absent = Normal). Each blended layer is painted alone, then mixed pixel by pixel with what is under it by `BlendShader` (the W3C separable blend functions); a preview frame holding a blended layer is painted on the raster surface export uses, so the two give the same bytes. The shading body (`MpvfxColor.metal`) carries the same functions and the Vulkan and Direct3D 11 sources are regenerated from it | close |
| Adjustment layers: grade the composite below | partial: `clip.adjustment` (optional, omitted when absent) on an element clip; its grade and effects apply to everything painted below it for its duration, opacity mixes adjusted over unadjusted; same painter in preview and export. Creating and drawing them on the timeline is #327 | partial |
| Style: solid fill, stroke (width 0-200, none/solid, color), shadow presets (none/soft/lift/glow) | done: stored on the clip as `clip.style` (validated, JSON round-trip tests); the preview draws fill, inside stroke and shadows with the clip's transform; export pads the box with the fill, draws the stroke with `drawbox` and lays Gaussian-blurred shadows under the box on both the static and the keyframed path (real-render tests); one audit test per control | close |
| Style: gradient / image fill, dashed and other stroke styles, blend, layer blur, backdrop, border radius, overflow | missing (panels + preview + export) | n/a |
| Color picker (hue, alpha, hex, mixed) | partial: fill and stroke take a hex field (#rgb, #rrggbb, #rrggbbaa, "transparent"); the hue/alpha picker popover is missing (panels) | n/a |
| Crop: start/apply/cancel/reset, per-side and All insets, link edges | done | exact |
| Mask inset rows | missing (panels) | n/a |
| Clip timing: start, end, duration | removed on purpose (2026-10-13): the timeline rows move, trim and split clips; speed stays as Rate in Media (see §13) | n/a |
| Media: volume, muted, rate, media start, play video sound | done | exact |
| Media: fit (Fit, Fill, Stretch) | done: the Media group's Fit select on video and image clips, one undo step, with the reset back to Fit; saved as `clip.fit` (absent = Fit, so older projects open and save unchanged). Fill covers the box keeping the aspect and clips the overflow; Stretch maps the picture onto the box; an untouched Fill or Stretch clip's box is the whole frame. Preview and export draw it with one painter (`NativeClipLayout.swift` `nativeMediaRect`, `PreviewComposition.swift`, `InspectorPanel+MediaFit.swift`) | close |
| Layout grids (#321) | partial: pure split-screen/PiP plans and one-step undo, existing transform/crop/fit fields; geometry and refusal tests. The stage's Layout menu (Option+Cmd+G) with diagrams and gutter and margin fields, Option+arrows for the picture in picture corner and Option+Cmd+[ / ] for swapping cells apply them in one undo step (#322; they act on the layout the menu applied last, which is not stored in the project) | n/a |
| Media: loop, object position | missing in the native document (panels + preview) | n/a |
| Align / distribute | done (#449): six align buttons in Transform, frame/selection reference; three or more visual clips distribute with equal edge gaps. Multi-selection supports the same keyboard-operable controls. Existing position parameters are written at the playhead when animated, in one undo step. Only the changed component is keyed, preserving 2D path tangents and the untouched axis; a single selection uses the frame reference; preview/export share their existing painter (`AlignmentTests`, `AlignmentInspectorTests`, `AlignmentPainterTests`) | exact |
| Text: content, multiple fields, font picker, size, weight, color, align, letter spacing, line height, case/style | partial: native text layers (`clip.text` on a Text element asset; T adds one at the playhead). The Text group comes first, in this order: Content (`\n` breaks a line), Font (family name), Size, Weight (number or label), Letter spacing (px/em), Line height (multiple, %, px, normal), Align L/C/R/J, Case · Style, Color (hex). Preview and export draw one layout (`TextLayout`: wrap at the box width, half-leading line boxes, justify, per-character spacing); export rasterizes it with the preview's renderer into a still the clip renders like an image, so transform, crop, style and opacity apply. Missing: several text fields per layer, the font picker popover, the colour picker | close |
| Import local font files | partial: fonts import into the media bin (Fonts category); a text layer uses an installed family by name, not an imported file yet | n/a |
| Grade: presets, intensity, primary adjust, color wheels (shadows/midtones/highlights with hue/amount/level and reset) | done; renders in preview and export (color-engine, 3fe63d2 / 5dbd897), on the GPU (Metal) on macOS, graded off the main thread at display size in preview | close |
| Grade: curves Master/R/G/B, Hue vs Hue/Sat/Luma, Luma/Sat and Sat/Sat; click or Enter adds a point; delete; reset | done; renders | close |
| Grade: secondaries (add/delete selection, hue/sat/luma qualifier, correction) | done; renders. The "Sample color from frame" eyedropper keys the selection from the graded frame in the inspector, and "Pick on stage" (#300) clicks a colour on the stage and samples the ungraded source (a 5 x 5 average) through the same stage eyedropper as the colour key | close |
| Grade: custom LUT dropdown and import, LUT strength | done; renders | close |
| Grade: finish (vignette midpoint/roundness/feather, grain size/roughness) | done; renders | close |
| Grade: copy grade to current file media / all project media | done | close |
| Grade: collapsible sections (Looks, Primary, Color wheels, Curves, Secondary color, Custom LUT, Finish), kept between launches; the Looks header names the active look or "Custom"; look tiles preview the clip's grade with the look applied | done (#175; `GradeSectionsTests`) | close |
| Saved looks: save, rename and delete named grade/effect looks in user data, apply to selected clips | implemented (#456): Design’s Saved looks group; name field and buttons are keyboard-operable. Durable `looks.json` writes; one apply undo step; missing LUT is a typed actionable error. Saved effects use the existing preview/export painter (`UserLookTests`, `UserLookDurableWriteTests`, `UserLookRenderParityTests`) | close |
| Grade: Auto balance (Exposure, Warmth and Tint from the frame's statistics; one undo step; Tab + Enter) | done (`AutoBalanceTests`) | close |
| Grade: Match reference look (choose another visual clip; Exposure, Contrast and Offset from exact frames and alpha-weighted channel/luma statistics; context-bound pending work; editable, one undo step; Tab/Enter) | done (`LookMatchTests`, `LookMatchInspectorTests`, `LookMatchPainterTests`) | close |
| Grade: scopes (histogram, RGB parade, vectorscope, refresh) | partial: luma waveform, RGB overlay, RGB parade, vectorscope with targets, skin line and zoom, luma + RGB histogram and false colour work for the selected clip or the composited program (Clip / Program switch), up to four at once (`docs/SCOPES.md`); CIE diagram and a full-size view are missing | close |
| Grade: hold to show original; captured-frame preset preview thumbnails | missing (panels) | n/a |
| Effects: amount per stylize effect (18), reset effects | done; renders in preview and export (Metal kernels on macOS, incl. blur/bloom/Kuwahara passes) (schema in `docs/EFFECTS.md`) | close |
| Effects: families with add-effect menu (apply defaults), per-effect settings (sizes, angles, glitch blocks…), palette picker and custom palette | done: select lists with keyboard choice, per-effect bypass retaining settings in preview/export, clean removal and fresh add defaults, shader-order active list, validated shared Ink/Paper fields and palette reset (#184) | close |
| Clip effects other than the grade (listed with enable toggle and remove) | partial: listed and toggleable; not rendered, and export refuses them | close |
| Audio FX module presets and A/B (#210) | done: each module header offers factory settings, library user presets, A/B and Copy A to B; recall and compare commit once for undo. User settings are saved in the owning library Catalog.sqlite and recalled into the selected slot on any matching effect. Optional paramsB/activeSlot keys retain older chain serialization; live slot switches use the 20 ms rebuild crossfade. | close |
| Audio FX rack meters (#206) | done: input and output level bars with dB readouts on every module card and a gain-reduction bar (0 to -24 dB, one-second peak hold) beside the compressor, limiter, gate and de-esser curves, following the sound being heard while playing. Loudness (LUFS) metering and the spectrum are out of scope. | `FxMeters.swift`, `InspectorPanel+AudioFxMeters.swift` |
| Audio FX: presets by family, EQ (Tone) bands, signal chain with bypass / remove / clear | done (edits `audioFxChain`, undoable; playback and export hear it) | close |
| Audio FX: live slider and graph-handle drags, module header drag reorder, Alt+Up/Down | done on clip and bus racks; intermediate updates at most every 30 ms, one undo per completed gesture; Escape cancels | close |
| One-step voice clean-up: noise reduction and dynamic levelling, strength, before/after | implemented (#461): Clean up voice, Strength (controls both stages), Listen before/after and Remove clean-up in the Audio FX rack; keyboard operable, undoable and saved in the existing project FX chain. Playback and export share the DSP; denoise learns from the first 500 ms (`VoiceCleanupTests`, `VoiceCleanupInspectorTests`) | close |
| Audio FX: parametric EQ (#207) | partial: Equaliser with up to eight bands (bell, shelves, low and high cut at 12/24/48 dB per octave, notch), per-band frequency, gain, Q and bypass; a graph point per band (drag, Alt-drag or wheel for Q, double-click to add, Delete to remove, arrow keys); response equals the unit within 0.05 dB; live equals export; automation targets `fx.<node>.band<k>.<param>`. The live spectrum behind the curve waits for #206's meter ring | close |
| Audio FX: add menu with descriptions, per-node parameter editing, move up/down | missing (panels; coordinate with swift-audiofx-hang on these rows) | n/a |
| Audio FX: voiceover carve, audition, preset run amount | missing UI (panels); DSP exists in `MpvfxAudioGraph` | n/a |
| Audio FX: Even Out (the leveller, #314) | done: an effect in the Dynamics family of the rack (clip and group racks) with one Amount, 0–100 %, default 65 %. It follows the leveller's recipe as the sound streams (4096-frame windows, the loud end heard so far as the target, at most 12 dB up or down, 0.35 s attack, 0.9 s release), so preview and export render the same samples. At Amount 100 % a quiet phrase 18 dB under a loud one ends 6 dB under it. The offline analysis that writes an automation lane (`AudioLeveller.result`) is not used by the rack (`LevellerUnitTests`, `AudioFxLiveEditTests`) | n/a |
| Audio group bus rack (opened from the timeline group header FX / name buttons) | done (de10f47): the inspector shows the bus's FX chain and Group volume; a popover form is not drawn (panels-visual) | close |
| Audio group volume | done | exact |
| Dockable Mixer (`mixer`): per audio track gain in dB, pan, mute/solo, and live peak/RMS | done: Window/Panels; persisted gain/pan and undo; same graph for playback/export | n/a |
| Renders tab: format / output size / frame rate / quality, custom width, Export | done (settings in `preferences.json`; export through `RenderRun`, 38d06b3). Output size scales the composition with its aspect kept: "Composition" (its own size), 720p … 8K by the short edge (720p of a 9:16 composition is 720×1280), or a custom width with the height following (`CompositionRenderResolution.swift`); a fixed preset saved earlier reads as its short edge. Formats are the media engine's: MP4 and MOV (PNG, alpha); WebM is not offered (a saved WebM setting shows "WebM (not supported yet)" and Export refuses it) | close |
| Renders tab: named export presets | implemented: save or update a name, apply all settings, and delete; per-user `render-presets.json` uses the durable writer. Unreadable or malformed files are reported with their path and preserved; unsupported formats remain visible with a reason and cannot be applied | close |
| Renders tab: export several versions in one run (⇧⌘R) | implemented: a checklist of the export presets; one render per checked preset, one after another, named `<project> – <preset>` without replacing a file; per-version cancel and retry; a preset may render at its own composition size without changing the project | close |
| Render list: progress, stage, cancel, delete, reveal, retry, hide finished, history across launches, thumbnails | done (38d06b3; real-render test) | close |
| Render list: ETA | missing (panels) | n/a |
| Caption property panel (style, animation entrance/exit/highlight, transform) | missing (unowned) | n/a |
| Classic inspector (Layout, Stacking, Z-index, classic style/media/text sections) | dropped: the flat inspector is the product | n/a |

## 4. Preview / canvas (preview and mac-shell lanes)

| Ability | Swift status |
| --- | --- |
| Multi-track composited preview with crop, transform, opacity; hidden tracks and hidden clips left out | done (player) |
| Move / resize / rotate handles, crop handles, marquee, shift multi-select, group move | done (player): the transform box has eight handles (edges stretch Size W or H; corners scale, keeping the aspect on images and video unless ⇧, free on text and shapes unless ⇧; ⌥ scales about the anchor), rotation by the chip or just outside a corner (⇧ 15° steps), a draggable anchor that scale and rotation pivot on (double-click recentres it; kept for the session, not saved: the document has no anchor parameter), ⇧ axis lock on moves, ⌘/Ctrl drags without snapping, resize snapping of the dragged side, a W × H / angle / X Y readout beside the cursor, one undo step per drag, keyframes at the playhead on animated properties, locked tracks refused; 24 pt targets at any zoom (`PlayerController+Transform.swift`, `TransformBox*Tests`). Native system cursors on GTK, AppKit and Win32 follow the box and stay synchronized after modifier/capture changes and Settings redraws without pointer motion (`StageHostCursorTests`, `StageHostCursorRefreshTests`). Not built: flip by dragging past the opposite side, skew (no document parameter) |
| Snap guides & toolbar, grid overlay (thirds/quarters/center, snap to grid) | done (player) |
| Arrow-key nudge (1 / 10 px, one commit per burst), Esc cancels a drag | done (player) |
| Record motion (position, rotation, 3D rotation, opacity, scale, depth): Record or R arms; a press on the selected layer or a handle starts a take that plays from the playhead, the layer keeps its grab offset, release commits one "Record motion" undo step, Esc cancels or disarms; locked and hidden layers refused; one sample per frame, simplified | done (player; `PlayerController+Record.swift`, `GestureRecording.swift`; `RecordMotionTests`, `RecordMotionShellTests`) |
| Canvas context menu (z-order, delete) with the crossed-sibling flash | partial: z-order and delete work; copy and paste are missing |
| Asset drop on the stage (insert at playhead) | done: bin cards drag into it (`EditorSession+AssetDrag.swift`) |
| Preview zoom / pan (wheel, pinch, middle-button drag), zoom readout, fit button | done (player, hosts forward the middle button) |
| Stage frame at the composition size (landscape, portrait, square, custom), letterboxed in the viewport; follows a size change at once | done (player; `PortraitPreviewTests`) |
| Snap, grid, zoom, playback rate, mute, volume persisted (`<userData>/ui-preferences.json`) | done |
| Reverse playback / J-K-L shuttle without per-frame seeks | done (chunked reverse decode) |
| Fullscreen (button, F, Esc), chrome hidden while playing | done |
| Inline text editing toolbar | missing: text layers exist (edited in the inspector's Text group); no on-canvas editing yet |
| Composition breadcrumb | n/a: no sub-compositions in the native document |
| Color grade and stylize effects in the preview | done: raw frames cached, graded off the main thread at display size (Metal on macOS with the source frame kept on the GPU between edits, CPU shader on Linux with a 960x540 draft first); draws never wait, rapid edits coalesce to the newest value; a grade edit never restarts a decoder or flushes the cache |

Deliberate deviation (user decision, 2026-10-13): every outline that marks a media item's real bounds on the stage is a
square, pixel-aligned rectangle (radius 0, edges snapped to device pixels). Handles keep
their shape (`PlayerView+Outlines.swift`).

- Selection outline / transform frame: square 2px.
- Multi-select member outlines and group box: square 1px / 2px.
- Marquee candidates and marquee box: square, pixel-aligned.
- Crop frame and its edge lines: square, pixel-aligned; the crop mask clips the media to a square, pixel-aligned box.
- Hover outline: square 2px.
- Asset drop target on the stage: square 2px over the composition frame.
- Stage / composition frame (project-resolution rectangle) and its clip: square, pixel-aligned 1px border.
- Z-order crossed flash: square 2px.
- Snap guide lines: pixel-aligned 1px.
- Media content: drawn and exported with square corners (no rounded clipping in preview or export).

## 5. Timeline (timeline lane)

| Ability | Swift status |
| --- | --- |
| Move, trim, split, multi-select, marquee, razor (⇧ splits all tracks), delete | done |
| Split at scene changes (#447) | implemented: selected constant-speed video, toolbar scissors or Cmd/Ctrl+Alt+S while timeline/player focused; RGB frame difference at 64×64, threshold 10–90% (click percentage to cycle, Cmd/Ctrl+Alt+[ / ] to adjust), progress, click again or Esc to cancel, one undo step. Speed ramps and held frames are refused. Threshold is a transient analysis option; resulting clips use the existing document format. Swift tests pending compilation. |
| Nested clips: document and nest / un-nest plans (#328) | partial: nested sequences stored once and shared by clips, validated (cycles, unknown ids, frame rate), Nest / Un-nest / Make unique as undoable plans. No shortcut or UI yet (#330); not drawn or heard yet (#329). Tests run on Linux. |
| Slip (Y tool, ⌘/Ctrl+⌥ drag) and roll (roll tool, ⇧ drag on a shared edge) | done (one track; no two-up source monitor during the slip) |
| Ripple edits, close gap / close all gaps, track add/remove/reorder, snapping, copy/paste | done |
| Clip names and enable/disable (#445) | done: F2 / Rename… gives a clip its own saved label without changing its media filename; Shift+E / Enable/Disable skips the clip in preview and export (picture and sound), keeping its placement. Undoable; locked tracks refuse edits. The clip menu scrolls inside short panes and supports keyboard navigation (`ClipIdentityTests`, `DisabledClipAudioTests`, `TimelineClipMenuOverflowTests`) | close |
| Toolbar: tools, snap, keyframe, auto-keyframe, split, remove silence, add beat, track height 32–96, zoom slider/in/out/percent (1e3a90f) | partial: everything works; Add beat adds a hand mark to the selected audio clip (#289) |
| Remove silence (backend silence detection → one undo step, result toast) | done (de10f47) |
| Add beat at playhead, beat strip (drag to move, ⌥-click delete), beat edits persisted (#289); Cut to beats, ⇧⌘B (#291): the selected clips on one track are laid end to end from the first one's start, each cut on the last beat mark inside the clip (trimmed at its out point, never extended; a clip no mark falls inside keeps its length and a notice names it), one undo step, refused with a reason when no music clip with marks lies under them, the track is locked or another clip is in the way (`TimelineEditor+CutToBeats.swift`, `TimelineCutToBeatsTests`) | partial: Find beats (#290) in the audio clip menu analyses the clip's slice of its media off the main thread (onset strength by spectral flux, tempo by autocorrelation in 60-200 BPM, beats tracked near the tempo grid; `BeatAnalysis.swift`), can be cancelled, writes nothing until it finishes, and replaces only the marks an earlier analysis wrote (`beats.analysis`), never hand-placed ones; every 2nd or 4th beat and the sensitivity are stored with the marks but have no control yet (the menu uses 0.5 and every beat). Moving an analysed mark makes it a hand-placed one (`TimelineBeatSearch.swift`, `TimelineBeatAnalysisTests`) |
| Keyframe lanes, keyframe navigation in lane headers, group keyframe toggle (6671f11) | done |
| Keyframe diamond context menu (delete, delete all, ease presets) | partial: right-click a diamond for Move to Playhead, Linear / Ease In / Ease Out / Ease In-Out / Hold (checked when every target key shares it), Edit Easing… (opens the Keyframe Easing panel on the keys), Delete Keyframe(s) and Delete All Keyframes (the clip bar's channels, or the lane's group); it acts on the key selection when the diamond is part of it, each edit one undo step (`TimelineKeyframeMenu.swift`); "Edit Incoming Segment Ease…" is not ported |
| Audio groups: create, header FX count, FX button / name open the bus rack, detach/reattach audio, mute | done |
| Detach / Reattach audio from the clip menu: offered on any video clip with a media file (native clips carry no preview binding); detach probes the file for an audio stream, puts a linked audio clip on a new audio row with the same timing, trim, rate, gain, group, FX and automation and mutes the video (its Mute row hidden); reattach refuses after a move / trim / retime or a broken link with a message naming why; one undo step each; preview and export play the sound once | done |
| Clip fades: fade-in and fade-out lengths on a clip (`fadeInFrames` / `fadeOutFrames`, independent of keyframes), a linear gain ramp on the clip's sound heard the same in playback and export; split keeps the fade-in on the left part and the fade-out on the right, trims and speed changes clamp them (#85) | partial: in the document, playback and export (`NativeClipFade.swift`, `AudioGraph.swift` `ClipFadeRamp`). On the timeline (#90) a small handle at a clip's top-left and top-right corner is dragged to set the fade-in and fade-out (whole frames, snapping when it is on, one undo step; it cannot pass the other fade or the clip's end; a locked track refuses it), the ramp is drawn on the clip, clips under 24 px wide show no handles, and the clip menu has Fade In, Fade Out and Remove Fades (`TimelineController+Fades.swift`, `TimelineView+Fades.swift`, `TimelineEditor+Fades.swift`; `TimelineFadeTests`). Titles and other elements have no fade; video opacity is #89 |
| Volume automation lanes, automation selection menu (Simplify), value input | partial: automation plays and exports; lane editing UI partial |
| Filmstrips and waveforms from the shared media cache, Show thumbnails toggle (314d72a, 71fdbd6) | done |
| Steady shot: global motion analysis of a clip range, cached in `.motion-cache/` (analysis only, #304) | partial: analysis and cache done (`GlobalMotionTests`); smoothing, correcting transform and controls missing (#305, #306) |
| Undo history persists across sessions per project (751c6c7) | done |
| Clip context menu (split, cut, copy, paste, duplicate, thumbnails, mute, keep audio pitch, detach / reattach audio, delete), track gap context menu | done |

The timeline lane's 314d72a added its own filmstrip cache; 71fdbd6 moved strips and peaks onto the session's one
`MediaThumbnails` cache.

## 6. Export (export lane)

| Ability | Swift status |
| --- | --- |
| Media-engine export of the native document (MP4 H.264 + FLAC, MOV PNG + LPCM with alpha; WebM refused; multi-track, crop, keyframes, audio groups/FX/automation, presets, fps, quality, range) | done |
| Color grade and stylize effects in export (5dbd897) | done; graded on the GPU (Metal) on macOS, CPU shader on Linux |
| Other clip effects | refused with a message (no renderer) |
| Render queue UI, history, cancel, reveal (Renders tab) | done (panels, 38d06b3) |
| Export loudness target and true-peak ceiling (#315): Renders tab Loudness (Off, −14/−16/−18/−23/−24 LUFS) and True-peak ceiling (−0.5 to −3 dBTP, default −1) | done: export measures integrated loudness per ITU-R BS.1770 (https://www.itu.int/rec/R-REC-BS.1770) and EBU R128 (https://tech.ebu.ch/publications/r128), checked 2026-11-02, over the exported span (the range only for a range export), applies one gain to the target, and the lookahead limiter with a 4x-oversampled true-peak check holds the ceiling; if the ceiling stops the target being reached, the output is quieter than asked. The limiter's own detector stays sample-peak. Off leaves the mix and history record unchanged; otherwise `<output>.meta.json` gets an optional `loudness` object {v:1, target, truePeak, measured, measuredTruePeak} and the Renders history row reads "-23.0 LUFS target, measured -23.1". Settings live in preferences (`hf-studio-render-settings`, optional `loudness` {v:1, target, truePeak}; Off writes nothing). The true-peak reader is a 48-tap windowed-sinc 4x oversampler, not the BS.1770-4 Annex 2 table, so it can differ from a certified meter by a few hundredths of a dB. Covered by `MasterLoudnessTests`, `ExportLoudnessTests`, `ProjectRendersLoudnessTests`, `RenderLoudnessLabelTests` |
| Library exports (snapshot, export record) | done (backend; Renders tab tracks them) |

## 7. Project, history, files (backend lane)

| Ability | Swift status |
| --- | --- |
| Create / open / save project, durable transactions, autosave each edit | done |
| Media import with codec policy | done |
| Undo/redo, persisted across sessions | done |
| External file change detection, reload or keep | done |
| Open projects saved by earlier versions (older `mediaEngine` names or none; element layers from an earlier version of the editor kept unchanged, skipped in preview and export, one notice on open) | done (`NativeMediaEngine`, `isUndrawnElementClip`; `ExportStartOutcomeTests`, `MediaTimelineTests`, `NativeProjectDocumentTests`) |

## 8. Menus, dialogs, shortcuts

| Ability | Swift status |
| --- | --- |
| Playback: Space, J/K/L, M, ⇧L, ←/→, ⇧←/⇧→, F | done |
| Keyframes: K, Del, , / ., H, U, R | partial (K, Del, , / . nudge, U, R done; H missing) |
| Editing: ⌘C/⌘V/⌘X, S, ⌘G/⌘⇧G, Del, ⌘D | partial (timeline lane) |
| Undo/redo ⌘Z / ⌘⇧Z / Ctrl+Y | done |
| Panels: ⌘1 / ⌘2 switch left sidebar tab | done |
| Work area: I, O, ⇧I, ⇧O, A, E | done |
| Import ⌘I, Save ⌘S | done |
| Shortcuts panel (every shortcut by section) | done (`ShortcutsPanel.swift`) |
| Speed menu, volume popover, loop playback | done |
| Native menu bar (File / Edit / View) | partial (mac-shell `MenuModel`) |
| Settings window | done: Cmd/Ctrl+, (macOS: MpVFX > Settings…) opens a Settings card over the editor with appearance (System/Light/Dark), interface size (100–200 %), audio output device, preview cache size and the default export folder, persisted in `<userData>/preferences.json` and fully keyboard-operable (`SettingsPanel.swift`, `InterfaceScaleTests`; see the Settings rows in [STATUS.md](STATUS.md)) |

## 9. Recording, captions, other

| Ability | Swift status |
| --- | --- |
| Record motion (Record control with armed and recording states, stage outline and banner, trail, auto-stop, one undo step) | done (preview) |
| Captions: caption track in the document, SRT import and export (backend) | partial: no menu entry yet (see `STATUS.md`) |
| Captions: caption timeline lane, cue move, trim and text editing | done (#91, see section 13) |
| Captions: caption look (font, size, outline, plate, position, safe area) stored on the track and drawn in the preview | done (#285, see section 13) |
| Captions: caption property panel to edit the look, Edit captions entry in the preview | missing (unowned) |
| Telemetry, crash prompt, feedback card | not part of the product |
| Packaging and installers | partial: macOS disk image, Windows per-user setup.exe and Linux .deb; CI has built, installed and launched all three, and their smoke checks passed (see `STATUS.md`) |

## 10. Conditional features

Features that only show in some states, and what the editor does with each.

| Feature | Status |
| --- | --- |
| Flat inspector | done: the only inspector; sliders take Tab focus, arrows nudge (Shift ×10, Home/End for bounds), Enter edits the displayed value, and Delete/Backspace resets; repeated keys share one undo step (#174) |
| Timeline row virtualization | n/a: the canvas timeline draws visible rows only |
| Show thumbnails toggle | done (toggle persisted) |
| Test hooks | `MPVFX_SMOKE_*` environment hooks |
| Feedback card, crash feedback prompt, telemetry | not part of the product |
| Scenes (sub-sequences) | partial (one sequence) |
| Inline text toolbar (bold / italic / underline / colour) | missing |

## 11. Design audit (2026-10-13)

Every item of the owner's screenshot review, with its status now.

| Item | Status |
| --- | --- |
| Libraries header with New library / Open | done; moved into the Media panel's "…" menu (2026-10-21) |
| Library picker; Event/"Media" picker + New event; Project picker + New project | done; the library ▸ event switcher, projects and New event / New project in "…" (2026-10-21) |
| Collapsible "Library media (N)" and "Library exports (N)" | done; now the Library media and Exports sections of the grid (2026-10-21) |
| Show library in Finder; Open existing standalone project | done; in "…" (2026-10-21) |
| "+ Import media" button; collapse-sidebar control | done; Import is the header row's primary button (2026-10-21) |
| Search assets field | done; Search media with the filter menu (2026-10-21) |
| Media bin grouped by type with real thumbnails, duration badge, "Added" badge, filenames | done; the "Added" badge is a check now, names wrap to two lines (2026-10-21) |
| Player top bar: Record, Crop, snap/magnet toggle, grid/guides dropdown | done (preview) |
| Real decoded video frame | done (preview) |
| Selection outline with corner handles | done (preview) |
| Transport: timecode, play, volume, speed, loop, fullscreen, captions | partial: everything works except the captions button |
| Right panel collapse toggle; Design / Renders (N) tabs | done |
| Selected clip header: name, reset, visibility, close | partial: name, reset and close work; visibility is missing (panels) |
| Color wheels Shadows / Midtones / Highlights with wheel, slider, Hue / Amount / Level, per-wheel reset | done |
| Curves Master, R, G, B, Hue/Hue, Hue/Sat, Hue/Luma, Luma/Sat, Sat/Sat; editable graph; reset | done |
| Secondary color: add / delete selection, eyedropper and Hue / Saturation / Luma qualifiers | done: gradient ranges with two 24 pt keyboard-adjustable handles, softness, live selection matte and one undo step per drag (#181) |
| Custom LUT dropdown | done |
| Finish section and the other sections (transform, crop, opacity) | done |
| Timeline toolbar: select, blade, link/ripple, keyframe add/navigate, tools, track height, zoom | done (timeline) |
| Track header: name, clip count, eye, speaker, FX | done (timeline) |
| Filmstrips, waveforms, adjustment ("Color") strip | done (timeline) |
| Selected clip outline; mm:ss ruler; playhead | done (timeline) |
| Same palette, typography, spacing and icons | in progress (panels-visual; snapshot tests) |

## 12. Dropped on purpose

| Ability | Why |
| --- | --- |
| Elements/blocks registry tab and block params | No native equivalent |
| Telemetry and feedback card | Not part of the product |
| Animation cards (tween presets) | Native keyframes cover animation |
| Attribute / style / source patching panels | Every edit is a native document command |
| Classic inspector | The flat inspector is the product |
| Inspector Clip timing group (start / end / duration fields) | Removed 2026-10-13 at the user's request: unnecessary and confusing next to the timeline thumbnail rows, which already move, trim and split clips. The document model and the timeline trim/split/move commands are unchanged; playback speed stays in the Media group (Rate). Timing coverage moved to timeline-gesture tests (InspectorRenderAuditTests `testTimeline*`). |

### De-esser (#209)

The Dynamics rack offers **De-ess**, a version-2 split-band processor with a stereo-linked 4–10 kHz detector (default center 6.5 kHz), frequency in Hz, threshold/range in dB, attack/release in ms, and a detector-listen choice. Its detector-level transfer curve uses the same gain law as processing; the unaffected low band is recombined with the attenuated high band. `DeesserTests` covers sibilant reduction, low-tone preservation, stereo linking and listening; `AudioFxLiveEditTests` covers registry and live/export parity. Its gain-reduction bar is the rack meter (#206).

### Design compositing and value alignment (#187)

Style starts with a Compositing block: Opacity, Blend and the opacity easing shortcut, followed by appearance. Edit Easing remembers Style as the opacity property's home while opening the existing Easing tab. Stacked number fields, slider values, segmented rows and Blend reserve the same trailing accessory gutter as ordinary rows; the existing 24 pt keyframe targets remain. Record motion uses the toolbar's existing resting/hover fill and the shared text line layout. Blend persistence and preview/export rendering reuse the existing implementation.
Grade and Effects small controls (#185): reset/remove/add/refresh cells and scope labels are at least 24 pt, with a full-target hover wash. Wheel resets, settings gears, group resets and effect/secondary icon actions record names on their hit regions. `TargetSizeTests.testGradeAndEffectsTargetsAndHover` audits authored Grade/Effects states at 409, 364 and 280 pt in both appearances, including selected curve points and open Vignette settings.
### Text unit API (#276)

`TextLayout.units(_:width:on:)` returns grapheme clusters, native words and wrapped line boxes.
Each unit carries a half-open UTF-16 range into the original text and a typographic rectangle relative
to the layout origin. Units stay in logical reading order on RTL lines. Empty lines keep a line box;
wrapping delimiters and newlines carry no glyph box. Words contain letters or numbers; whitespace,
punctuation-only spans and emoji stay available as clusters. Native word boundaries come from Pango
log attributes, Foundation's platform word enumerator, and Windows Uniscribe `ScriptBreak`; Windows
shaped boxes come from DirectWrite hit testing. Dictionary segmentation of contiguous CJK can differ
between hosts; the shared expected-count corpus uses separated ideographs.

`TextLayout.draw(_:in:on:selecting:opacity:)` accepts cluster, word or line selections. It paints each
original shaped run once, clipping a partial reveal to its selected advance boxes. Full runs bypass
clipping to preserve overhang and exact static pixels. This keeps Arabic joining and ligatures intact;
a partial selection of a shared ligature reveals the selected typographic region. These are derived
layout results with no persisted setting or editor command. macOS tests cover Latin, Persian/Arabic,
CJK, combining marks, emoji ZWJ and skin-tone modifiers, transparent raster parity, RTL order, repeated
words, wrapping, blank lines and letter spacing. Linux and Windows tests are compiled conditionally
against their real raster backends and require their CI hosts; they were not executed locally.

Text-unit advances include letter spacing, including trailing spacing. Justified separator spaces
have grapheme boxes spanning the expanded word gap. Empty native text-unit queries return no units
without recording a frame error. Pango queries the full grapheme's UTF-8 range, rather than unioning
individual scalar caret rectangles. Windows helper tests cover zero-count and malformed inputs;
those tests still require a Windows host.
Audio: **Stereo room** (`reverb-v2`, #208) is available from the audio FX add menu,
with room size, damping, stereo width, pre-delay, low cut, wet and dry controls.
The original Room effect and presets retain the legacy reverb sound. The v2
convolver and regression tests are implemented; Swift test execution and the
release benchmark target remain unverified in the contribution environment.
### Vector shape layers

Element clips can store an optional `shape` record (`v: 1`) for rectangles with corner radius,
ellipses, triangles, diamonds, regular polygons, stars, lines and arrows. Fill and stroke use CSS hex;
stroke widths, radii, arrow head lengths and dash lengths use canvas pixels. Line endpoints use
normalized box coordinates. Preview and export use the same vector path painter, including scaled
dashes and arrow heads aligned to the line's end tangent. `TimelineEditor.setClipShape` validates the
whole edit, records one undo step, and persists it through the normal project save path. Unknown
shape versions and kinds are kept unchanged, skipped in preview/export, and included in the existing
single unsupported-element notice. Schema version stays 1; projects without shapes gain no field. A line, arrow or closed shape can draw itself on (#325): the Draw kind of an In move trims the stroke to the first part of its arc length (`NativeShapeDrawOn`), arrow heads last, and a filled closed shape fades its fill in with it; a dashed stroke keeps its dashes in their finished positions while it draws on, because the dash pattern starts at the path's start. There is no control for it yet (#274).
single unsupported-element notice. Schema version stays 1; projects without shapes gain no field.

Shape tool (#324): Shift+S on the stage, then 1 to 4 (or the chips) for rectangle, ellipse, line or arrow, and a drag or
click. Shift keeps a rectangle square, an ellipse round and a line on a 45° step; Option draws from the centre; a click
makes a 200×120 shape centred on it. The layer is 5 seconds long at the playhead and the tool turns off after it. The Shape
group in Design edits the kind and its values (corner radius, sides, inner radius, head length), stroke width, dash and colours.
- Design inspector legibility (#173): labels, hints, state tags and summaries use AA secondary ink in both appearances; text/values are at least 11 px, section headings 11.5 px below 12 px group titles, and essential slider/field edges reach 3:1.
Clip source navigation (#446): the clip menu offers Reveal in media bin (Cmd/Ctrl+Alt+F) and Show in file manager (Cmd/Ctrl+Alt+Shift+F). Reveal reopens Media, clears filters and scrolls to the selected source. File navigation uses Finder, Files or Explorer through the existing shell hook; missing files report `SourceMissingError` with restore/relink guidance. Navigation changes no document or undo state. Regression coverage: `RevealClipSourceTests`, `TimelineSourceNavigationTests`, `MediaSourceRevealTests`.
Background generator clips (#452): the Media panel menu adds Solid colour, Linear gradient or Radial gradient at the playhead (keyboard: Tab to the menu, Enter, arrows, Enter). Design > Background edits alpha-capable colours, linear angle in degrees, and radial centre coordinates from 0 to 1. Every insertion/edit is one undo step. The generator is saved on its element clip in `project.json`, validates and round-trips, and preview/export/scopes share the procedural painter. Transform, crop, masks and opacity use the ordinary clip path; unrelated element layers stay undrawn.
### Hand-placed beat marks (#289)

Select an audio clip and press B or Add beat to store a mark at the audio clock time. Marks stay on their source frames when clips move or trim, support one-step undo, snap clip edges, and persist in project.json. Drag a mark to move it, Option-click to delete, or Option-comma / Option-period to jump. Unknown beat versions remain in the project with an open notice.

### Design wording (#186)

**done — panels / panels-visual.** Design controls and section headings use sentence case. Align, case, style and
crop reset use vector icons with word tooltips and native accessible names. Summaries use the 11 px label font
and human names; Primary and secondary correction say Temperature. Rotation appears once in Transform; the
3D transform disclosure retains tilt, depth and perspective. Document keys and editing commands are unchanged.
Evidence: `DesignWordingTests`, the Design wording scanner and its three regressions. Native offscreen panel
captures cover dark/light at 1440×900 and 1280×800; full application screenshot verification remains manual.

## 13. Recently landed

| Ability | Swift status | Visual |
| --- | --- | --- |
| Caption lane (#91) | done: the caption track shows as a band under the last track, only while the project has a caption track, with one block per cue and its text. Drag a block to move it, or drag an end to trim it; both clamp against the neighbouring cues and a one-frame minimum. Double-click a cue, or press Enter or F2 on the selected cue, to open a text field: Enter saves, Shift+Enter adds a line, Escape cancels. The + in the lane label adds a 2 s cue at the playhead, or up to the next cue. Every edit is one undo step and persists in the edit history (`Tests/MpvfxTimelineTests/CaptionEditPlanTests.swift`, `Tests/MpvfxTimelineTests/CaptionEditorTests.swift`, `Tests/MpvfxTimelineTests/CaptionLaneTests.swift`) | n/a |
| Caption look (#285) | done: `sequence.captions.look` (`"v": 1`) gives every cue one look: font, size (a fraction of the short edge), weight, colour, up to two outlines, a shadow, a plate, position (bottom, top or custom) and a safe-area margin; a cue may override its position. Lines wrap at 80% of the frame width, a cue over two lines gets a warning badge on the lane and is still shown whole, and the text stays inside the safe area at any composition size. The preview draws it over the picture (`Tests/MpvfxSharedTests/Project/NativeCaptionLookTests.swift`, `Tests/MpvfxSharedTests/Project/NativeCaptionLayoutTests.swift`, `Tests/MpvfxPlayerTests/PreviewCaptionTests.swift`, `Tests/MpvfxTimelineTests/CaptionLookTests.swift`) | n/a |
| Caption list (#287) | done: the Captions panel (Window menu, docked) lists every cue with its in and out time and text. ↑/↓ move between cues and put the playhead on the cue; Enter edits the text in place; ⌥[ and ⌥] nudge the in or out point one frame (add ⇧ for the other way); ⌘Enter splits at the caret and the playhead, keeping the two cues contiguous; ⌘J joins with the next cue; ⌘F and ⌥⌘F find and replace across every cue with a case-sensitive option, Replace all one undo step. A row read faster than the reading-rate limit (Settings, default 17 characters per second) shows a badge (`Tests/MpvfxTimelineTests/CaptionListEditTests.swift`, `Tests/MpvfxPanelsTests/CaptionsPanelTests.swift`) | n/a |
| Background generator clips (#452) | done: the Media panel menu adds Solid colour, Linear gradient or Radial gradient at the playhead (keyboard: Tab to the menu, Enter, arrows, Enter). Design > Background edits alpha-capable colours, linear angle in degrees, and radial centre coordinates from 0 to 1. Every insertion/edit is one undo step. The generator is saved on its element clip in `project.json`, validates and round-trips, and preview/export/scopes share the procedural painter. Transform, crop, masks and opacity use the ordinary clip path; unrelated element layers stay undrawn | n/a |
| Cut transitions (dissolve, dip, wipe, push) | done: select either clip at a touching cut and open Design > Transition. Add/remove a transition, choose Dissolve, Dip, Wipe or Push, and edit duration in frames. Wipe and Push have Left/Right/Up/Down directions; Wipe has edge softness; Dip offers black or white. Tab reaches every control; Space selects an option and Enter commits duration. Each edit is one undo step. Wipe and Push need source handles on both sides, with shared picture/audio timing. Preview and export use the same canvas-space painter. The Window menu's Transitions panel (`transitions`) lists every kind with search and stars (favourites first, saved in the preferences), plays each tile on the clips around the selected cut, and applies on Return, double click or a drop on a cut, one undo step each. Still missing: timeline handles to add, resize or remove a transition | close |
| Sequence markers (#409) | done: M in the focused timeline adds a named marker at the playhead. The Window menu opens the dockable Markers panel (`markers`), initially closed. Click/Enter jumps; double-click/F2 edits the name, Tab chooses time in seconds, #RRGGBB color and note, Enter saves, Escape cancels, Delete removes. Add/edit/delete each undo in one step. Optional `sequence.markers` preserves older projects and unknown marker fields (`Tests/MpvfxPanelsTests/MarkersPanelTests.swift`) | n/a |
| Dockable Mixer (#408) | done: Window / Panels opens the Mixer (`mixer`); each audio track has gain −60…+12 dB, pan −1…+1, mute, solo and live peak/RMS meters. Gain/pan persist on the track and share the playback/export graph (`MixerPanelTests`, `MixerGraphTests`) | n/a |
| Voice recording (#317) and punch-in (#318) | done: transport Record button and ⌥Space with 0–5 s count-in and microphone selection in Settings, live meter with clip latch, Space keeps the WAV as an ordinary audio clip on the Voice track and Esc discards it; overlapping takes are muted and retained, one undo step per kept take; sub-frame silence aligns the first sample with input latency. Punch-in: with I and O both set and O after I, Record voice plays from I minus a pre-roll (Settings > Voice pre-roll, 0–5 s, default 2 s; heard, not recorded, shortened when I is near the start), records exactly I to O (rounded to sequence frames), stops at O and lands as one clip covering I to O; measured input latency pads the start inside the range. Space during the pre-roll cancels without a file. With only one point set, Record voice works as before (`VoiceTransportTests`, `TimelineVoiceTests`, `VoicePreferencesTests`, `VoiceSettingsTests`) | n/a |
| Saved looks, auto balance, reference look matching | done: Design > Saved looks stores named grades durably (`looks.json`); Auto balance and Match look fit ordinary grade values from frame statistics in one undo step (`UserLookTests`, `AutoBalanceTests`, `LookMatchTests`) | close |
| Lookahead limiter (#205) | done: current-sound limiters hold a linked stereo sample-peak ceiling (−24 to 0 dBFS) with 0.5–5 ms lookahead (default 1.5 ms) and 10–1000 ms release; the v1 limiter and recorded fixtures keep their sound, dry mixing is delayed by run latency, tails include the lookahead; fully-wet ceiling only, no true-peak oversampling (`LimiterV2Tests`) | n/a |
| Free-form path masks (#460) | partial: A mask of kind `path` stores `path: {v:1, closed, fillRule?, points:[{x,y,inX?,inY?,outX?,outY?}]}` in layer-normalised coordinates (handles are offsets; any handle makes the segment a cubic Bezier). The shape-mask coverage renderer scanline-fills it at pixel centres with the nonzero rule (self-crossing outlines fill every wound region; `fillRule: evenodd` leaves doubly-wound regions empty), then applies the shared feather/opacity/invert/mode stage, so preview and export share one painter. Keyframes drive mode, feather, opacity and invert; x/y/width/height/angle/expansion are not applied to paths. Validation is typed (`invalid-mask-path`: fewer than three points, open, non-finite, zero area, bad fill rule); round-trips with defaults omitted. `NativeMaskPathEdit` provides pure add/move/nudge/drag-handle/delete/close steps. Not yet: stage click/drag UI, keyboard binding and undo wiring (no mask stage handles exist in the tree to build on) | n/a |
