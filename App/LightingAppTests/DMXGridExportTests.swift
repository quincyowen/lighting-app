import AppKit
import LightEngine
import SwiftUI
import XCTest
@testable import Lighting

/// The DMX monitor must draw its channel cells in ImageRenderer output (screenshot export), not only on screen.
@MainActor
final class DMXGridExportTests: XCTestCase {
    private func session() throws -> ShowSession {
        let show = Show(name: "Grid", fixtureTypes: [], fixtures: [], cues: [], playbacks: [], pages: [Page(id: 1, name: "Main", playbackIDs: [])])
        let s = ShowSession(show: show, services: false, persist: false, locked: false, fileURL: nil, prime: false, exportDirectory: nil, startLive: false)
        s.newShow()
        let type = try XCTUnwrap(s.show.fixtureTypes.first { $0.id == "par-rgb" })
        s.addFixtures(typeID: "par-rgb", modeID: try XCTUnwrap(type.modes.first).id, name: "Par", count: 8, universe: 1, address: 1)
        return s
    }

    private func orangePixels(_ s: ShowSession) -> Int {
        let renderer = ImageRenderer(content: DMXMonitorView().environmentObject(s).frame(width: 640, height: 520).environment(\.colorScheme, .dark))
        renderer.proposedSize = ProposedViewSize(width: 640, height: 520)
        renderer.scale = 1
        guard let tiff = renderer.nsImage?.tiffRepresentation, let rep = NSBitmapImageRep(data: tiff) else { return -1 }
        var count = 0
        for y in stride(from: 0, to: rep.pixelsHigh, by: 2) {
            for x in stride(from: 0, to: rep.pixelsWide, by: 2) {
                guard let c = rep.colorAt(x: x, y: y)?.usingColorSpace(.sRGB) else { continue }
                if c.redComponent > 0.6, c.blueComponent < 0.45, c.redComponent - c.blueComponent > 0.35 { count += 1 }
            }
        }
        return count
    }

    func testLiveChannelsShowInTheExportedImage() throws {
        let s = try session()
        let dark = orangePixels(s)
        s.selectedFixtureIDs = Set(s.show.fixtures.map(\.id))
        s.setLevel(attribute: "dimmer", value: 1)
        s.setLevel(attribute: "red", value: 1)
        s.setLevel(attribute: "green", value: 1)
        s.setLevel(attribute: "blue", value: 1)
        s.advance(0.5)
        XCTAssertGreaterThan(s.outputUniverses()[1]?.prefix(32).filter { $0 > 0 }.count ?? 0, 20)
        let lit = orangePixels(s)
        XCTAssertGreaterThan(lit, dark + 200, "lit cells should be drawn in the exported image (dark \(dark), lit \(lit))")
    }

    func testIdleUniverseHasNoLitCells() throws {
        let s = try session()
        XCTAssertLessThan(orangePixels(s), 50)
    }
}
