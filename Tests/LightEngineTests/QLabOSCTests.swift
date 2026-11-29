import XCTest
@testable import LightEngine

final class QLabOSCTests: XCTestCase {
    func testAddresses() {
        XCTAssertEqual(QLabOSC.port, 53000)
        XCTAssertEqual(QLabOSC.address(.go), "/go")
        XCTAssertEqual(QLabOSC.address(.panic), "/panic")
        XCTAssertEqual(QLabOSC.address(.start(cue: "12.5")), "/cue/12.5/start")
        XCTAssertEqual(QLabOSC.address(.stopCue(cue: "A1")), "/cue/A1/stop")
        XCTAssertEqual(QLabOSC.address(.select(cue: "3")), "/select/3")
        XCTAssertEqual(QLabOSC.address(.resume, workspace: "E2F1-77"), "/workspace/E2F1-77/resume")
        XCTAssertEqual(QLabOSC.address(.pause, workspace: ""), "/pause")
    }

    func testRejects() {
        XCTAssertNil(QLabOSC.address(.start(cue: "walk in")))
        XCTAssertNil(QLabOSC.address(.start(cue: "")))
        XCTAssertNil(QLabOSC.address(.select(cue: "1/2")))
        XCTAssertNil(QLabOSC.address(.go, workspace: "a*b"))
        XCTAssertFalse(QLabOSC.isUsableCueNumber("x{1}"))
        XCTAssertTrue(QLabOSC.isUsableCueNumber("Intro-2"))
    }
}
