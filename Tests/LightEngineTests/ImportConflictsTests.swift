import XCTest
@testable import LightEngine

final class ImportConflictsTests: XCTestCase {
    private let existing = ["Blue Wash", "Intro", "Intro (2)"]

    func testPolicies() {
        let incoming = ["blue wash", "Verse", "Intro", "Verse"]
        XCTAssertEqual(ImportConflicts.resolve(incoming: incoming, existing: existing, policy: "skip"), ["", "Verse", "", ""])
        XCTAssertEqual(ImportConflicts.resolve(incoming: incoming, existing: existing, policy: "replace"), ["blue wash", "Verse", "Intro", "Verse"])
        XCTAssertEqual(ImportConflicts.resolve(incoming: incoming, existing: existing, policy: "rename"), ["blue wash (2)", "Verse", "Intro (3)", "Verse (2)"])
    }

    func testUnknownPolicyRenames() {
        XCTAssertEqual(ImportConflicts.resolve(incoming: ["Intro"], existing: existing, policy: "???"), ["Intro (3)"])
        XCTAssertEqual(ImportConflicts.resolve(incoming: [], existing: existing, policy: "skip"), [])
    }
}
