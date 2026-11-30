import XCTest
@testable import LightEngine

final class PatchShiftTests: XCTestCase {
    typealias S = PatchShift.Slot
    let block = [S(id: "Spot 1", address: 101, footprint: 16), S(id: "Spot 2", address: 121, footprint: 16), S(id: "Wash 1", address: 141, footprint: 8)]

    func testShifted() {
        XCTAssertEqual(PatchShift.shifted(block, newStart: 1), [S(id: "Spot 1", address: 1, footprint: 16), S(id: "Spot 2", address: 21, footprint: 16), S(id: "Wash 1", address: 41, footprint: 8)])
        XCTAssertEqual(PatchShift.shifted(block, newStart: 465)?.last, S(id: "Wash 1", address: 505, footprint: 8))
        XCTAssertNil(PatchShift.shifted(block, newStart: 466))
        XCTAssertNil(PatchShift.shifted(block, newStart: 0))
        XCTAssertEqual(PatchShift.shifted([], newStart: 5), [])
    }

    func testPacked() {
        XCTAssertEqual(PatchShift.packed(block, start: 1)?.map { $0.address }, [1, 17, 33])
        XCTAssertEqual(PatchShift.packed(block, start: 1, gap: 4)?.map { $0.address }, [1, 21, 41])
        XCTAssertNil(PatchShift.packed(block, start: 480))
        XCTAssertNil(PatchShift.packed(block, start: 0))
    }
}
