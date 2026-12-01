import XCTest
@testable import LightEngine

final class TallyLightTests: XCTestCase {
    func testState() {
        XCTAssertEqual(TallyLight.state(isLive: true, isNext: true, blind: true), "blind")
        XCTAssertEqual(TallyLight.state(isLive: true, isNext: true, blind: false), "live")
        XCTAssertEqual(TallyLight.state(isLive: false, isNext: true, blind: false), "next")
        XCTAssertEqual(TallyLight.state(isLive: false, isNext: false, blind: false), "off")
    }

    func testTag() {
        XCTAssertEqual(TallyLight.tag("live"), "LIVE")
        XCTAssertEqual(TallyLight.tag("next"), "NEXT")
        XCTAssertEqual(TallyLight.tag("blind"), "BLIND")
        XCTAssertEqual(TallyLight.tag("off"), "")
        XCTAssertEqual(TallyLight.tag("LIVE"), "")
    }
}
