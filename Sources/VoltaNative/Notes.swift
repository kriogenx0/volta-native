import SwiftUI

/// Note names, and sets of the 12 notes as a mask (bit 0 = C, bit 11 = B).
public enum VoltaPitch {
    public static let names = ["C", "C♯", "D", "D♯", "E", "F", "F♯", "G", "G♯", "A", "A♯", "B"]
    public static let allNotes: UInt16 = 0x0FFF

    /// 0 for C to 11 for B.
    public static func pitchClass(_ midiNote: Int) -> Int { ((midiNote % 12) + 12) % 12 }

    /// The note with its octave, where MIDI note 60 is C4.
    public static func name(of midiNote: Int) -> String {
        "\(names[pitchClass(midiNote)])\((midiNote - pitchClass(midiNote)) / 12 - 1)"
    }

    public static func isBlackKey(_ midiNote: Int) -> Bool { [1, 3, 6, 8, 10].contains(pitchClass(midiNote)) }

    public static func contains(_ midiNote: Int, in mask: UInt16) -> Bool { mask & (1 << pitchClass(midiNote)) != 0 }
}

/// The 12 notes in a row, filled with the accent where a scale allows them.
public struct VoltaScaleNotes: View {
    let notes: UInt16
    let toggle: (Int) -> Void

    /// `notes` is a `VoltaPitch` mask; `toggle` gets the clicked note, 0 for C.
    public init(notes: UInt16, toggle: @escaping (Int) -> Void) {
        self.notes = notes
        self.toggle = toggle
    }

    public var body: some View {
        HStack(spacing: 2) {
            ForEach(0..<12, id: \.self) { note in
                NoteButton(title: VoltaPitch.names[note], isOn: VoltaPitch.contains(note, in: notes)) { toggle(note) }
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Scale notes")
    }

    private struct NoteButton: View {
        let title: String
        let isOn: Bool
        let action: () -> Void
        @Environment(\.isEnabled) private var isEnabled
        @Environment(\.voltaAccent) private var accent
        @Environment(\.voltaPalette) private var palette
        @State private var hovering = false

        var body: some View {
            let active = hovering && isEnabled
            let shape = RoundedRectangle(cornerRadius: VoltaTokens.radiusCheckbox)
            Button(action: action) {
                Text(title)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(isOn ? Color.white : (active ? palette.text : palette.secondary))
                    .frame(width: 24, height: 22)
                    .background(shape.fill(isOn ? accent.opacity(active ? 0.85 : 1)
                                                : palette.text.opacity(active ? VoltaDesign.hoverOpacity : 0.04)))
                    .contentShape(shape)
                    .textSelection(.disabled)
            }
            .buttonStyle(.plain)
            .opacity(isEnabled ? 1 : VoltaDesign.disabledOpacity)
            .onHover { hovering = $0 }
            .animation(VoltaDesign.animation, value: hovering)
            .accessibilityLabel(title)
            .accessibilityAddTraits(isOn ? .isSelected : [])
            .help(isOn ? "\(title) is in the scale" : "\(title) is left out")
        }
    }
}

/// A piano keyboard down the side of a note editor, highest note at the top. Each key fills one of the editor's
/// rows and is named. Highlighted keys are lit, and keys outside `allowed` are dimmed. It only draws; it isn't clickable.
///
/// It fills its height, so put it beside the scrolling editor and pass how far that has scrolled.
public struct VoltaKeyboard: View {
    let pitches: ClosedRange<Int>
    let rowHeight: CGFloat
    let topInset: CGFloat
    let scrollOffset: CGFloat
    let allowed: UInt16
    let highlighted: Set<Int>
    @Environment(\.voltaAccent) private var accent
    @Environment(\.voltaPalette) private var palette
    @Environment(\.colorScheme) private var colorScheme

    /// `topInset` leaves room beside a ruler at the top of the editor. `allowed` is a `VoltaPitch` mask.
    public init(pitches: ClosedRange<Int>, rowHeight: CGFloat = 14, topInset: CGFloat = 0, scrollOffset: CGFloat = 0,
                allowed: UInt16 = VoltaPitch.allNotes, highlighted: Set<Int> = []) {
        self.pitches = pitches
        self.rowHeight = rowHeight
        self.topInset = topInset
        self.scrollOffset = scrollOffset
        self.allowed = allowed
        self.highlighted = highlighted
    }

    /// Top of a key's row.
    static func y(of pitch: Int, highest: Int, rowHeight: CGFloat, topInset: CGFloat, scrollOffset: CGFloat) -> CGFloat {
        CGFloat(highest - pitch) * rowHeight + topInset - scrollOffset
    }

    public var body: some View {
        Canvas { context, size in
            // Piano colours in light and dark mode alike, so it reads as a keyboard.
            let isDark = colorScheme == .dark
            let white = Color(white: isDark ? 0.78 : 0.99)
            let dimmed = Color(white: isDark ? 0.52 : 0.82)
            let line = Color.black.opacity(0.25)
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(white))
            for pitch in pitches {
                let y = Self.y(of: pitch, highest: pitches.upperBound, rowHeight: rowHeight,
                               topInset: topInset, scrollOffset: scrollOffset)
                let row = CGRect(x: 0, y: y, width: size.width, height: rowHeight)
                guard row.maxY > topInset, row.minY < size.height else { continue }
                let isLit = highlighted.contains(pitch)
                let isDimmed = !isLit && !VoltaPitch.contains(pitch, in: allowed)
                if isLit {
                    context.fill(Path(row), with: .color(accent.opacity(0.45)))
                } else if isDimmed {
                    context.fill(Path(row), with: .color(dimmed))
                }
                let pitchClass = VoltaPitch.pitchClass(pitch)
                if VoltaPitch.isBlackKey(pitch) {
                    context.fill(Path(CGRect(x: 0, y: row.minY + 1, width: size.width * 0.5, height: row.height - 2)),
                                 with: .color(Color(white: 0.13).opacity(isDimmed ? 0.35 : 1)))
                } else if pitchClass == 0 || pitchClass == 5 {
                    // C and F have a white key right below them.
                    context.fill(Path(CGRect(x: 0, y: row.maxY - 0.5, width: size.width, height: 0.5)), with: .color(line))
                }
                context.draw(Text(VoltaPitch.name(of: pitch))
                                .font(.system(size: 9, weight: pitchClass == 0 || isLit ? .bold : .regular))
                                .foregroundStyle(Color.black.opacity(isDimmed ? 0.4 : 0.8)),
                             at: CGPoint(x: size.width - 4, y: row.midY), anchor: .trailing)
            }
            if topInset > 0 {
                // The corner beside the ruler.
                context.fill(Path(CGRect(x: 0, y: 0, width: size.width, height: topInset)), with: .color(palette.canvas))
                context.fill(Path(CGRect(x: 0, y: topInset - 0.5, width: size.width, height: 0.5)),
                             with: .color(palette.text.opacity(VoltaDesign.boundaryOpacity)))
            }
            context.fill(Path(CGRect(x: size.width - 0.5, y: topInset, width: 0.5, height: size.height)), with: .color(line))
        }
        .frame(width: VoltaTokens.sizeKeyboardWidth)
        .accessibilityHidden(true)
    }
}
