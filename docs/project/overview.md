## Overview

Volta-Native is the shared native UI library for macOS apps written in Swift or C. It has no third-party dependencies.

### Commands

- `make` / `make gallery`: build and open the Swift component gallery.
- `make c-gallery`: build `libVoltaNativeC.dylib` and run the C gallery.
- `make test`: `swift test`.
- `make tokens`: regenerate `Sources/VoltaNative/Tokens.swift` and `include/volta_tokens.h` from `tokens/tokens.json`.

### Layout

- `tokens/tokens.json`: the single source of design values. Never edit the generated token files by hand.
- `Sources/VoltaNative/`: SwiftUI components. Everything an app uses is `public`.
- `Sources/VoltaNativeC/CAPI.swift` + `include/volta_native.h`: the C API. Every `@_cdecl` name must match a header declaration, and a test checks this.
- `Sources/VoltaGallery/` and `Examples/CGallery/`: apps that show every component.
- `juce/`: header-only JUCE `LookAndFeel` and `ThemeEditor` (`volta::juce` CMake target) using the same generated tokens.
- `Sources/VoltaNative/Theme.swift` and `juce/include/volta/VoltaLookAndFeel.h` (`volta::Theme`): the theme model on each side. They share one JSON format (`appearance`, `accent`, `canvas`, `surface`, `text`, each colour as `red`/`green`/`blue` 0–1); change both together. The light and dark palettes come from the `light*` and `dark*` colour tokens, which mirror AppKit's system colours.

### What belongs in Volta-Native

- **No application or business logic.** Volta-Native never holds an app's logic, data or domain: no business rules, workflows, app API calls, real records, or names and copy from one app. Galleries and tests use generic placeholder content.
- **Shared UI components are welcome.** Moving a reusable component here is encouraged, as long as it carries none of the above. Strip it first: data comes in through parameters and bindings, actions go out through closures or callbacks, and the business part stays in the app.
- **Ask Alex before adding one.** When a component looks reused, in several apps or several places in one, ask Alex whether to add it to Volta-Native. Don't move it unasked, and don't leave the duplicate unmentioned.

### Conventions

- Every new component gets a section in the Swift gallery. If C apps need it, add it to the C API and the C gallery too.
- Components read the accent from `@Environment(\.voltaAccent)` and other colours from `@Environment(\.voltaPalette)`, never `Color.primary`, `Color.secondary` or a hard-coded color, so themes apply.

### Spacing

Volta-Native uses the same six steps as Volta web, in points, plus two small ones for compact Mac controls.

| Size | Use it for |
| --- | --- |
| 2, 6 | Inside one compact control only: segments, toolbar buttons, badges, an indicator and its label |
| 4 | Parts of one thing: a label and its control, a control and its hint or error |
| 8 | Things used together: an icon and its text, buttons in a row |
| 12 | Padding in panels, and left and right padding in rows |
| 16 | Separate items: fields in a form, cards in a grid |
| 24 | Groups of items; padding in windows, sheets and empty states |
| 32 | Sections of a window |

- **Use the token when there is one.** Buttons and fields take their padding from `VoltaTokens.spacing*` (`VOLTA_SPACING_*` in C and JUCE). Those four values are set to fit the control heights, so they don't follow the steps. To change one, edit `tokens/tokens.json` and run `make tokens`.
- **Closer means related.** The space inside a group is always smaller than the space around it.
- **The parent owns the space between its children.** Set `spacing:` on the stack. A component has no padding outside its own edge; the app that places it decides the space around it.
- **Nothing between the steps.** No 5, 7, 9, 10 or 14, except a 1 pt nudge for optical alignment.
- **A state never changes spacing.** Hover, focus, selected and disabled keep the same padding, so nothing moves.

Some older components are still off the steps. Fix a component's spacing when you are already changing it, and check it in the gallery.

### After changing code

1. `make test`
2. `make gallery` (and `make c-gallery` if the C API changed)
3. Propose a short, one-line commit message for the user's approval before committing.
