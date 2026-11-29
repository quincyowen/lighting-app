import XCTest
@testable import LightEngine

final class ProfileValidateTests: XCTestCase {
    func testClean() {
        XCTAssertEqual(ProfileValidate.problems([
            .init(name: "Pan", offset: 1, fineOffset: 2), .init(name: "Tilt", offset: 3, fineOffset: 4), .init(name: "Dimmer", offset: 5),
        ], footprint: 5), [])
        XCTAssertEqual(ProfileValidate.problems([], footprint: 4), ["no channels"])
    }

    func testProblems() {
        XCTAssertEqual(ProfileValidate.problems([
            .init(name: "Dimmer", offset: 1, fineOffset: 1),
            .init(name: "Red", offset: 2),
            .init(name: "Green", offset: 9),
            .init(name: "Blue", offset: 3, fineOffset: 2),
            .init(name: "Strobe", offset: 0, fineOffset: 7),
        ], footprint: 6), [
            "Dimmer: fine offset equals coarse",
            "Green: offset 9 outside 1...6",
            "Strobe: offset 0 outside 1...6",
            "Strobe: fine offset 7 outside 1...6",
            "offset 2 used by Red, Blue",
            "unused offsets: 4, 5, 6",
        ])
    }
}
