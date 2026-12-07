import XCTest
@testable import LightEngine

final class LightkeyMovementShapeTests: XCTestCase {
    func testExact() {
        let a = LightkeyMovementShape.effectKind("Figure 8")
        XCTAssertEqual(a?.kind, "moveFigure8")
        XCTAssertEqual(a?.exact, true)
        XCTAssertEqual(LightkeyMovementShape.effectKind("Horizontal-Line")?.kind, "movePanSweep")
        XCTAssertEqual(LightkeyMovementShape.effectKind("tilt_line")?.kind, "moveTiltSweep")
        XCTAssertEqual(LightkeyMovementShape.effectKind(" CIRCLE ")?.kind, "moveCircle")
    }

    func testApproximateAndUnknown() {
        let s = LightkeyMovementShape.effectKind("Square")
        XCTAssertEqual(s?.kind, "moveCircle")
        XCTAssertEqual(s?.exact, false)
        XCTAssertEqual(LightkeyMovementShape.effectKind("Random")?.kind, "moveBallyhoo")
        XCTAssertEqual(LightkeyMovementShape.effectKind("Random")?.exact, false)
        XCTAssertNil(LightkeyMovementShape.effectKind("spiral"))
        XCTAssertNil(LightkeyMovementShape.effectKind(""))
    }
}
