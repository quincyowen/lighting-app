import XCTest
@testable import LightEngine

final class ProfileChannelOpsTests: XCTestCase {
    private let ch = ["Dimmer", "Red", "Green", "Blue"]

    func testEdits() {
        XCTAssertEqual(ProfileChannelOps.inserting(ch, name: "Strobe", at: 1), ["Dimmer", "Strobe", "Red", "Green", "Blue"])
        XCTAssertEqual(ProfileChannelOps.inserting(ch, name: "W", at: 99), ["Dimmer", "Red", "Green", "Blue", "W"])
        XCTAssertEqual(ProfileChannelOps.inserting(ch, name: "X", at: -3), ["X", "Dimmer", "Red", "Green", "Blue"])
        XCTAssertEqual(ProfileChannelOps.removing(ch, at: 0), ["Red", "Green", "Blue"])
        XCTAssertEqual(ProfileChannelOps.removing(ch, at: 4), ch)
    }

    func testMove() {
        XCTAssertEqual(ProfileChannelOps.moving(ch, from: 0, to: 3), ["Red", "Green", "Blue", "Dimmer"])
        XCTAssertEqual(ProfileChannelOps.moving(ch, from: 3, to: 0), ["Blue", "Dimmer", "Red", "Green"])
        XCTAssertEqual(ProfileChannelOps.moving(ch, from: 1, to: 50), ["Dimmer", "Green", "Blue", "Red"])
        XCTAssertEqual(ProfileChannelOps.moving(ch, from: -1, to: 0), ch)
    }

    func testOffsetMap() {
        XCTAssertEqual(ProfileChannelOps.offsetMap(old: ch, new: ["Red", "Green", "Blue", "Dimmer"]), [0: 3, 1: 0, 2: 1, 3: 2])
        XCTAssertEqual(ProfileChannelOps.offsetMap(old: ["A", "B", "A"], new: ["A", "C"]), [0: 0])
        XCTAssertEqual(ProfileChannelOps.offsetMap(old: ["Gobo", "Gobo"], new: ["X", "Gobo", "Gobo"]), [0: 1, 1: 2])
    }
}
