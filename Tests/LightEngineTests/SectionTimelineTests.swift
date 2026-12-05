import XCTest
@testable import LightEngine

final class SectionTimelineTests: XCTestCase {
    func testIndex() {
        let starts = [0.0, 30, 75]
        XCTAssertEqual(SectionTimeline.index(at: 31, starts: starts), 1)
        XCTAssertEqual(SectionTimeline.index(at: 30, starts: starts), 1)
        XCTAssertEqual(SectionTimeline.index(at: 100, starts: starts), 2)
        XCTAssertNil(SectionTimeline.index(at: -1, starts: starts))
        XCTAssertNil(SectionTimeline.index(at: 5, starts: []))
    }

    func testProgress() throws {
        let starts = [0.0, 30, 75]
        XCTAssertEqual(try XCTUnwrap(SectionTimeline.progress(at: 45, starts: starts, end: 100)), 1.0 / 3, accuracy: 1e-9)
        XCTAssertEqual(try XCTUnwrap(SectionTimeline.progress(at: 87.5, starts: starts, end: 100)), 0.5, accuracy: 1e-9)
        XCTAssertEqual(SectionTimeline.progress(at: 200, starts: starts, end: 100), 1)
        XCTAssertNil(SectionTimeline.progress(at: 10, starts: [20, 40], end: 60))
        XCTAssertEqual(SectionTimeline.progress(at: 50, starts: [50], end: 50), 1)
    }
}
