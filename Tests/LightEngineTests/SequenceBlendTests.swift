import XCTest
@testable import LightEngine

final class SequenceBlendTests: XCTestCase {
    private let dimmer = FixtureAttribute(fixture: "a", attribute: "dimmer")
    private let gobo = FixtureAttribute(fixture: "a", attribute: "gobo")
    private let red = FixtureAttribute(fixture: "a", attribute: "red")
    private let pan = FixtureAttribute(fixture: "a", attribute: "pan")

    private func run(_ mix: Double) -> [FixtureAttribute: Double] {
        SequenceMath.blend(
            from: [dimmer: 1, gobo: 0.2, pan: 0.4],
            to: [dimmer: 0, gobo: 0.8, red: 0.6],
            mix: mix,
            isFadeable: { $0.attribute != "gobo" }
        )
    }

    private func check(_ got: [FixtureAttribute: Double], _ want: [FixtureAttribute: Double], file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Set(got.keys), Set(want.keys), "keys", file: file, line: line)
        for (key, value) in want { XCTAssertEqual(got[key] ?? -1, value, accuracy: 1e-9, "\(key)", file: file, line: line) }
    }

    func testBlend() {
        check(run(0), [dimmer: 1, gobo: 0.2, pan: 0.4, red: 0.6])
        check(run(0.25), [dimmer: 0.75, gobo: 0.2, pan: 0.4, red: 0.6])
        check(run(0.5), [dimmer: 0.5, gobo: 0.8, red: 0.6])
        check(run(1), [dimmer: 0, gobo: 0.8, red: 0.6])
    }

    func testMixIsClamped() {
        check(run(1.7), [dimmer: 0, gobo: 0.8, red: 0.6])
        check(run(-1), [dimmer: 1, gobo: 0.2, pan: 0.4, red: 0.6])
    }
}