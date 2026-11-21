import XCTest
@testable import LightEngine

final class ArtNetRDMTests: XCTestCase {
    func testDiscoveryRoundTripAndWriteGate() {
        let request = ArtNetRDM.todRequest(net: 0, universe: 1)
        XCTAssertEqual(request.readLE16(8), ArtNetRDM.opcodeTodRequest)
        let uid: [UInt8] = [0x21, 0x2A, 0x00, 0x00, 0x00, 0x0A]
        let tod = ArtNetRDM.todData(universe: 1, uids: [uid])
        XCTAssertEqual(ArtNetRDM.parseTodData(tod), [uid])
        let get = ArtNetRDM.rdmGet(uid: uid, parameter: ArtNetRDM.pidDeviceInfo, universe: 1)
        XCTAssertEqual(get.readLE16(8), ArtNetRDM.opcodeRdm)
        XCTAssertNil(ArtNetRDM.rdmSet(uid: uid, parameter: ArtNetRDM.pidDMXAddress, universe: 1, data: [0, 10], decision: .needsConfirmation))
        XCTAssertNil(ArtNetRDM.rdmSet(uid: uid, parameter: ArtNetRDM.pidDMXAddress, universe: 1, data: [0, 10], decision: .needsLiveConfirmation))
        XCTAssertNotNil(ArtNetRDM.rdmSet(uid: uid, parameter: ArtNetRDM.pidIdentify, universe: 1, data: [1], decision: .allowed))
        XCTAssertEqual(ArtNetRDM.writeDecision(liveShow: false, confirmed: false, confirmedDuringShow: false), .needsConfirmation)
        XCTAssertEqual(ArtNetRDM.writeDecision(liveShow: true, confirmed: true, confirmedDuringShow: false), .needsLiveConfirmation)
        XCTAssertEqual(ArtNetRDM.writeDecision(liveShow: true, confirmed: true, confirmedDuringShow: true), .allowed)
    }

    func testDeviceInfoMatchAndPatchWarnings() {
        var payload = [UInt8](repeating: 0, count: 19)
        payload[11] = 0
        payload[12] = 12
        payload[13] = 2
        payload[15] = 0
        payload[16] = 25
        let device = ArtNetRDM.deviceInfo(uid: "212A0000000A", universe: 1, payload: payload)
        deviceNotes(device)
        XCTAssertEqual(device.footprint, 12)
        XCTAssertEqual(device.address, 25)
        XCTAssertEqual(device.mode, "2")
        let type = FixtureType(id: "wash", name: "Wash", manufacturer: "Example", modes: [
            FixtureMode(id: "2", name: "2", channels: Array(repeating: ChannelDef(attribute: "dimmer", kind: .intensity), count: 12)),
        ], model: "Wash")
        var named = device
        named.manufacturer = "Example"
        named.model = "Wash"
        XCTAssertEqual(ArtNetRDM.match(named, types: [type])?.id, "wash")
        let fixture = Fixture(id: "a", typeID: "wash", modeID: "std", universe: 1, address: 1)
        let notes = ArtNetRDM.mismatches(named, fixture: fixture, modeChannels: 12)
        XCTAssertTrue(notes.contains { $0.contains("address 25") })
        XCTAssertTrue(notes.contains { $0.contains("personality 2") })
    }

    private func deviceNotes(_ device: RDMDevice) {
        XCTAssertEqual(device.universe, 1)
    }
}
