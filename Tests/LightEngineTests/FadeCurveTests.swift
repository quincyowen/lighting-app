import XCTest
@testable import LightEngine

final class FadeCurveTests: XCTestCase {
    func testShapes() {
        XCTAssertEqual(FadeCurve.value(.linear, 0.25), 0.25)
        XCTAssertEqual(FadeCurve.value(.easeIn, 0.5), 0.25)
        XCTAssertEqual(FadeCurve.value(.easeOut, 0.5), 0.75)
        XCTAssertEqual(FadeCurve.value(.easeInOut, 0.25), 0.125)
        XCTAssertEqual(FadeCurve.value(.easeInOut, 0.5), 0.5)
        XCTAssertEqual(FadeCurve.value(.easeInOut, 0.75), 0.875)
        XCTAssertEqual(FadeCurve.value(.snapStart, 0), 0)
        XCTAssertEqual(FadeCurve.value(.snapStart, 0.01), 1)
        XCTAssertEqual(FadeCurve.value(.snapEnd, 0.99), 0)
        XCTAssertEqual(FadeCurve.value(.snapEnd, 1), 1)
    }

    func testClampDiscreteBlend() {
        XCTAssertEqual(FadeCurve.value(.linear, 1.5), 1)
        XCTAssertEqual(FadeCurve.value(.easeIn, -1), 0)
        XCTAssertEqual(FadeCurve.discrete(0.49), 0)
        XCTAssertEqual(FadeCurve.discrete(0.5), 1)
        XCTAssertEqual(FadeCurve.blend(from: 0, to: 10, x: 0.5, kind: .easeOut), 7.5)
        XCTAssertEqual(FadeCurve.blend(from: 10, to: 0, x: 0.5, kind: .linear), 5)
        XCTAssertEqual(FadeCurveKind.allCases.count, 6)
    }
}
