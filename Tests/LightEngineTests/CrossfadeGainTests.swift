import XCTest
@testable import LightEngine

final class CrossfadeGainTests: XCTestCase {
    func testGains() {
        XCTAssertEqual(CrossfadeGain.gains(0.25, curve: .linear).outgoing, 0.75)
        XCTAssertEqual(CrossfadeGain.gains(2, curve: .linear).incoming, 1)
        let mid = CrossfadeGain.gains(0.5, curve: .equalPower)
        XCTAssertEqual(mid.outgoing, 0.5.squareRoot(), accuracy: 1e-12)
        XCTAssertEqual(mid.incoming, 0.5.squareRoot(), accuracy: 1e-12)
        XCTAssertEqual(CrossfadeGain.gains(0, curve: .equalPower).outgoing, 1, accuracy: 1e-12)
        XCTAssertEqual(CrossfadeGain.gains(1, curve: .equalPower).outgoing, 0, accuracy: 1e-12)
        XCTAssertEqual(CrossfadeGain.gains(-1, curve: .equalPower).incoming, 0, accuracy: 1e-12)
    }
}
