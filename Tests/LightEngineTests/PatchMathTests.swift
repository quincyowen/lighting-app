import XCTest
@testable import LightEngine

final class PatchMathTests: XCTestCase {
    private let rig = [
        PatchSlot(id: "A", universe: 1, address: 1, channels: 10),
        PatchSlot(id: "B", universe: 1, address: 10, channels: 4),
        PatchSlot(id: "C", universe: 1, address: 14, channels: 2),
        PatchSlot(id: "D", universe: 2, address: 1, channels: 10),
    ]

    func testOverlaps() {
        XCTAssertEqual(PatchMath.overlaps(rig), [["A", "B"]])
        XCTAssertEqual(PatchMath.overlaps(rig + [PatchSlot(id: "E", universe: 1, address: 12, channels: 1)]), [["A", "B"], ["B", "E"]])
        XCTAssertEqual(PatchMath.overlaps([]), [])
    }

    func testNextFreeAddress() {
        let used = [PatchSlot(id: "A", universe: 1, address: 1, channels: 10), PatchSlot(id: "C", universe: 1, address: 14, channels: 2)]
        XCTAssertEqual(PatchMath.nextFreeAddress(universe: 1, channels: 3, occupied: used), 11)
        XCTAssertEqual(PatchMath.nextFreeAddress(universe: 1, channels: 4, occupied: used), 16)
        XCTAssertEqual(PatchMath.nextFreeAddress(universe: 2, channels: 4, occupied: used), 1)
        XCTAssertNil(PatchMath.nextFreeAddress(universe: 1, channels: 600, occupied: used))
        XCTAssertNil(PatchMath.nextFreeAddress(universe: 1, channels: 0, occupied: used))
        XCTAssertNil(PatchMath.nextFreeAddress(universe: 3, channels: 1, occupied: [PatchSlot(id: "F", universe: 3, address: 1, channels: 512)]))
        XCTAssertEqual(PatchMath.nextFreeAddress(universe: 3, channels: 2, occupied: [PatchSlot(id: "G", universe: 3, address: 1, channels: 510)]), 511)
    }

    func testDipSwitches() {
        XCTAssertEqual(PatchMath.dipSwitches(address: 1), [true, false, false, false, false, false, false, false, false])
        XCTAssertEqual(PatchMath.dipSwitches(address: 37), [true, false, true, false, false, true, false, false, false])
        XCTAssertEqual(PatchMath.dipSwitches(address: 256), [false, false, false, false, false, false, false, false, true])
        XCTAssertEqual(PatchMath.dipSwitches(address: 511), Array(repeating: true, count: 9))
    }
}