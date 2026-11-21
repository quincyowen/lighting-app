import Foundation

/// Art-Net RDM (ArtTod / ArtRdm) for a node such as an ENTTEC Storm 10.
///
/// Discovery and reads are ordinary Art-Net packets. Writes (address, mode, identify)
/// are refused unless the operator confirms them, and a running show needs a second confirmation.
public struct RDMDevice: Equatable, Identifiable {
    public var uid: String
    public var universe: Int
    public var manufacturer: String
    public var model: String
    public var mode: String
    public var footprint: Int
    public var address: Int
    public var lampHours: Int?
    public var temperatureC: Double?
    public var sensors: [String]
    public var errors: [String]

    public var id: String { "\(universe)-\(uid)" }

    public init(
        uid: String,
        universe: Int,
        manufacturer: String = "",
        model: String = "",
        mode: String = "",
        footprint: Int = 0,
        address: Int = 0,
        lampHours: Int? = nil,
        temperatureC: Double? = nil,
        sensors: [String] = [],
        errors: [String] = []
    ) {
        self.uid = uid
        self.universe = universe
        self.manufacturer = manufacturer
        self.model = model
        self.mode = mode
        self.footprint = footprint
        self.address = address
        self.lampHours = lampHours
        self.temperatureC = temperatureC
        self.sensors = sensors
        self.errors = errors
    }
}

public enum RDMWriteDecision: Equatable {
    case allowed
    case needsConfirmation
    case needsLiveConfirmation
}

public enum ArtNetRDM {
    public static let opcodeTodRequest: UInt16 = 0x8000
    public static let opcodeTodData: UInt16 = 0x8100
    public static let opcodeRdm: UInt16 = 0x8300
    public static let pidDeviceInfo: UInt16 = 0x0060
    public static let pidIdentify: UInt16 = 0x1000
    public static let pidDMXAddress: UInt16 = 0x00F0
    public static let pidDMXPersonality: UInt16 = 0x00E0

    public static func todRequest(net: Int, universe: Int) -> Data {
        var packet = Data()
        packet.append(contentsOf: ArtNet.id)
        packet.appendLE16(opcodeTodRequest)
        packet.appendBE16(ArtNet.protocolVersion)
        packet.append(0)
        packet.append(0)
        packet.append(contentsOf: [UInt8](repeating: 0, count: 7))
        packet.append(UInt8(net & 0x7F))
        packet.append(0)
        packet.append(1)
        packet.append(UInt8(universe & 0x0F))
        packet.append(contentsOf: [UInt8](repeating: 0, count: 31))
        return packet
    }

    public static func todData(universe: Int, uids: [[UInt8]]) -> Data {
        var packet = Data()
        packet.append(contentsOf: ArtNet.id)
        packet.appendLE16(opcodeTodData)
        packet.appendBE16(ArtNet.protocolVersion)
        packet.append(1)
        packet.append(1)
        packet.append(contentsOf: [UInt8](repeating: 0, count: 6))
        packet.append(1)
        packet.append(0)
        packet.append(0)
        packet.append(UInt8(universe & 0x0F))
        packet.appendBE16(UInt16(uids.count))
        packet.append(0)
        packet.append(UInt8(uids.count))
        for uid in uids.prefix(200) {
            var bytes = uid
            if bytes.count < 6 { bytes.append(contentsOf: [UInt8](repeating: 0, count: 6 - bytes.count)) }
            packet.append(contentsOf: bytes.prefix(6))
        }
        return packet
    }

    public static func parseTodData(_ data: Data) -> [[UInt8]] {
        guard data.count >= 28, Array(data.prefix(8)) == ArtNet.id, data.readLE16(8) == opcodeTodData else { return [] }
        let count = Int(data[27])
        var uids: [[UInt8]] = []
        var offset = 28
        for _ in 0..<count {
            guard offset + 6 <= data.count else { break }
            uids.append(Array(data[offset..<(offset + 6)]))
            offset += 6
        }
        return uids
    }

    public static func rdmGet(uid: [UInt8], parameter: UInt16, universe: Int) -> Data {
        var packet = Data()
        packet.append(contentsOf: ArtNet.id)
        packet.appendLE16(opcodeRdm)
        packet.appendBE16(ArtNet.protocolVersion)
        packet.append(1)
        packet.append(0)
        packet.append(contentsOf: [UInt8](repeating: 0, count: 5))
        packet.append(0)
        packet.append(0)
        packet.append(UInt8(universe & 0x0F))
        packet.append(contentsOf: rdmRequest(uid: uid, commandClass: 0x20, parameter: parameter, data: []))
        return packet
    }

    /// A write packet. Callers must pass a decision of `.allowed` or this returns nil.
    public static func rdmSet(uid: [UInt8], parameter: UInt16, universe: Int, data: [UInt8], decision: RDMWriteDecision) -> Data? {
        guard decision == .allowed else { return nil }
        var packet = Data()
        packet.append(contentsOf: ArtNet.id)
        packet.appendLE16(opcodeRdm)
        packet.appendBE16(ArtNet.protocolVersion)
        packet.append(1)
        packet.append(0)
        packet.append(contentsOf: [UInt8](repeating: 0, count: 5))
        packet.append(0)
        packet.append(0)
        packet.append(UInt8(universe & 0x0F))
        packet.append(contentsOf: rdmRequest(uid: uid, commandClass: 0x30, parameter: parameter, data: data))
        return packet
    }

    public static func writeDecision(liveShow: Bool, confirmed: Bool, confirmedDuringShow: Bool) -> RDMWriteDecision {
        if !confirmed { return .needsConfirmation }
        if liveShow && !confirmedDuringShow { return .needsLiveConfirmation }
        return .allowed
    }

    public static func deviceInfo(uid: String, universe: Int, payload: [UInt8]) -> RDMDevice {
        var device = RDMDevice(uid: uid, universe: universe)
        guard payload.count >= 19 else { return device }
        device.footprint = Int(UInt16(payload[11]) << 8 | UInt16(payload[12]))
        device.mode = "\(payload[13])"
        device.address = Int(UInt16(payload[15]) << 8 | UInt16(payload[16]))
        return device
    }

    public static func match(_ device: RDMDevice, types: [FixtureType]) -> FixtureType? {
        types.first { type in
            let maker = (type.manufacturer ?? "").lowercased()
            let model = (type.model ?? type.name).lowercased()
            let sameMaker = maker.isEmpty || maker == device.manufacturer.lowercased()
            return sameMaker && (model == device.model.lowercased() || type.name.lowercased() == device.model.lowercased())
        }
    }

    public static func mismatches(_ device: RDMDevice, fixture: Fixture, modeChannels: Int) -> [String] {
        var notes: [String] = []
        if device.address >= 1 && device.address != fixture.address {
            notes.append("\(device.uid) is at address \(device.address), the patch says \(fixture.address)")
        }
        if device.footprint > 0 && modeChannels > 0 && device.footprint != modeChannels {
            notes.append("\(device.uid) uses \(device.footprint) channels, the mode uses \(modeChannels)")
        }
        if device.mode.isEmpty == false && device.mode != fixture.modeID && device.mode != "0" {
            notes.append("\(device.uid) personality \(device.mode) does not match mode \(fixture.modeID)")
        }
        return notes
    }

    public static func uidString(_ bytes: [UInt8]) -> String {
        bytes.prefix(6).map { String(format: "%02X", $0) }.joined()
    }

    private static func rdmRequest(uid: [UInt8], commandClass: UInt8, parameter: UInt16, data: [UInt8]) -> [UInt8] {
        var body: [UInt8] = [0xCC, 0x01]
        let length = 24 + data.count
        body.append(UInt8(length))
        var destination = Array(uid.prefix(6))
        if destination.count < 6 { destination.append(contentsOf: [UInt8](repeating: 0, count: 6 - destination.count)) }
        body.append(contentsOf: destination)
        body.append(contentsOf: [0x41, 0x4C, 0x50, 0x00, 0x00, 0x01])
        body.append(1)
        body.append(1)
        body.append(0)
        body.append(0)
        body.append(0)
        body.append(commandClass)
        body.append(UInt8(parameter >> 8))
        body.append(UInt8(parameter & 0xFF))
        body.append(UInt8(data.count))
        body.append(contentsOf: data)
        let sum = body.reduce(0) { $0 + Int($1) }
        body.append(UInt8((sum >> 8) & 0xFF))
        body.append(UInt8(sum & 0xFF))
        return body
    }
}
