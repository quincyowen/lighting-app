import XCTest
@testable import LightEngine

final class SeededRandomTests: XCTestCase {
    func testSequence() {
        var r = SeededRandom(seed: 1)
        XCTAssertEqual(r.next(), 0x47E4CE4B896CDD1D)
        XCTAssertEqual(r.next(), 0xABCFA6A8E079651D)
        XCTAssertEqual(r.next(), 0xB9D10D8FEB731F57)
        var a = SeededRandom(seed: 0), b = SeededRandom(seed: 0x9E3779B97F4A7C15)
        XCTAssertEqual(a.next(), b.next())
    }

    func testHelpers() {
        var r = SeededRandom(seed: 42)
        XCTAssertEqual(r.nextDouble(), 0.33908526400192196, accuracy: 1e-15)
        var s = SeededRandom(seed: 42)
        XCTAssertEqual(s.nextInt(below: 10), 0)
        XCTAssertEqual(s.nextInt(below: 0), 0)
        var t = SeededRandom(seed: 7)
        for _ in 0..<100 { XCTAssertTrue((0..<6).contains(t.nextInt(below: 6))) }
    }
}
