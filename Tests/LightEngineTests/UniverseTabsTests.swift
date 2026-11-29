import XCTest
@testable import LightEngine

final class UniverseTabsTests: XCTestCase {
    func testTabs() {
        let entries: [UniverseTabs.Entry] = [
            .init(id: "Spot 2", universe: 2, address: 20), .init(id: "Wash 1", universe: 1, address: 1),
            .init(id: "Spot 1", universe: 2, address: 1), .init(id: "Wash 2", universe: 1, address: 1),
            .init(id: "Haze", universe: 1, address: 500)]
        let fp = ["Spot 1": 16, "Spot 2": 16, "Wash 1": 8, "Wash 2": 8]
        XCTAssertEqual(UniverseTabs.tabs(entries, footprint: fp), [
            .init(universe: 1, ids: ["Wash 1", "Wash 2", "Haze"], channelsUsed: 16),
            .init(universe: 2, ids: ["Spot 1", "Spot 2"], channelsUsed: 32)])
        XCTAssertEqual(UniverseTabs.tabs([], footprint: fp), [])
    }
}
