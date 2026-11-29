import XCTest
@testable import LightEngine

final class CodableRoundTripTests: XCTestCase {
    struct Good: Codable { var name = "Wash"; var levels = [0.5, 1.0]; var tags = ["a": 1] }

    struct Lossy: Codable {
        var name = "Spot"
        var level = 0.75
        var steps = [1, 2, 3]
        enum CodingKeys: String, CodingKey { case name, level, steps }
        init() {}
        init(from decoder: Decoder) throws {
            let c = try decoder.container(keyedBy: CodingKeys.self)
            name = try c.decode(String.self, forKey: .name)
            steps = Array(try c.decode([Int].self, forKey: .steps).prefix(2))
            level = 0
        }
    }

    func testRoundTrip() throws {
        XCTAssertEqual(try CodableRoundTrip.mismatches(Good()), [])
        XCTAssertEqual(try CodableRoundTrip.mismatches(Lossy()), ["$.level", "$.steps#count"])
    }

    func testDiff() {
        XCTAssertEqual(CodableRoundTrip.diff(["a": 1, "b": [1, 2]], ["a": 1, "b": [1]]), ["$.b#count"])
        XCTAssertEqual(CodableRoundTrip.diff(["a": ["x": 1]], ["a": ["x": 2, "y": 3]]), ["$.a.x", "$.a.y"])
        XCTAssertEqual(CodableRoundTrip.diff([1, "q"], [1, "r"], path: "root"), ["root[1]"])
        XCTAssertEqual(CodableRoundTrip.diff(1, "1"), ["$"])
        XCTAssertEqual(CodableRoundTrip.diff(nil, nil), [])
        XCTAssertEqual(CodableRoundTrip.diff(["k": 1], [1]), ["$"])
    }
}
