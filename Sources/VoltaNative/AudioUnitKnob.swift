import AudioToolbox

public extension KnobSpec {
    /// The step, units and scale that suit an Audio Unit parameter, so a plugin's knobs read them from the
    /// parameter instead of repeating them.
    init(range: ClosedRange<Double>, defaultValue: Double, unit: AudioUnitParameterUnit) {
        let hundredth = (range.upperBound - range.lowerBound) / 100
        switch unit {
        case .decibels:
            self.init(range: range, defaultValue: defaultValue, step: 1, unitSuffix: " dB")
        case .percent:
            self.init(range: range, defaultValue: defaultValue, step: 1, unitSuffix: "%")
        case .milliseconds:
            self.init(range: range, defaultValue: defaultValue, step: 1, unitSuffix: " ms")
        case .relativeSemiTones:
            self.init(range: range, defaultValue: defaultValue, step: 0.5, unitSuffix: " st", showsSign: true)
        case .hertz:
            self.init(range: range, defaultValue: defaultValue, step: hundredth, unitSuffix: " Hz",
                      isLogarithmic: range.lowerBound > 0)
        case .midiNoteNumber:
            self.init(range: range, defaultValue: defaultValue, step: 1)
        default:
            // Generic 0...1 values read best as a percentage.
            let isUnit = range == 0...1
            self.init(range: range, defaultValue: defaultValue, step: hundredth,
                      displayScale: isUnit ? 100 : 1, unitSuffix: isUnit ? "%" : "")
        }
    }
}
