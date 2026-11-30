import XCTest
@testable import LightEngine

final class ModeFootprintTests: XCTestCase {
    private let patch = [
        PatchedFixture(id: "wash1", universe: 1, address: 1, footprint: 8),
        PatchedFixture(id: "wash2", universe: 1, address: 9, footprint: 8),
        PatchedFixture(id: "spot1", universe: 1, address: 17, footprint: 16),
        PatchedFixture(id: "other", universe: 2, address: 9, footprint: 8),
        PatchedFixture(id: "edge", universe: 1, address: 500, footprint: 10),
    ]

    func testConflicts() {
        XCTAssertEqual(ModeFootprint.conflicts(patch, id: "wash1", newFootprint: 8), [])
        XCTAssertEqual(ModeFootprint.conflicts(patch, id: "wash1", newFootprint: 9), ["wash2"])
        XCTAssertEqual(ModeFootprint.conflicts(patch, id: "wash1", newFootprint: 20), ["wash2", "spot1"])
        XCTAssertEqual(ModeFootprint.conflicts(patch, id: "nope", newFootprint: 20), [])
    }

    func testFits() {
        XCTAssertTrue(ModeFootprint.fits(patch, id: "wash2", newFootprint: 8))
        XCTAssertFalse(ModeFootprint.fits(patch, id: "wash2", newFootprint: 9))
        XCTAssertTrue(ModeFootprint.fits(patch, id: "edge", newFootprint: 13))
        XCTAssertFalse(ModeFootprint.fits(patch, id: "edge", newFootprint: 14))
        XCTAssertFalse(ModeFootprint.fits(patch, id: "edge", newFootprint: 0))
    }
}
