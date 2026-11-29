import XCTest
@testable import LightEngine

final class DimmerCurveTests: XCTestCase {
    func testApply() {
        XCTAssertEqual(DimmerCurve.linear.apply(0.5), 0.5)
        XCTAssertEqual(DimmerCurve.square.apply(0.5), 0.25)
        XCTAssertEqual(DimmerCurve.inverseSquare.apply(0.25), 0.5)
        XCTAssertEqual(DimmerCurve.sCurve.apply(0.25), 0.15625)
        XCTAssertEqual(DimmerCurve.sCurve.apply(0.5), 0.5)
        XCTAssertEqual(DimmerCurve.ledGamma.apply(0.5), 0.2176, accuracy: 0.0001)
        XCTAssertEqual(DimmerCurve.square.apply(2), 1)
        XCTAssertEqual(DimmerCurve.inverseSquare.apply(-1), 0)
        XCTAssertEqual(DimmerCurve.linear.apply(.nan), 0)
        XCTAssertEqual(DimmerCurve(rawValue: "ledGamma"), .ledGamma)
    }

    func testTable() {
        let t = DimmerCurve.ledGamma.table()
        XCTAssertEqual(t.count, 256)
        XCTAssertEqual(t.first, 0)
        XCTAssertEqual(t.last, 255)
        XCTAssertEqual(t[128], 56)
        XCTAssertEqual(DimmerCurve.square.table(steps: 5), [0, 16, 64, 143, 255])
        XCTAssertEqual(DimmerCurve.linear.table(steps: 1), [255])
        XCTAssertEqual(DimmerCurve.linear.table(steps: 0), [])
    }
}
