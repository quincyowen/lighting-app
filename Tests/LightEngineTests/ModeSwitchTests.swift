import XCTest
@testable import LightEngine

final class ModeSwitchTests: XCTestCase {
    func testCarriesMatchingAttributes() {
        let r = ModeSwitch.remap(["dimmer": 0.8, "Pan": 0.5, "Gobo": 0.2], to: ["Dimmer", "Pan", "Tilt"])
        XCTAssertEqual(r, ModeSwitchResult(values: ["Dimmer": 0.8, "Pan": 0.5], dropped: ["Gobo"]))
    }

    func testVirtualDimmerFold() {
        let r = ModeSwitch.remap(["Dimmer": 0.5, "Red": 1, "Green": 0.5, "Strobe": 0], to: ["Red", "Green", "Blue"])
        XCTAssertEqual(r, ModeSwitchResult(values: ["Red": 0.5, "Green": 0.25], dropped: ["Strobe"]))
    }

    func testNoFoldWithoutRGB() {
        let r = ModeSwitch.remap(["Dimmer": 0.5, "Red": 1], to: ["Red", "White"])
        XCTAssertEqual(r, ModeSwitchResult(values: ["Red": 1], dropped: ["Dimmer"]))
        XCTAssertEqual(ModeSwitch.remap(["RED": 0.1, "red": 0.9], to: ["Red"]), ModeSwitchResult(values: ["Red": 0.1], dropped: ["red"]))
    }
}
