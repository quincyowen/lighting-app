import XCTest
@testable import LightEngine

final class PortCheckTests: XCTestCase {
    typealias I = PortCheck.Issue

    func testIssues() {
        let ports = ["OSC in": 8000, "Companion": 8000, "Art-Net": 6454, "Bad": 70000, "Zero": 0, "sACN": 5568, "Also zero": 0]
        XCTAssertEqual(PortCheck.issues(ports), [
            I(port: 0, names: ["Also zero"], reason: "invalid"), I(port: 0, names: ["Zero"], reason: "invalid"),
            I(port: 8000, names: ["Companion", "OSC in"], reason: "conflict"),
            I(port: 70000, names: ["Bad"], reason: "invalid")])
        XCTAssertEqual(PortCheck.issues(["A": 9000, "B": 9001]), [])
        XCTAssertEqual(PortCheck.issues(["A": 53000, "B": 53000, "C": 53000]), [I(port: 53000, names: ["A", "B", "C"], reason: "conflict")])
    }
}
