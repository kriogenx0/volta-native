import AudioToolbox
import SwiftUI

/// An Audio Unit parameter that SwiftUI can watch. Setting `value` tells the host, and the host's own
/// changes (automation, presets) show up in `value`.
///
/// Create it once per parameter and keep it, for example in the view controller, rather than in a view's `body`.
@MainActor
public final class VoltaParameter: ObservableObject {
    /// The name shown above the knob.
    public let name: String
    /// Range, default, unit and step, all read from the parameter.
    public let spec: KnobSpec

    private let parameter: AUParameter
    private var observer: AUParameterObserverToken?
    @Published private var current: AUValue

    /// `defaultValue` is what a double-click resets to. Audio Units don't report a default, and the value
    /// right now may come from a saved project, so pass the one the plugin defines.
    public init(_ parameter: AUParameter, defaultValue: AUValue) {
        self.parameter = parameter
        name = parameter.displayName
        spec = KnobSpec(range: Double(parameter.minValue)...Double(parameter.maxValue),
                        defaultValue: Double(defaultValue), unit: parameter.unit)
        current = parameter.value
        // The host may call this on any thread.
        observer = parameter.token(byAddingParameterObserver: { @Sendable [weak self] _, value in
            DispatchQueue.main.async { [weak self] in self?.current = value }
        })
    }

    deinit {
        if let observer { parameter.removeParameterObserver(observer) }
    }

    public var value: AUValue {
        get { current }
        set {
            current = newValue
            // Naming our own observer as the source keeps the change from coming back to us.
            parameter.setValue(newValue, originator: observer)
        }
    }
}

/// A `VoltaKnob` for an Audio Unit parameter. Its name, range, unit and default come from the parameter.
public struct VoltaParameterKnob: View {
    @ObservedObject private var parameter: VoltaParameter
    private let onEdit: () -> Void

    /// `onEdit` runs when the person changes the value here, not when the host does.
    public init(_ parameter: VoltaParameter, onEdit: @escaping () -> Void = {}) {
        self.parameter = parameter
        self.onEdit = onEdit
    }

    public var body: some View {
        VoltaKnob(parameter.name, spec: parameter.spec, value: Binding(
            get: { Double(parameter.value) },
            set: {
                parameter.value = AUValue($0)
                onEdit()
            }
        ))
    }
}
