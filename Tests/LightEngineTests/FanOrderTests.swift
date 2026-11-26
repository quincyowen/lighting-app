import XCTest
@testable import LightEngine

final class FanOrderTests: XCTestCase {
    private func make(_ id: String, _ name: String, _ universe: Int, _ address: Int, _ x: Double?, _ y: Double?) -> Fixture {
        var f = Fixture(id: id, typeID: "t", modeID: "m", universe: universe, address: address)
        f.name = name
        f.stageX = x
        f.stageY = y
        return f
    }

    private var rig: [Fixture] {
        [
            make("a", "MH10", 1, 30, 0.9, 0.2),
            make("b", "MH2", 1, 10, 0.1, 0.8),
            make("c", "MH1", 2, 1, nil, nil),
            make("d", "Wash", 1, 20, 0.5, 0.5),
        ]
    }

    func testOrders() {
        XCTAssertEqual(FanMath.order(rig, by: .leftToRight), ["b", "d", "a", "c"])
        XCTAssertEqual(FanMath.order(rig, by: .rightToLeft), ["a", "d", "b", "c"])
        XCTAssertEqual(FanMath.order(rig, by: .topToBottom), ["a", "d", "b", "c"])
        XCTAssertEqual(FanMath.order(rig, by: .bottomToTop), ["b", "d", "a", "c"])
        XCTAssertEqual(FanMath.order(rig, by: .nameAscending), ["c", "b", "a", "d"])
        XCTAssertEqual(FanMath.order(rig, by: .nameDescending), ["d", "a", "b", "c"])
        XCTAssertEqual(FanMath.order(rig, by: .byAddress), ["b", "d", "a", "c"])
    }

    func testTiesKeepShowOrder() {
        let tied = [make("e", "E", 1, 1, 0.5, 0), make("f", "F", 1, 5, 0.5, 0), make("g", "G", 1, 9, 0.2, 0)]
        XCTAssertEqual(FanMath.order(tied, by: .leftToRight), ["g", "e", "f"])
        XCTAssertEqual(FanMath.order(tied, by: .topToBottom), ["e", "f", "g"])
        XCTAssertEqual(FanMath.order([], by: .byAddress), [])
    }
}