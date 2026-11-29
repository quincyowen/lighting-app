import XCTest
@testable import LightEngine

final class FixtureDiffTests: XCTestCase {
    func testDiff() {
        let old = [
            Fixture(id: "w1", name: "Wash 1", typeID: "aura", modeID: "std", universe: 1, address: 1),
            Fixture(id: "w2", name: "Wash 2", typeID: "aura", modeID: "std", universe: 1, address: 15),
            Fixture(id: "s1", name: "Spot 1", typeID: "mac", modeID: "a", universe: 2, address: 1),
        ]
        let new = [
            Fixture(id: "w1", name: "Wash 1", typeID: "aura", modeID: "std", universe: 1, address: 1),
            Fixture(id: "s1", name: "Spot DSL", typeID: "mac", modeID: "b", universe: 2, address: 40),
            Fixture(id: "p1", name: "Par 1", typeID: "par", modeID: "rgb", universe: 3, address: 7),
        ]
        XCTAssertEqual(FixtureDiff.diff(old: old, new: new), [
            .init(id: "w2", kind: .removed, detail: "Wash 2"),
            .init(id: "s1", kind: .renamed, detail: "Spot 1 → Spot DSL"),
            .init(id: "s1", kind: .repatched, detail: "2.1 → 2.40"),
            .init(id: "s1", kind: .retyped, detail: "mac/a → mac/b"),
            .init(id: "p1", kind: .added, detail: "Par 1 at 3.7"),
        ])
        XCTAssertEqual(FixtureDiff.diff(old: old, new: old), [])
    }
}
