import XCTest
@testable import LightEngine

final class VirtualDimmerTests: XCTestCase {
    func testNeedsVirtual() {
        XCTAssertTrue(VirtualDimmer.needsVirtual(attributes: ["red", "green", "blue"]))
        XCTAssertFalse(VirtualDimmer.needsVirtual(attributes: ["dimmer", "red"]))
        XCTAssertFalse(VirtualDimmer.needsVirtual(attributes: ["pan"]))
    }

    func testRGB() {
        XCTAssertEqual(VirtualDimmer.rgb([1, 0.5, 0], dimmer: 0.5), [0.5, 0.25, 0])
        XCTAssertEqual(VirtualDimmer.rgb([1.5, -1, 1], dimmer: 1), [1, 0, 1])
        XCTAssertEqual(VirtualDimmer.rgb([1], dimmer: 2), [1])
    }

    func testMasterScale() {
        XCTAssertEqual(VirtualDimmer.masterScale(master: 0.4, ignoresMaster: false), 0.4)
        XCTAssertEqual(VirtualDimmer.masterScale(master: 0.4, ignoresMaster: true), 1)
        XCTAssertEqual(VirtualDimmer.masterScale(master: 1.3, ignoresMaster: false), 1)
    }
}
