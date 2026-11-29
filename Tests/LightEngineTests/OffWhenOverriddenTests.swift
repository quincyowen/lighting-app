import XCTest
@testable import LightEngine

final class OffWhenOverriddenTests: XCTestCase {
    func testRelease() {
        let owners = ["w1.dim": "c2", "w1.color": "c2", "w2.dim": "c1", "s1.pan": "c3"]
        let cues: [String: Set<String>] = [
            "c1": ["w1.dim", "w2.dim"],
            "c2": ["w1.dim", "w1.color"],
            "c4": ["w1.dim", "w1.color"],
            "c5": ["w1.dim", "spare"],
            "c6": [],
        ]
        XCTAssertEqual(OffWhenOverridden.toRelease(owners: owners, cueAttributes: cues), ["c4"])
        XCTAssertEqual(OffWhenOverridden.toRelease(owners: ["a": "x", "b": "y"], cueAttributes: ["p": ["a", "b"], "q": ["b"]]), ["p", "q"])
    }

    func testStillOwned() {
        let owners = ["a": "c1", "b": "c2", "c": "c1"]
        XCTAssertEqual(OffWhenOverridden.stillOwned(cue: "c1", owners: owners, attributes: ["c", "a", "b"]), ["a", "c"])
        XCTAssertEqual(OffWhenOverridden.stillOwned(cue: "c3", owners: owners, attributes: ["a"]), [])
    }
}
