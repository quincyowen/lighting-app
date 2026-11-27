import XCTest
@testable import LightEngine

final class CloneProgrammingTests: XCTestCase {
    let cues: [String: [String: [String: Double]]] = [
        "c1": ["fw": ["dimmer": 1, "red": 0.5], "sp": ["dimmer": 0.2]],
        "c2": ["sp": ["dimmer": 0.7]],
        "c3": ["fw": [:]],
    ]

    func testMergeKeepsExisting() {
        let out = CloneProgramming.clone(cues, from: "fw", to: "sp", overwrite: false)
        XCTAssertEqual(out, [
            "c1": ["fw": ["dimmer": 1, "red": 0.5], "sp": ["dimmer": 0.2, "red": 0.5]],
            "c2": ["sp": ["dimmer": 0.7]],
            "c3": ["fw": [:]],
        ])
    }

    func testOverwriteAndNewTarget() {
        let out = CloneProgramming.clone(cues, from: "fw", to: "sp", overwrite: true)
        XCTAssertEqual(out["c1"]?["sp"], ["dimmer": 1, "red": 0.5])
        XCTAssertEqual(out["c2"]?["sp"], ["dimmer": 0.7])
        let added = CloneProgramming.clone(cues, from: "fw", to: "mh", overwrite: false)
        XCTAssertEqual(added["c1"]?["mh"], ["dimmer": 1, "red": 0.5])
        XCTAssertNil(added["c3"]?["mh"])
    }

    func testCuesTouched() {
        XCTAssertEqual(CloneProgramming.cuesTouched(cues, by: "sp"), ["c1", "c2"])
        XCTAssertEqual(CloneProgramming.cuesTouched(cues, by: "fw"), ["c1"])
        XCTAssertEqual(CloneProgramming.cuesTouched(cues, by: "zz"), [])
    }
}
