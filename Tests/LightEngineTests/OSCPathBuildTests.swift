import XCTest
@testable import LightEngine

final class OSCPathBuildTests: XCTestCase {
func testJoin() {
        XCTAssertEqual(OSCPathBuild.join(["lighting", "Group 1", "/dimmer/"]), "/lighting/Group_1/dimmer")
        XCTAssertEqual(OSCPathBuild.join([]), "/")
        XCTAssertEqual(OSCPathBuild.join(["", " ", "/"]), "/")
        XCTAssertEqual(OSCPathBuild.join(["a#b", "c{d}", "e?"]), "/a_b/c_d_/e_")
    }

    func testSegments() {
        XCTAssertEqual(OSCPathBuild.segments("/lighting/Group_1//dimmer"), ["lighting", "Group_1", "dimmer"])
        XCTAssertEqual(OSCPathBuild.segments("/"), [])
        XCTAssertEqual(OSCPathBuild.segments(OSCPathBuild.join(["x", "y z"])), ["x", "y_z"])
    }
}
