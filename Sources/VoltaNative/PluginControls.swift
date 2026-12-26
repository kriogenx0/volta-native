import SwiftUI

// MARK: Collapsible panel

/// A panel whose title opens and closes it. `accessory` sits beside the title and stays visible when closed,
/// such as a level meter.
public struct VoltaDisclosurePanel<Accessory: View, Content: View>: View {
    let title: String
    @Binding var isExpanded: Bool
    let accessory: Accessory
    let content: Content

    public init(_ title: String, isExpanded: Binding<Bool>, @ViewBuilder accessory: () -> Accessory,
                @ViewBuilder content: () -> Content) {
        self.title = title
        self._isExpanded = isExpanded
        self.accessory = accessory()
        self.content = content()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                Button {
                    withAnimation(VoltaDesign.animation) { isExpanded.toggle() }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.right")
                            .font(.system(size: 9, weight: .semibold))
                            .rotationEffect(.degrees(isExpanded ? 90 : 0))
                        Text(title)
                            .font(.system(size: 12, weight: .semibold))
                    }
                }
                .buttonStyle(.voltaHover)
                .accessibilityLabel(isExpanded ? "Hide \(title)" : "Show \(title)")
                accessory
            }
            if isExpanded { content }
        }
        .voltaPanel()
    }
}

public extension VoltaDisclosurePanel where Accessory == EmptyView {
    init(_ title: String, isExpanded: Binding<Bool>, @ViewBuilder content: () -> Content) {
        self.init(title, isExpanded: isExpanded, accessory: { EmptyView() }, content: content)
    }
}

// MARK: Preset menu

/// A labelled menu of presets that shows the one in use, or `customTitle` once the settings match none of them.
public struct VoltaPresetMenu<Value: Hashable>: View {
    let label: String
    let options: [VoltaOption<Value>]
    let current: Value?
    let customTitle: String
    let width: CGFloat
    let choose: (Value) -> Void
    @Environment(\.voltaPalette) private var palette

    /// `current` is nil when the settings aren't one of the presets.
    public init(_ label: String, options: [VoltaOption<Value>], current: Value?, customTitle: String = "Custom",
                width: CGFloat = 100, choose: @escaping (Value) -> Void) {
        self.label = label
        self.options = options
        self.current = current
        self.customTitle = customTitle
        self.width = width
        self.choose = choose
    }

    public var body: some View {
        HStack(spacing: 6) {
            Text(label)
                .font(.caption)
                .foregroundStyle(palette.secondary)
                .textSelection(.disabled)
            Menu(options.first { $0.value == current }?.title ?? customTitle) {
                ForEach(options) { option in
                    // A toggle in a menu gets a checkmark when it's on.
                    Toggle(option.title, isOn: Binding(get: { option.value == current }, set: { _ in choose(option.value) }))
                        .help(option.help ?? "")
                }
            }
            .frame(width: width)
        }
        .accessibilityElement(children: .combine)
    }
}

// MARK: Level meter

/// An audio level as a thin bar. The caller polls the level, about 20 times a second.
public struct VoltaLevelMeter: View {
    let decibels: Double
    let label: String
    let range: ClosedRange<Double>
    let width: CGFloat
    @Environment(\.voltaAccent) private var accent
    @Environment(\.voltaPalette) private var palette

    /// The bar is empty at the bottom of `range` and full at the top.
    public init(decibels: Double, label: String = "Input level", range: ClosedRange<Double> = -60...0, width: CGFloat = 80) {
        self.decibels = decibels
        self.label = label
        self.range = range
        self.width = width
    }

    /// How much of the bar is filled, 0...1.
    static func fraction(_ decibels: Double, in range: ClosedRange<Double>) -> Double {
        let length = range.upperBound - range.lowerBound
        guard length > 0, decibels > range.lowerBound else { return 0 }
        return min(1, (decibels - range.lowerBound) / length)
    }

    public var body: some View {
        let height = VoltaTokens.sizeLevelMeterHeight
        RoundedRectangle(cornerRadius: height / 2)
            .fill(palette.text.opacity(VoltaTokens.opacityControlFill))
            .frame(width: width, height: height)
            .overlay(alignment: .leading) {
                RoundedRectangle(cornerRadius: height / 2)
                    .fill(accent)
                    .frame(width: width * Self.fraction(decibels, in: range), height: height)
            }
            .accessibilityElement()
            .accessibilityLabel(label)
            .accessibilityValue(decibels > -119 ? String(format: "%.0f dB", decibels) : "Silent")
    }
}

// MARK: Readout

/// A live value in large type with a line under it, such as the note being sung and its frequency.
/// A nil value shows a dash.
public struct VoltaReadout: View {
    let value: String?
    let detail: String
    let valueSize: CGFloat
    let detailSize: CGFloat
    @Environment(\.voltaPalette) private var palette

    public init(_ value: String?, detail: String, valueSize: CGFloat = 28, detailSize: CGFloat = 11) {
        self.value = value
        self.detail = detail
        self.valueSize = valueSize
        self.detailSize = detailSize
    }

    public var body: some View {
        VStack(spacing: 8) {
            Text(value ?? "—")
                .font(.system(size: valueSize, weight: .medium))
                .foregroundStyle(palette.text)
                .contentTransition(.numericText())
            Text(detail)
                .font(.system(size: detailSize).monospacedDigit())
                .foregroundStyle(palette.secondary)
        }
        .lineLimit(1)
        .frame(maxWidth: .infinity)
        .padding(12)
        .textSelection(.disabled)
        .accessibilityElement(children: .combine)
    }
}
