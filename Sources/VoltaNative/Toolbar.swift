import SwiftUI

/// A borderless toolbar icon. The whole square responds, it dims when disabled, and `help` names it for
/// the tooltip and VoiceOver. While `isBusy`, a spinner takes the icon's place, so the toolbar doesn't shift.
public struct VoltaIconButton: View {
    let symbol: String
    let help: String
    let isBusy: Bool
    let action: () -> Void

    public init(_ symbol: String, help: String, isBusy: Bool = false, action: @escaping () -> Void) {
        self.symbol = symbol
        self.help = help
        self.isBusy = isBusy
        self.action = action
    }

    public var body: some View {
        Button(action: action) { Icon(symbol: symbol).opacity(isBusy ? 0 : 1) }
            .buttonStyle(.voltaHover)
            .disabled(isBusy)
            .overlay {
                if isBusy { VoltaSpinner(size: 16).allowsHitTesting(false) }
            }
            .help(help)
            .accessibilityLabel(help)
    }

    private struct Icon: View {
        let symbol: String
        @Environment(\.isEnabled) private var isEnabled
        @Environment(\.voltaPalette) private var palette

        var body: some View {
            Image(systemName: symbol)
                .font(.system(size: 14))
                .foregroundStyle(palette.text)
                .frame(width: VoltaTokens.sizeIconButton, height: VoltaTokens.sizeIconButton)
                .opacity(isEnabled ? 1 : VoltaDesign.disabledOpacity)
        }
    }
}

/// A short vertical divider between groups of toolbar buttons.
public struct VoltaToolbarDivider: View {
    @Environment(\.voltaPalette) private var palette
    public init() {}
    public var body: some View {
        Rectangle()
            .fill(palette.secondary.opacity(VoltaDesign.dividerOpacity))
            .frame(width: 1, height: 18)
            .accessibilityHidden(true)
    }
}

public extension View {
    /// Fills the width it's given and says whether that's at least `width`, to switch between a wide and a
    /// compact layout. `ViewThatFits` measures every layout at every size, several times over inside
    /// stacks, which makes resizing a window choppy.
    func voltaSwitchesLayout(_ isWide: Binding<Bool>, atWidth width: CGFloat) -> some View {
        frame(minWidth: 0, maxWidth: .infinity, alignment: .leading)
            .onGeometryChange(for: Bool.self) { $0.size.width >= width } action: { isWide.wrappedValue = $0 }
    }

    /// Shows labels inside, including a segmented control's, as icons only while `isCompact`.
    func voltaCompactLabels(_ isCompact: Bool) -> some View { labelStyle(CompactLabelStyle(isCompact: isCompact)) }
}

private struct CompactLabelStyle: LabelStyle {
    let isCompact: Bool

    @ViewBuilder
    func makeBody(configuration: Configuration) -> some View {
        if isCompact {
            Label(configuration).labelStyle(.iconOnly)
        } else {
            Label(configuration).labelStyle(.titleAndIcon)
        }
    }
}
