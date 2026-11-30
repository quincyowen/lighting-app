import XCTest
@testable import LightEngine

final class NodeListTests: XCTestCase {
    func testUpsertKeepsPosition() {
        var list = NodeList.upsert([], ip: "10.0.0.5", name: "Node A", at: 1)
        list = NodeList.upsert(list, ip: "10.0.0.6", name: "Node B", at: 2)
        list = NodeList.upsert(list, ip: "10.0.0.5", name: "Node A2", at: 3)
        XCTAssertEqual(list, [ArtNode(ip: "10.0.0.5", name: "Node A2", lastSeen: 3), ArtNode(ip: "10.0.0.6", name: "Node B", lastSeen: 2)])
    }

    func testPrune() {
        let list = [ArtNode(ip: "a", name: "", lastSeen: 0), ArtNode(ip: "b", name: "", lastSeen: 7), ArtNode(ip: "c", name: "", lastSeen: 10)]
        XCTAssertEqual(NodeList.pruned(list, now: 10, timeout: 3).map(\.ip), ["b", "c"])
    }

    func testNumericSort() {
        let list = ["bogus", "10.0.0.20", "10.0.0.3", "2.0.0.1", "10.0.0.256", "10.0.0.3"].enumerated().map {
            ArtNode(ip: $0.element, name: "n\(5 - $0.offset)", lastSeen: 0)
        }
        XCTAssertEqual(NodeList.sorted(list).map { "\($0.ip) \($0.name)" },
                       ["2.0.0.1 n2", "10.0.0.3 n0", "10.0.0.3 n3", "10.0.0.20 n4", "10.0.0.256 n1", "bogus n5"])
    }
}
