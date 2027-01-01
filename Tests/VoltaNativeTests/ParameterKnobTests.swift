import XCTest
import AudioToolbox
import Combine
@testable import VoltaNative

@MainActor
final class ParameterKnobTests: XCTestCase {
    /// The tree is returned too, because it has to outlive the parameter's observers.
    private func makeParameter() -> (AUParameterTree, AUParameter) {
        let parameter = AUParameterTree.createParameter(
            withIdentifier: "shift", name: "Shift", address: 7, min: -12, max: 12, unit: .relativeSemiTones,
            unitName: nil, flags: [.flag_IsReadable, .flag_IsWritable], valueStrings: nil, dependentParameters: nil)
        return (AUParameterTree.createTree(withChildren: [parameter]), parameter)
    }

    func testReadsEverythingFromTheParameter() {
        let (tree, parameter) = makeParameter()
        parameter.value = 5
        let shift = VoltaParameter(parameter, defaultValue: 2)
        XCTAssertEqual(shift.name, "Shift")
        XCTAssertEqual(shift.value, 5)
        XCTAssertEqual(shift.spec, KnobSpec(range: -12...12, defaultValue: 2, unit: .relativeSemiTones))
        withExtendedLifetime(tree) {}
    }

    func testSettingTheValueTellsTheHost() {
        let (tree, parameter) = makeParameter()
        let shift = VoltaParameter(parameter, defaultValue: 0)
        let heard = expectation(description: "host hears the change")
        let host = parameter.token(byAddingParameterObserver: { @Sendable address, value in
            if address == 7, value == 3 { heard.fulfill() }
        })
        shift.value = 3
        XCTAssertEqual(shift.value, 3)
        XCTAssertEqual(parameter.value, 3)
        wait(for: [heard], timeout: 5)
        parameter.removeParameterObserver(host)
        withExtendedLifetime(tree) {}
    }

    func testFollowsTheHost() {
        let (tree, parameter) = makeParameter()
        let shift = VoltaParameter(parameter, defaultValue: 0)
        let changed = expectation(description: "view is told to redraw")
        changed.assertForOverFulfill = false
        let watcher = shift.objectWillChange.sink { changed.fulfill() }
        parameter.value = -4
        wait(for: [changed], timeout: 5)
        XCTAssertEqual(shift.value, -4)
        watcher.cancel()
        withExtendedLifetime(tree) {}
    }

    func testIsReleasedWithItsObserver() {
        let (tree, parameter) = makeParameter()
        weak var released: VoltaParameter?
        do {
            let shift = VoltaParameter(parameter, defaultValue: 0)
            released = shift
        }
        XCTAssertNil(released)
        parameter.value = 1
        withExtendedLifetime(tree) {}
    }
}
