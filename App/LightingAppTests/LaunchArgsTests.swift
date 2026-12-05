import XCTest
@testable import Lighting

@MainActor
final class LaunchArgsTests: XCTestCase {
    func testFlagsAcceptBareAndEqualsForms() {
        XCTAssertTrue(LaunchArgs.has(["app", "-LightingStage"], "-LightingStage"))
        XCTAssertTrue(LaunchArgs.has(["app", "-LightingStage=1"], "-LightingStage"))
        XCTAssertTrue(LaunchArgs.has(["app", "-LightingStage=YES"], "-LightingStage"))
        XCTAssertFalse(LaunchArgs.has(["app", "-LightingStage=0"], "-LightingStage"))
        XCTAssertFalse(LaunchArgs.has(["app", "-LightingStage=no"], "-LightingStage"))
        XCTAssertFalse(LaunchArgs.has(["app", "-LightingLive"], "-LightingStage"))
        XCTAssertFalse(LaunchArgs.has(["app", "-LightingStageX"], "-LightingStage"))
    }

    func testValuesAcceptSpaceAndEqualsForms() {
        XCTAssertEqual(LaunchArgs.value(["app", "-LightingOpen", "/tmp/a b.json"], "-LightingOpen"), "/tmp/a b.json")
        XCTAssertEqual(LaunchArgs.value(["app", "-LightingOpen=/tmp/show.json"], "-LightingOpen"), "/tmp/show.json")
        XCTAssertEqual(LaunchArgs.value(["app", "-export-screenshots=/tmp/x=y"], "-export-screenshots"), "/tmp/x=y")
        XCTAssertNil(LaunchArgs.value(["app", "-LightingOpen"], "-LightingOpen"))
        XCTAssertNil(LaunchArgs.value(["app", "-LightingOpen="], "-LightingOpen"))
        XCTAssertNil(LaunchArgs.value(["app"], "-LightingOpen"))
    }
}
