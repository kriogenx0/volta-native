import XCTest
import AudioToolbox
@testable import VoltaNative

final class PitchTests: XCTestCase {
    func testNamesNotesWithOctaves() {
        XCTAssertEqual(VoltaPitch.name(of: 60), "C4")
        XCTAssertEqual(VoltaPitch.name(of: 69), "A4")
        XCTAssertEqual(VoltaPitch.name(of: 0), "C-1")
        XCTAssertEqual(VoltaPitch.name(of: -1), "B-2")
    }

    func testMaskCoversEveryOctave() {
        let cAndE: UInt16 = 0b1_0001
        XCTAssertTrue(VoltaPitch.contains(60, in: cAndE))
        XCTAssertTrue(VoltaPitch.contains(40, in: cAndE))
        XCTAssertFalse(VoltaPitch.contains(61, in: cAndE))
        XCTAssertTrue((0...127).allSatisfy { VoltaPitch.contains($0, in: VoltaPitch.allNotes) })
    }

    func testBlackKeys() {
        XCTAssertEqual((60..<72).filter(VoltaPitch.isBlackKey), [61, 63, 66, 68, 70])
    }

    func testKeyboardRowsFollowTheScroll() {
        XCTAssertEqual(VoltaKeyboard.y(of: 96, highest: 96, rowHeight: 14, topInset: 16, scrollOffset: 0), 16)
        XCTAssertEqual(VoltaKeyboard.y(of: 94, highest: 96, rowHeight: 14, topInset: 16, scrollOffset: 20), 24)
    }
}

final class LevelMeterTests: XCTestCase {
    func testFractionIsClampedToTheRange() {
        XCTAssertEqual(VoltaLevelMeter.fraction(-30, in: -60...0), 0.5)
        XCTAssertEqual(VoltaLevelMeter.fraction(-120, in: -60...0), 0)
        XCTAssertEqual(VoltaLevelMeter.fraction(6, in: -60...0), 1)
        XCTAssertEqual(VoltaLevelMeter.fraction(-.infinity, in: -60...0), 0)
    }
}

final class AudioUnitKnobTests: XCTestCase {
    func testUnitsComeFromTheParameter() {
        XCTAssertEqual(KnobSpec(range: -80...0, defaultValue: -40, unit: .decibels).format(-40), "-40 dB")
        XCTAssertEqual(KnobSpec(range: -12...12, defaultValue: 0, unit: .relativeSemiTones).format(3), "+3 st")
        XCTAssertEqual(KnobSpec(range: 0...1, defaultValue: 0, unit: .generic).format(0.5), "50%")
        XCTAssertEqual(KnobSpec(range: 0...8, defaultValue: 0, unit: .generic).format(4), "4")
    }

    func testFrequencyIsLogarithmicUnlessItReachesZero() {
        XCTAssertTrue(KnobSpec(range: 20...20_000, defaultValue: 80, unit: .hertz).isLogarithmic)
        XCTAssertFalse(KnobSpec(range: 0...1_000, defaultValue: 80, unit: .hertz).isLogarithmic)
    }
}

final class WindowSizerTests: XCTestCase {
    private let minimum = NSSize(width: 100, height: 80)
    private let standard = NSSize(width: 200, height: 160)

    func testFitsBetweenMinimumAndRoom() {
        let room = NSSize(width: 500, height: 400)
        XCTAssertEqual(VoltaWindowSizer.fitted(NSSize(width: 10, height: 900), minimum: minimum, room: room),
                       NSSize(width: 100, height: 400))
        XCTAssertEqual(VoltaWindowSizer.fitted(NSSize(width: 250.4, height: 200.6), minimum: minimum, room: room),
                       NSSize(width: 250, height: 201))
    }

    @MainActor
    func testRemembersTheSizeAndResets() throws {
        let name = "VoltaWindowSizerTests"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defaults.removePersistentDomain(forName: name)
        defer { defaults.removePersistentDomain(forName: name) }
        func sizer() -> VoltaWindowSizer {
            VoltaWindowSizer(controller: nil, minimum: minimum, standard: standard, defaults: defaults)
        }

        let first = sizer()
        XCTAssertEqual(first.size, standard)
        first.resize(to: NSSize(width: 240, height: 180))
        XCTAssertEqual(sizer().size, standard, "not kept until saved")
        first.save()
        XCTAssertEqual(sizer().size, NSSize(width: 240, height: 180))
        first.resetToStandard()
        XCTAssertEqual(sizer().size, standard)
    }

    @MainActor
    func testOpeningTheWindowIsNotTheHostResizing() throws {
        let name = "VoltaWindowSizerHostTests"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        let sizer = VoltaWindowSizer(controller: nil, minimum: minimum, standard: standard, defaults: defaults)
        sizer.windowWillOpen()
        sizer.windowChanged(to: standard)
        sizer.windowChanged(to: NSSize(width: 400, height: 300))
        XCTAssertFalse(sizer.hostResizes)
    }
}
