import XCTest
@testable import LightEngine

final class ShowNameCheckTests: XCTestCase {
    func testProblem() {
        XCTAssertNil(ShowNameCheck.problem("Sunday AM", existing: []))
        XCTAssertEqual(ShowNameCheck.problem("  ", existing: []), "Name is empty")
        XCTAssertEqual(ShowNameCheck.problem("a/b", existing: []), "Name can't contain \"/\"")
        XCTAssertEqual(ShowNameCheck.problem(".hidden", existing: []), "Name can't start with a dot")
        XCTAssertEqual(ShowNameCheck.problem("Easter", existing: ["easter "]), "A show named Easter already exists")
        XCTAssertEqual(ShowNameCheck.problem("tab\there", existing: []), "Name can't contain control characters")
        XCTAssertEqual(ShowNameCheck.problem(String(repeating: "a", count: 65), existing: []), "Name is too long (max 64)")
    }

    func testCleaned() {
        XCTAssertEqual(ShowNameCheck.cleaned("Wed: Youth / Band"), "Wed- Youth - Band")
        XCTAssertEqual(ShowNameCheck.cleaned("..x   y"), "x y")
        XCTAssertEqual(ShowNameCheck.cleaned("???"), "---")
        XCTAssertEqual(ShowNameCheck.cleaned("  "), "Untitled Show")
        XCTAssertEqual(ShowNameCheck.cleaned(String(repeating: "b", count: 70)).count, 64)
    }
}
