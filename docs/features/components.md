# Components

Every component Volta-Native offers, with its Swift entry point, its C entry point (when C apps can use it), where the gallery shows it, and what to know before using it. All Swift components are `public` in `Sources/VoltaNative/`. The Swift gallery (`make gallery`) shows each one in light and dark mode; the C gallery (`make c-gallery`, `Examples/CGallery/main.c`) shows the C API.

Every component reads the accent from `\.voltaAccent` and its other colours from `\.voltaPalette` (see [Theme](theme.md)), animates in 150 ms, keeps its click area fixed on hover, and doesn't make its label selectable (see [design principles](../rules/design-principles.md)).

## Icons

Icons are SF Symbols, named the way `Image(systemName:)` takes them (`xmark`, `chevron.right`, `tray`). They are drawn by macOS, so they need no font file and follow the text colour. Components that take an icon (`VoltaChip`, `VoltaEmptyState`, `VoltaOption`) take an SF Symbols name as a `String`; from C, `volta_chip_create` takes it as `sf_symbol_or_null`.

The web library ([kriogenx0/volta](https://github.com/kriogenx0/volta)) accepts the same SF Symbols names in its `Icon` component, but there they only draw where the SF Pro font is installed. Its other icon set (the "Volta Icons" font, glyphs that came from Apple's `@marcom/ac-sasskit`) and its inline SVG icons don't exist here.

## Foundations

| What | Swift | C | Gallery | Notes |
| --- | --- | --- | --- | --- |
| Design tokens: accent, radius, sizes, opacities, motion | `VoltaTokens` (generated), `VoltaDesign` | `volta_tokens.h` (generated) | Tokens | Edit `tokens/tokens.json`, then `make tokens`. A test fails if the generated files are stale. |
| Accent | `.voltaAccent(_:)`, `Color.voltaAccent`, `\.voltaAccent` | `volta_set_accent(r, g, b)` (controls created afterwards) | Tokens | |
| Theme and palette | `VoltaTheme`, `VoltaPalette`, `VoltaRGB`, `.voltaTheme(_:)`, `VoltaCanvas` | | Theme | See [Theme](theme.md). |
| Theme picker | `VoltaThemePicker(theme:)` | | Theme | Appearance, colour wells and Reset. |
| Apply Volta looks to a view tree | `.voltaControls()` | automatic | | Sets the Volta button and checkbox styles. Don't wrap the window toolbar, so system controls keep their look. |
| Hover outline for borderless clickable things | `.voltaInteractiveHover()` | | Buttons | |
| Window behaviour fixes | `WindowChrome()` | built into `volta_window_create` | | |
| App, window and stack (C only) | | `volta_app_init`, `volta_app_run`, `volta_window_*`, `volta_stack_create`, `volta_stack_add`, `volta_view_set_enabled`, `volta_view_release` | | Call on the main thread. Window content is inset 20 pt. |
| Text label (C only) | SwiftUI `Text` | `volta_label_create(text, style)`: body, title, heading, secondary | | |

## Actions

| What | Swift | C | Gallery | Notes |
| --- | --- | --- | --- | --- |
| Button | `.buttonStyle(.volta)` | `volta_button_create(..., VOLTA_BUTTON_STANDARD, ...)` | Buttons | |
| Prominent (primary) button | `.buttonStyle(.voltaProminent)` | `VOLTA_BUTTON_PROMINENT` | Buttons | One per view: the main action. |
| Link button | `.buttonStyle(.voltaLink)` | `VOLTA_BUTTON_LINK` | Buttons | |
| Destructive button | `.buttonStyle(.volta)` with `role: .destructive` | `VOLTA_BUTTON_DESTRUCTIVE` | Buttons | |
| Icon button | `.buttonStyle(.voltaHover)` | | Buttons | An outline appears on hover. Give it an accessibility label. |

## Fields

| What | Swift | C | Gallery | Notes |
| --- | --- | --- | --- | --- |
| Text field | `VoltaTextField(_:text:prompt:)`, or `.voltaField()` on any `TextField`/`SecureField` | `volta_text_field_create` | Fields | Border is the click mask; accent border on focus. |
| Text area | `VoltaTextArea(_:text:prompt:minHeight:)` | `volta_text_area_create` | Fields | |
| Search field | `VoltaSearchField(_:text:)` | `volta_search_field_create` | Fields | |
| Field chrome for custom controls | `.voltaFieldSurface(focused:)` | | | |
| Read or set field text (C) | | `volta_field_get_text`, `volta_field_set_text` | | Work on all three field kinds. |

## Choices

| What | Swift | C | Gallery | Notes |
| --- | --- | --- | --- | --- |
| Checkbox | `.toggleStyle(.voltaCheckbox)` | `volta_checkbox_create`, `volta_checkbox_is_on` | Checkboxes | |
| Switch | `.toggleStyle(.voltaSwitch)` | `volta_switch_create` | Switches and choices | `volta_checkbox_is_on` reads it too. |
| Option model | `VoltaOption(_:value:symbol:)` | titles array | | Shared by the three controls below. |
| Segmented control | `VoltaSegmentedControl(_:options:selection:)` | `volta_segmented_create` | Switches and choices | For two to five named options. |
| Radio group | `VoltaRadioGroup(_:options:selection:)` | `volta_radio_group_create` | Switches and choices | |
| Select (pop-up menu) | `VoltaSelect(_:options:selection:)` | `volta_select_create` | Switches and choices | For longer lists. |
| Read or set the choice (C) | | `volta_selection_get`, `volta_selection_set` | | `set` doesn't call `on_change`. |

## Status and feedback

| What | Swift | C | Gallery | Notes |
| --- | --- | --- | --- | --- |
| Tone | `VoltaTone`: neutral, info (accent), success, warning, danger | `volta_tone` | | Shared by the four below. |
| Badge | `VoltaBadge(_:tone:)` | `volta_badge_create` | Status and progress | |
| Status dot | `VoltaStatusDot(_:label:size:)` | `volta_status_dot_create` | Status and progress | |
| Inline message | `VoltaMessage(_:tone:)` | `volta_message_create` | Status and progress | |
| Progress bar | `VoltaProgressBar(value:)` (nil = indeterminate) | `volta_progress_create`, `volta_progress_set` | Status and progress | |
| Spinner | `VoltaSpinner(size:)` | `volta_spinner_create` | Status and progress | |
| Empty state | `VoltaEmptyState(icon:title:subtitle:)` | | Empty state | `icon` is an SF Symbols name. |

## Display and layout

| What | Swift | C | Gallery | Notes |
| --- | --- | --- | --- | --- |
| Avatar (initials) | `VoltaAvatar(name:size:)` | `volta_avatar_create` | Avatars and chips | Initials only; no photo. |
| Chip | `VoltaChip(_:symbol:color:isApplied:)` | `volta_chip_create` | Avatars and chips | |
| Tag (removable) | `VoltaTag(_:onRemove:)` | `volta_tag_create` | Avatars and chips | |
| Flow layout | `VoltaFlowLayout(spacing:alignment:)` | | Avatars and chips | Wraps chips and tags onto new lines. |
| Divider | `VoltaDivider()`, `.voltaDivider()` | `volta_divider_create` | | |
| Panel | `.voltaPanel()` | | Knobs and panels | Hairline border, faint fill, no shadow. |
| Section label | `VoltaSectionLabel(_:)` | | Knobs and panels | |

## Audio controls

| What | Swift | C | JUCE | Gallery | Notes |
| --- | --- | --- | --- | --- | --- |
| Knob | `VoltaKnob(_:spec:value:...)` with `KnobSpec` | | `volta::Knob` (`VoltaKnob.h`); rotary `Slider`s via the look and feel | Knobs and panels | Vertical drag, a modifier for fine steps, arrow keys, double-click reset, click the value to type one. Scroll is opt-in. Follows [audio-plugins.md](../rules/audio-plugins.md). |
| Knob parameter definition | `KnobSpec(range:defaultValue:step:...)` | | | | Range, default, step, units and formatting, defined once. |

## Rich text and HTML

| What | Swift | C | Gallery | Notes |
| --- | --- | --- | --- | --- |
| Rich text editor | `RichTextEditor(controller:initial:...)`, `RichTextController` | | Rich text | Notes-style paragraph styles, lists, quotes, links; `RichText.html(from:)` exports HTML. Attributes are namespaced `Volta.*`. |
| Formatting bar and menu commands | `FormattingBar(controller:)`, `FormatCommands()` | | Rich text | |
| Safe HTML viewer | `SafeHTMLView(html:query:allowRemoteImages:linkColor:)` | | Safe HTML | WebKit with JavaScript off and a strict CSP; highlights `query`. |

## JUCE

`juce/include/volta/` (CMake target `volta::juce`) is header-only:

- `VoltaLookAndFeel`: draws rotary sliders as knobs, linear sliders, `TextButton`s (with `makeProminent`), `ToggleButton`s as checkboxes, combo boxes, pop-up menus and text-editor outlines; `drawPanel` and `drawSectionLabel` for plugin sections. Hover changes are immediate because JUCE has no implicit animation.
- `volta::Knob` (`VoltaKnob.h`): a labelled knob with the full knob behaviour.
- `volta::ThemeEditor` (`VoltaThemeEditor.h`): appearance buttons, colour swatches and Reset. Needs `juce_gui_extra`.

## Tests

`Tests/VoltaNativeTests/`: `VoltaNativeTests.swift` (tokens in sync, every `@_cdecl` declared in the header, flow layout, progress sweep, spinner arms and other pure helpers), `KnobSpecTests.swift`, `RichTextTests.swift` and `ThemeTests.swift`. Views themselves aren't snapshot-tested; the galleries are the visual check.

## Known limits

- Not in the C API: icon button, empty state, flow layout, panel, section label, knob, theme, rich text and safe HTML.
- No photo avatars, no determinate spinner, no tooltips, toasts, sheets, popovers, menus, tabs, sliders (outside JUCE), steppers, date or colour pickers of Volta's own. Apps use SwiftUI's controls for these, which follow the accent but not the Volta palette. See the gap analysis linked from the project thread for which of these are worth adding.

## History

- 2026-12-10: Reference written from the code. Not verified by building: no Swift toolchain in the environment where it was written, so the entry points were read from source, not compiled.
