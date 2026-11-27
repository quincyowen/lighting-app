import XCTest
@testable import LightEngine

final class UniversalPresetTests: XCTestCase {
    let types = ["w1": "wash", "w2": "wash", "s1": "spot", "x9": "par"]
    let perType: [String: [String: Double]] = ["wash": ["dimmer": 1, "red": 0.5], "spot": ["pan": 0.25]]
    let perFixture: [String: [String: Double]] = ["w1": ["red": 0.1, "zoom": 0.3], "ghost": ["dimmer": 1]]

    func testResolve() {
        let out = UniversalPreset.resolve(fixtureTypes: types, perType: perType, perFixture: perFixture)
        XCTAssertEqual(out, [
            "w1": ["dimmer": 1, "red": 0.1, "zoom": 0.3],
            "w2": ["dimmer": 1, "red": 0.5],
            "s1": ["pan": 0.25],
        ])
    }

    func testNewlyCovered() {
        XCTAssertEqual(UniversalPreset.newlyCovered(fixtureTypes: types, perType: perType, perFixture: perFixture), ["s1", "w2"])
    }

    func testEmpty() {
        XCTAssertEqual(UniversalPreset.resolve(fixtureTypes: [:], perType: perType, perFixture: perFixture), [:])
        XCTAssertEqual(UniversalPreset.newlyCovered(fixtureTypes: [:], perType: perType, perFixture: perFixture), [])
    }
}
