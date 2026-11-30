import XCTest
@testable import LightEngine

final class PlotLayersTests: XCTestCase {
    private let layers = [
        PlotLayer(name: "Truss", visible: true, locked: true),
        PlotLayer(name: "Fixtures", visible: true, locked: false),
        PlotLayer(name: "Set", visible: false, locked: false),
    ]
    private let items = ["Spot 1": "Fixtures", "Pipe A": "Truss", "Riser": "Set", "Mic": "Band", "Spot 0": "Fixtures"]

    func testVisibleAndSelectable() {
        XCTAssertEqual(PlotLayers.visible(items, layers: layers), ["Mic", "Pipe A", "Spot 0", "Spot 1"])
        XCTAssertEqual(PlotLayers.selectable(items, layers: layers), ["Mic", "Spot 0", "Spot 1"])
    }

    func testDrawOrder() {
        XCTAssertEqual(PlotLayers.drawOrder(items, layers: layers), ["Mic", "Pipe A", "Spot 0", "Spot 1"])
        XCTAssertEqual(PlotLayers.drawOrder(["b": "Fixtures", "a": "Truss"], layers: layers), ["a", "b"])
        XCTAssertEqual(PlotLayers.drawOrder([:], layers: layers), [])
    }
}
