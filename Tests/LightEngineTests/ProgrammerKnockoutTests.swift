import XCTest
@testable import LightEngine

final class ProgrammerKnockoutTests: XCTestCase {
    private let values: [String: Double] = ["spot1.pan": 0.5, "spot1.tilt": 0.2, "wash2.dimmer": 1, "par3": 0.7, "wash2.zoom.fine": 0.1]

    func testFixture() {
        XCTAssertEqual(ProgrammerKnockout.fixture(of: "wash2.zoom.fine"), "wash2")
        XCTAssertEqual(ProgrammerKnockout.fixture(of: "par3"), "par3")
        XCTAssertEqual(ProgrammerKnockout.fixtures(in: values), ["par3", "spot1", "wash2"])
    }

    func testKnockoutAndKeep() {
        XCTAssertEqual(ProgrammerKnockout.knockout(values, fixtures: ["wash2", "par3"]), ["spot1.pan": 0.5, "spot1.tilt": 0.2])
        XCTAssertEqual(ProgrammerKnockout.keepOnly(values, fixtures: ["par3", "nope"]), ["par3": 0.7])
        XCTAssertEqual(ProgrammerKnockout.knockout(values, fixtures: []), values)
    }
}
