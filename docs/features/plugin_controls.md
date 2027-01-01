# Plugin controls

The reusable parts of Tracer's interface, for audio plugins and other apps with toolbars and live values. Swift only.

## What it does

- **Toolbar** (`Sources/VoltaNative/Toolbar.swift`)
  - `VoltaIconButton`: a 28pt borderless icon. `help` is its tooltip and VoiceOver name. `isBusy` disables it and shows a spinner in place of the icon, without changing its size.
  - `VoltaToolbarDivider`: separates groups of buttons.
  - `.voltaSwitchesLayout(_:atWidth:)`: sets a Boolean when the view is at least that wide. `.voltaCompactLabels(_:)` then shows labels, including a segmented control's, as icons only.
- **Panels and values** (`PluginControls.swift`)
  - `VoltaDisclosurePanel`: a panel whose title opens and closes it, with an optional accessory that stays visible when closed.
  - `VoltaPresetMenu`: shows the preset in use, or "Custom" when the settings match none. `VoltaOption.help` gives each preset a tooltip.
  - `VoltaLevelMeter`: a thin bar for a level in decibels, -60 to 0 by default. The caller polls the level.
  - `VoltaReadout`: a large value with a line under it, and a dash when there is no value.
- **Notes** (`Notes.swift`)
  - `VoltaPitch`: note names (MIDI 60 is C4), black keys, and sets of the 12 notes as a mask (bit 0 = C).
  - `VoltaScaleNotes`: the 12 notes as buttons, filled where the scale allows them.
  - `VoltaKeyboard`: a piano keyboard for the side of a note editor, with highlighted and dimmed keys. It only draws.
- **Knobs** (`AudioUnitKnob.swift`): `KnobSpec(range:defaultValue:unit:)` picks the step, unit and scale from an Audio Unit parameter's unit.
- **Parameter knobs** (`ParameterKnob.swift`)
  - `VoltaParameter`: an `AUParameter` SwiftUI can watch. Setting its value tells the host, and the host's changes update it. Pass the plugin's default value, because Audio Units don't report one.
  - `VoltaParameterKnob`: a `VoltaKnob` for a `VoltaParameter`. Its name, range and unit come from the parameter. `onEdit` runs when the person turns it, not when the host does.
- **Window size** (`WindowSizer.swift`): `VoltaWindowSizer` remembers a plugin window's size, asks the host to change it, and notices when the host resizes the window itself. `VoltaResizeCorner` is the corner people drag, or double-click to reset. The comment at the top of the file lists the view controller calls it needs.

The gallery's Plugin controls section shows all of them.

## Tests

`Tests/VoltaNativeTests/PluginControlTests.swift`: note names and masks, keyboard rows, meter range, knob units, and window size limits, saving and reset.

`Tests/VoltaNativeTests/ParameterKnobTests.swift`: reading the parameter's settings, telling the host, following the host, and letting go of the parameter.

## Known limits

- Tracer still uses its own copies of these. Its note editor, bar ruler, and key detection stay in Tracer because they depend on its notes and the host's playhead.
- `VoltaParameterKnob` doesn't tell the host when a drag starts and ends, so hosts that record automation by touch see only the values.
- There are no C or JUCE versions.

## History

- Implemented 2026-12-26, copied from Tracer. The keyboard's dimmed keys come from Tracer's unreleased `claude/project-thread-mlu78q` branch.
- Verified 2026-12-26 on macOS: every product builds, the tests pass, and the gallery section was drawn offscreen in light and dark mode. Not verified: clicking, dragging, hover, animations and VoiceOver, and the resize corner inside a plugin host.
- Added 2027-01-01: the parameter knob, from Tracer. Verified on macOS: the build and tests pass, and it draws the same as `VoltaKnob` in light and dark mode. Not verified: dragging, typing a value, and a real plugin host.
