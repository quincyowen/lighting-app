import XCTest
@testable import LightEngine

final class MathEntryTests: XCTestCase {
    func testPrecedence() {
        XCTAssertEqual(MathEntry.evaluate("50+10*2"), 70)
        XCTAssertEqual(MathEntry.evaluate("100/4-5"), 20)
        XCTAssertEqual(MathEntry.evaluate("8-2-1"), 5)
        XCTAssertEqual(MathEntry.evaluate("8/2/2"), 2)
        XCTAssertEqual(MathEntry.evaluate("2+3*4-6/2"), 11)
    }

    func testNumbersAndUnary() {
        XCTAssertEqual(MathEntry.evaluate(" -5 + 2 "), -3)
        XCTAssertEqual(MathEntry.evaluate("10*-2"), -20)
        XCTAssertEqual(MathEntry.evaluate("1.5*2"), 3)
        XCTAssertEqual(MathEntry.evaluate(".5+5."), 5.5)
        XCTAssertEqual(MathEntry.evaluate("42"), 42)
    }

    func testInvalid() {
        XCTAssertNil(MathEntry.evaluate("5/0"))
        XCTAssertNil(MathEntry.evaluate("5+"))
        XCTAssertNil(MathEntry.evaluate(""))
        XCTAssertNil(MathEntry.evaluate("2x3"))
        XCTAssertNil(MathEntry.evaluate("1..2"))
        XCTAssertNil(MathEntry.evaluate("--1"))
        XCTAssertNil(MathEntry.evaluate("5*/2"))
        XCTAssertNil(MathEntry.evaluate("-"))
    }
}
