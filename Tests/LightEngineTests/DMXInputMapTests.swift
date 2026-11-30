import XCTest
@testable import LightEngine

final class DMXInputMapTests: XCTestCase {
    private let bindings = [
        DMXInputBinding(universe: 1, channel: 1, control: "a"),
        DMXInputBinding(universe: 1, channel: 2, control: "b"),
        DMXInputBinding(universe: 1, channel: 3, control: "c"),
        DMXInputBinding(universe: 1, channel: 9, control: "far"),
        DMXInputBinding(universe: 2, channel: 1, control: "d"),
        DMXInputBinding(universe: 3, channel: 1, control: "missing"),
    ]
    private let previous: [Int: [UInt8]] = [1: [0, 100, 200]]
    private let current: [Int: [UInt8]] = [1: [0, 103, 255], 2: [51]]

    func testThresholdFiltersSmallMoves() {
        let out = DMXInputMap.changes(bindings: bindings, previous: previous, current: current, threshold: 5)
        XCTAssertEqual(Set(out.keys), ["c", "d"])
        XCTAssertEqual(out["c"]!, 1, accuracy: 1e-9)
        XCTAssertEqual(out["d"]!, 0.2, accuracy: 1e-9)
    }

    func testLowerThresholdAndFloor() {
        let out = DMXInputMap.changes(bindings: bindings, previous: previous, current: current, threshold: 3)
        XCTAssertEqual(Set(out.keys), ["b", "c", "d"])
        XCTAssertEqual(out["b"]!, 103.0 / 255.0, accuracy: 1e-9)
        let zero = DMXInputMap.changes(bindings: bindings, previous: previous, current: current, threshold: 0)
        XCTAssertEqual(Set(zero.keys), ["b", "c", "d"])
    }

    func testLaterBindingWins() {
        let two = [DMXInputBinding(universe: 1, channel: 1, control: "x"), DMXInputBinding(universe: 1, channel: 2, control: "x")]
        let out = DMXInputMap.changes(bindings: two, previous: [:], current: [1: [255, 0]], threshold: 1)
        XCTAssertEqual(out, ["x": 0])
    }
}
