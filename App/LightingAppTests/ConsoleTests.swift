import AppKit
import CoreMIDI
import LightEngine
import SwiftUI
import XCTest
@testable import Lighting

@MainActor
final class ConsoleTests: XCTestCase {
    func testCueByNameAndStageOwners() throws {
        let session = try makeSession()
        session.goCue(named: "song-3/chorus")
        session.advance(4)
        XCTAssertEqual(session.level(fixture: "fw1", attribute: "dimmer") ?? 0, 1, accuracy: 0.02)
        XCTAssertEqual(session.level(fixture: "fw1", attribute: "blue") ?? 0, 1, accuracy: 0.02)
        XCTAssertEqual(session.owner(fixture: "fw1", attribute: "dimmer"), "overlay")
        XCTAssertEqual(session.owner(fixture: "house1", attribute: "dimmer"), "baseline")
        XCTAssertEqual(session.stack.first { $0.id == "overlay" }?.state, "Active")
        XCTAssertEqual(session.stack.first { $0.id == "baseline" }?.state, "Partial")
    }

    func testStorm10PortRemapStaysOnLoopback() throws {
        var show = try loadSample()
        show.settings.outputProtocol = .loopback
        show.settings.storm10 = [StormPortMap(universe: 1, port: 4), StormPortMap(universe: 2, port: 5)]
        let session = ShowSession(show: show, services: false, persist: false, locked: false, fileURL: nil, prime: false, exportDirectory: nil)
        let universes = session.outputUniverses()
        XCTAssertNotNil(universes[4])
        XCTAssertNil(universes[1])
        XCTAssertGreaterThan(universes[4]?[0] ?? 0, 0)
    }

    func testProgrammerStoreSurvivesReload() throws {
        let session = try makeSession()
        session.selectedFixtureIDs = ["fw1"]
        session.selectedCueID = "chorus"
        session.setLevel(attribute: "green", value: 0.5)
        session.storeIntoSelectedCue()
        let cell = session.show.cues.first { $0.id == "chorus" }?.fixtureValues["fw1"]?["green"]
        XCTAssertEqual(cell?.value ?? -1, 0.5, accuracy: 0.02)
        session.goCue(named: "song-3/chorus")
        session.advance(4)
        XCTAssertEqual(session.level(fixture: "fw1", attribute: "green") ?? 0, 0.5, accuracy: 0.05)
    }

    func testLockClearsProgrammerAndBlocksPatch() throws {
        let session = try makeSession()
        session.selectedFixtureIDs = ["fw1"]
        session.setLevel(attribute: "dimmer", value: 1)
        XCTAssertTrue(session.programmerOn)
        session.lock()
        XCTAssertFalse(session.programmerOn)
        let before = session.show.fixtures.count
        session.addFixtures(typeID: "rgb-par", modeID: "4ch", name: "Extra", count: 1, universe: 1, address: 40)
        XCTAssertEqual(session.show.fixtures.count, before)
        session.unlock(code: "nope")
        XCTAssertTrue(session.locked)
        session.unlock(code: "2468")
        XCTAssertFalse(session.locked)
    }

    func testDesignAndLiveRender() throws {
        let session = try makeSession(prime: true)
        let design = render(DesignView().environmentObject(session))
        let live = render(LiveView().environmentObject(session))
        XCTAssertGreaterThan(design.size.width, 1000)
        XCTAssertGreaterThan(live.size.height, 600)
        XCTAssertGreaterThan(averageLuma(design), 0.02)
        XCTAssertGreaterThan(averageLuma(live), 0.02)
        let directory = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("lighting-shots", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try png(design).write(to: directory.appendingPathComponent("design.png"))
        try png(live).write(to: directory.appendingPathComponent("live.png"))
        let designAttachment = XCTAttachment(image: design)
        designAttachment.name = "design"
        designAttachment.lifetime = .keepAlways
        add(designAttachment)
        let liveAttachment = XCTAttachment(image: live)
        liveAttachment.name = "live"
        liveAttachment.lifetime = .keepAlways
        add(liveAttachment)
    }

    func testCoreMIDIDeliversANote() throws {
        let expectation = expectation(description: "midi")
        let input = MIDIInput()
        input.onEvent = { channel, note, _, noteOn in
            if noteOn && note == 61 && channel == 1 { expectation.fulfill() }
        }
        var client = MIDIClientRef()
        var source = MIDIEndpointRef()
        XCTAssertEqual(MIDIClientCreate("LightingTest" as CFString, nil, nil, &client), noErr)
        XCTAssertEqual(MIDISourceCreate(client, "Lighting Test Source" as CFString, &source), noErr)
        input.start()
        var packet = MIDIPacket()
        packet.timeStamp = 0
        packet.length = 3
        packet.data.0 = 0x90
        packet.data.1 = 61
        packet.data.2 = 100
        var list = MIDIPacketList(numPackets: 1, packet: packet)
        MIDIReceived(source, &list)
        wait(for: [expectation], timeout: 3)
        input.stop()
        MIDIEndpointDispose(source)
        MIDIClientDispose(client)
    }

    private func makeSession(prime: Bool = false) throws -> ShowSession {
        ShowSession(
            show: try loadSample(),
            services: false,
            persist: false,
            locked: false,
            fileURL: nil,
            prime: prime,
            exportDirectory: nil,
            startLive: false
        )
    }

    private func loadSample() throws -> Show {
        let url = try XCTUnwrap(ShowFile.sampleURL())
        return try Show.load(from: url)
    }

    private func render<V: View>(_ view: V) -> NSImage {
        let renderer = ImageRenderer(content: view.frame(width: 1440, height: 900).environment(\.colorScheme, .dark))
        renderer.proposedSize = ProposedViewSize(width: 1440, height: 900)
        renderer.scale = 1
        return renderer.nsImage ?? NSImage(size: .zero)
    }

    private func averageLuma(_ image: NSImage) -> Double {
        guard let tiff = image.tiffRepresentation, let rep = NSBitmapImageRep(data: tiff) else { return 0 }
        let width = rep.pixelsWide
        let height = rep.pixelsHigh
        guard width > 0, height > 0 else { return 0 }
        var total = 0.0
        var count = 0
        for y in stride(from: 0, to: height, by: 20) {
            for x in stride(from: 0, to: width, by: 20) {
                guard let color = rep.colorAt(x: x, y: y) else { continue }
                total += Double(color.brightnessComponent)
                count += 1
            }
        }
        return count == 0 ? 0 : total / Double(count)
    }

    private func png(_ image: NSImage) throws -> Data {
        guard let tiff = image.tiffRepresentation, let rep = NSBitmapImageRep(data: tiff),
              let data = rep.representation(using: .png, properties: [:]) else {
            throw NSError(domain: "lighting", code: 1)
        }
        return data
    }
}
