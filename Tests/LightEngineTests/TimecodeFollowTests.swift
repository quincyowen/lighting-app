import XCTest
@testable import LightEngine

final class TimecodeFollowTests: XCTestCase {
    func testFreewheel() {
        var f = TimecodeFollow(freewheel: 2)
        XCTAssertNil(f.position(at: 0))
        XCTAssertFalse(f.isRunning(at: 0))
        f.receive(timecode: 3600, at: 100)
        XCTAssertEqual(f.position(at: 101.5)!, 3601.5, accuracy: 1e-9)
        XCTAssertEqual(f.position(at: 102)!, 3602, accuracy: 1e-9)
        XCTAssertNil(f.position(at: 102.1))
        XCTAssertEqual(f.position(at: 99), 3600)
    }

    func testNewTimecodeReplacesOld() {
        var f = TimecodeFollow(freewheel: -1)
        f.receive(timecode: 10, at: 5)
        f.receive(timecode: 4, at: 6)
        XCTAssertEqual(f.position(at: 6), 4)
        XCTAssertNil(f.position(at: 6.01))
        XCTAssertTrue(f.isRunning(at: 6))
    }
}
