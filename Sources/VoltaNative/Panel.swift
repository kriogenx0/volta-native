import SwiftUI

public extension View {
    /// A section panel: hairline border, faint fill, no shadow, 12pt padding. Not clickable, so it has no hover state.
    func voltaPanel() -> some View { modifier(PanelSurface()) }
}

private struct PanelSurface: ViewModifier {
    @Environment(\.voltaPalette) private var palette

    func body(content: Content) -> some View {
        content.padding(12)
            .background(palette.secondary.opacity(VoltaTokens.opacityPanelFill), in: RoundedRectangle(cornerRadius: VoltaDesign.cornerRadius))
            .overlay {
                RoundedRectangle(cornerRadius: VoltaDesign.cornerRadius)
                    .strokeBorder(palette.secondary.opacity(VoltaDesign.boundaryOpacity), lineWidth: 1)
                    .allowsHitTesting(false)
            }
    }
}

/// A section heading inside a panel: 11pt semibold, secondary, not selectable.
public struct VoltaSectionLabel: View {
    let title: String
    public init(_ title: String) { self.title = title }
    public var body: some View {
        Text(title)
            .font(.system(size: 11, weight: .semibold))
            .foregroundStyle(.secondary)
            .textSelection(.disabled)
            .accessibilityAddTraits(.isHeader)
    }
}

/// A section title row for a sidebar or list, with an optional icon button that appears while the pointer is over the row.
/// It is an ordinary row rather than a list section header, so the system adds no collapse arrow of its own.
public struct VoltaListHeader: View {
    let title: String
    let symbol: String
    let help: String
    let action: (() -> Void)?
    @Environment(\.voltaPalette) private var palette
    @State private var hovering = false

    public init(_ title: String, symbol: String = "plus", help: String = "", action: (() -> Void)? = nil) {
        self.title = title
        self.symbol = symbol
        self.help = help
        self.action = action
    }

    public var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(palette.secondary)
                .textSelection(.disabled)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            if let action {
                Button(action: action) {
                    Image(systemName: symbol).font(.system(size: 11)).foregroundStyle(palette.secondary).padding(4)
                }
                .buttonStyle(VoltaHoverButtonStyle())
                .help(help)
                .accessibilityLabel(help.isEmpty ? title : help)
                // Hidden until hover but still focusable, so keyboard and VoiceOver users can reach it.
                .opacity(hovering ? 1 : 0)
            }
        }
        .frame(minHeight: 22)
        .contentShape(Rectangle())
        .onHover { hovering = $0 }
        .animation(VoltaDesign.animation, value: hovering)
    }
}
