import Foundation

/// One controllable parameter on one fixture. Values in the engine are normalized 0...1.
public struct FixtureAttribute: Hashable, Codable, Comparable {
    public var fixture: String
    public var attribute: String

    public init(fixture: String, attribute: String) {
        self.fixture = fixture
        self.attribute = attribute
    }

    public static func < (lhs: FixtureAttribute, rhs: FixtureAttribute) -> Bool {
        if lhs.fixture != rhs.fixture { return lhs.fixture < rhs.fixture }
        return lhs.attribute < rhs.attribute
    }
}

public enum AttributeKind: String, Codable, Equatable {
    case intensity
    case color
    case position
    case beam
    case gobo
    case control
    case other
}

public enum Resolution: String, Codable, Equatable, Hashable {
    case bit8 = "8"
    case bit16 = "16"

    var footprint: Int { self == .bit16 ? 2 : 1 }
}

/// One DMX slot (or a coarse/fine pair) inside a fixture mode.
public struct ChannelDef: Codable, Equatable {
    public var attribute: String
    public var kind: AttributeKind
    public var resolution: Resolution
    public var fadeable: Bool
    public var defaultValue: Double
    /// Occupies DMX addresses but is not a controllable attribute.
    public var gap: Bool
    /// Name from the source file (GDTF attribute, OFL channel, QLC+ channel) before it was normalized.
    public var sourceName: String?
    /// DMX ranges inside this channel. Cues still store the attribute, not these slot numbers.
    public var capabilities: [CapabilityRange]
    /// Name of a wheel this channel indexes, when the source defines one.
    public var wheel: String?
    public var physicalFrom: Double?
    public var physicalTo: Double?
    /// Programmer highlight level, 0...1. Nil means full.
    public var highlight: Double?
    /// Output is one minus the cue value.
    public var invert: Bool

    public init(
        attribute: String,
        kind: AttributeKind,
        resolution: Resolution = .bit8,
        fadeable: Bool = true,
        defaultValue: Double = 0,
        gap: Bool = false,
        sourceName: String? = nil,
        capabilities: [CapabilityRange] = [],
        wheel: String? = nil,
        physicalFrom: Double? = nil,
        physicalTo: Double? = nil,
        highlight: Double? = nil,
        invert: Bool = false
    ) {
        self.attribute = attribute
        self.kind = kind
        self.resolution = resolution
        self.fadeable = fadeable
        self.defaultValue = defaultValue
        self.gap = gap
        self.sourceName = sourceName
        self.capabilities = capabilities
        self.wheel = wheel
        self.physicalFrom = physicalFrom
        self.physicalTo = physicalTo
        self.highlight = highlight
        self.invert = invert
    }

    private enum CodingKeys: String, CodingKey {
        case attribute, kind, resolution, fadeable, defaultValue, gap
        case sourceName, capabilities, wheel, physicalFrom, physicalTo, highlight, invert
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        attribute = try c.decodeIfPresent(String.self, forKey: .attribute) ?? ""
        kind = try c.decodeIfPresent(AttributeKind.self, forKey: .kind) ?? .other
        resolution = try c.decodeIfPresent(Resolution.self, forKey: .resolution) ?? .bit8
        fadeable = try c.decodeIfPresent(Bool.self, forKey: .fadeable) ?? (kind == .intensity || kind == .color || kind == .position || kind == .beam)
        defaultValue = try c.decodeIfPresent(Double.self, forKey: .defaultValue) ?? 0
        gap = try c.decodeIfPresent(Bool.self, forKey: .gap) ?? false
        sourceName = try c.decodeIfPresent(String.self, forKey: .sourceName)
        capabilities = try c.decodeIfPresent([CapabilityRange].self, forKey: .capabilities) ?? []
        wheel = try c.decodeIfPresent(String.self, forKey: .wheel)
        physicalFrom = try c.decodeIfPresent(Double.self, forKey: .physicalFrom)
        physicalTo = try c.decodeIfPresent(Double.self, forKey: .physicalTo)
        highlight = try c.decodeIfPresent(Double.self, forKey: .highlight)
        invert = try c.decodeIfPresent(Bool.self, forKey: .invert) ?? false
        if attribute.isEmpty && !gap {
            throw DecodingError.dataCorruptedError(
                forKey: .attribute,
                in: c,
                debugDescription: "Channel needs an attribute name"
            )
        }
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(attribute, forKey: .attribute)
        try c.encode(kind, forKey: .kind)
        try c.encode(resolution, forKey: .resolution)
        try c.encode(fadeable, forKey: .fadeable)
        try c.encode(defaultValue, forKey: .defaultValue)
        try c.encode(gap, forKey: .gap)
        try c.encodeIfPresent(sourceName, forKey: .sourceName)
        if !capabilities.isEmpty { try c.encode(capabilities, forKey: .capabilities) }
        try c.encodeIfPresent(wheel, forKey: .wheel)
        try c.encodeIfPresent(physicalFrom, forKey: .physicalFrom)
        try c.encodeIfPresent(physicalTo, forKey: .physicalTo)
        try c.encodeIfPresent(highlight, forKey: .highlight)
        if invert { try c.encode(true, forKey: .invert) }
    }
}

/// One slot range on a channel, in DMX counts (0...255 or 0...65535). Cues do not store these.
public struct CapabilityRange: Codable, Equatable {
    public var name: String
    public var dmxFrom: Int
    public var dmxTo: Int
    public var physicalFrom: Double?
    public var physicalTo: Double?
    public var wheelSlot: String?
    /// gobo, goboShake, wheelSpin, strobe, color, open, or another label.
    public var kind: String
    /// Approximate sRGB color for a color-wheel slot, RRGGBB.
    public var colorHex: String?
    /// Built-in gobo id, or a user image id.
    public var goboID: String?

    public init(
        name: String,
        dmxFrom: Int,
        dmxTo: Int,
        physicalFrom: Double? = nil,
        physicalTo: Double? = nil,
        wheelSlot: String? = nil,
        kind: String = "range",
        colorHex: String? = nil,
        goboID: String? = nil
    ) {
        self.name = name
        self.dmxFrom = dmxFrom
        self.dmxTo = dmxTo
        self.physicalFrom = physicalFrom
        self.physicalTo = physicalTo
        self.wheelSlot = wheelSlot
        self.kind = kind
        self.colorHex = colorHex
        self.goboID = goboID
    }

    private enum CodingKeys: String, CodingKey {
        case name, dmxFrom, dmxTo, physicalFrom, physicalTo, wheelSlot, kind, colorHex, goboID
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        name = try c.decodeIfPresent(String.self, forKey: .name) ?? "Range"
        dmxFrom = try c.decodeIfPresent(Int.self, forKey: .dmxFrom) ?? 0
        dmxTo = try c.decodeIfPresent(Int.self, forKey: .dmxTo) ?? dmxFrom
        physicalFrom = try c.decodeIfPresent(Double.self, forKey: .physicalFrom)
        physicalTo = try c.decodeIfPresent(Double.self, forKey: .physicalTo)
        wheelSlot = try c.decodeIfPresent(String.self, forKey: .wheelSlot)
        kind = try c.decodeIfPresent(String.self, forKey: .kind) ?? "range"
        colorHex = try c.decodeIfPresent(String.self, forKey: .colorHex)
        goboID = try c.decodeIfPresent(String.self, forKey: .goboID)
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(name, forKey: .name)
        try c.encode(dmxFrom, forKey: .dmxFrom)
        try c.encode(dmxTo, forKey: .dmxTo)
        try c.encodeIfPresent(physicalFrom, forKey: .physicalFrom)
        try c.encodeIfPresent(physicalTo, forKey: .physicalTo)
        try c.encodeIfPresent(wheelSlot, forKey: .wheelSlot)
        if kind != "range" { try c.encode(kind, forKey: .kind) }
        try c.encodeIfPresent(colorHex, forKey: .colorHex)
        try c.encodeIfPresent(goboID, forKey: .goboID)
    }
}

public struct WheelSlot: Codable, Equatable {
    public var name: String
    public var color: String?
    /// Gobo or thumbnail file inside the GDTF zip, such as `wheels/gobo1.png`.
    public var mediaFile: String?

    public init(name: String, color: String? = nil, mediaFile: String? = nil) {
        self.name = name
        self.color = color
        self.mediaFile = mediaFile
    }
}

public struct FixtureWheel: Codable, Equatable {
    public var name: String
    public var slots: [WheelSlot]

    public init(name: String, slots: [WheelSlot]) {
        self.name = name
        self.slots = slots
    }
}

/// Mechanical facts from GDTF or OFL. Lengths are millimetres, weight is kilograms.
public struct PhysicalData: Codable, Equatable {
    public var widthMM: Double?
    public var heightMM: Double?
    public var depthMM: Double?
    public var weightKG: Double?
    public var powerW: Double?
    public var colorTemperature: Double?
    public var beamAngleMin: Double?
    public var beamAngleMax: Double?
    public var panMax: Double?
    public var tiltMax: Double?

    public init(
        widthMM: Double? = nil,
        heightMM: Double? = nil,
        depthMM: Double? = nil,
        weightKG: Double? = nil,
        powerW: Double? = nil,
        colorTemperature: Double? = nil,
        beamAngleMin: Double? = nil,
        beamAngleMax: Double? = nil,
        panMax: Double? = nil,
        tiltMax: Double? = nil
    ) {
        self.widthMM = widthMM
        self.heightMM = heightMM
        self.depthMM = depthMM
        self.weightKG = weightKG
        self.powerW = powerW
        self.colorTemperature = colorTemperature
        self.beamAngleMin = beamAngleMin
        self.beamAngleMax = beamAngleMax
        self.panMax = panMax
        self.tiltMax = tiltMax
    }
}

public struct BeamCell: Codable, Equatable, Identifiable {
    public var id: String
    public var column: Int
    public var row: Int
    /// 0...1 across the fixture, from stage left.
    public var x: Double
    /// 0...1, from upstage.
    public var y: Double
    public var rotation: Double
    /// circle, square, or rect.
    public var shape: String
    public var dimmer: String?
    public var red: String?
    public var green: String?
    public var blue: String?
    public var pan: String?
    public var tilt: String?

    public init(
        id: String,
        column: Int,
        row: Int,
        x: Double,
        y: Double,
        rotation: Double = 0,
        shape: String = "circle",
        dimmer: String? = nil,
        red: String? = nil,
        green: String? = nil,
        blue: String? = nil,
        pan: String? = nil,
        tilt: String? = nil
    ) {
        self.id = id
        self.column = column
        self.row = row
        self.x = x
        self.y = y
        self.rotation = rotation
        self.shape = shape
        self.dimmer = dimmer
        self.red = red
        self.green = green
        self.blue = blue
        self.pan = pan
        self.tilt = tilt
    }
}

public struct BeamLayout: Codable, Equatable {
    public var columns: Int
    public var rows: Int
    public var cells: [BeamCell]

    public init(columns: Int, rows: Int, cells: [BeamCell]) {
        self.columns = columns
        self.rows = rows
        self.cells = cells
    }

    /// Even grid. More than one cell gets its own dimmer and RGB attribute names.
    public static func grid(columns: Int, rows: Int, shape: String = "circle") -> BeamLayout {
        let columns = max(1, columns)
        let rows = max(1, rows)
        let many = columns * rows > 1
        var cells: [BeamCell] = []
        var number = 1
        for row in 0..<rows {
            for column in 0..<columns {
                let x = columns == 1 ? 0.5 : Double(column) / Double(columns - 1)
                let y = rows == 1 ? 0.5 : Double(row) / Double(rows - 1)
                cells.append(BeamCell(
                    id: "beam-\(number)",
                    column: column,
                    row: row,
                    x: x,
                    y: y,
                    shape: shape,
                    dimmer: many ? "dimmer-\(number)" : nil,
                    red: many ? "red-\(number)" : nil,
                    green: many ? "green-\(number)" : nil,
                    blue: many ? "blue-\(number)" : nil
                ))
                number += 1
            }
        }
        return BeamLayout(columns: columns, rows: rows, cells: cells)
    }
}

public struct FixtureMode: Codable, Equatable {
    public var id: String
    public var name: String
    public var channels: [ChannelDef]
    public var physical: PhysicalData?
    /// Beams or cells. Nil means one beam using the fixture-level attributes.
    public var beams: BeamLayout?

    public init(id: String, name: String? = nil, channels: [ChannelDef], physical: PhysicalData? = nil, beams: BeamLayout? = nil) {
        self.id = id
        self.name = name ?? id
        self.channels = channels
        self.physical = physical
        self.beams = beams
    }

    private enum CodingKeys: String, CodingKey {
        case id, name, channels, physical, beams
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        name = try c.decodeIfPresent(String.self, forKey: .name) ?? id
        channels = try c.decodeIfPresent([ChannelDef].self, forKey: .channels) ?? []
        physical = try c.decodeIfPresent(PhysicalData.self, forKey: .physical)
        beams = try c.decodeIfPresent(BeamLayout.self, forKey: .beams)
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(name, forKey: .name)
        try c.encode(channels, forKey: .channels)
        try c.encodeIfPresent(physical, forKey: .physical)
        try c.encodeIfPresent(beams, forKey: .beams)
    }
}

public enum ProfileOrigin: String, Codable, Equatable {
    /// Shipped with the app. Read-only.
    case builtin
    /// Brought in from a file. Read-only.
    case imported
    /// Written in the editor, or a custom copy of a read-only profile.
    case custom
}

public struct FixtureType: Codable, Equatable {
    public var id: String
    public var name: String
    /// Product model. `name` stays the label a cue list shows; they are often the same.
    public var model: String?
    public var manufacturer: String?
    public var modes: [FixtureMode]
    public var wheels: [FixtureWheel]
    public var physical: PhysicalData?
    /// Built-in and imported profiles cannot be edited. A custom copy can.
    public var origin: ProfileOrigin
    /// Profile this one was copied from, when it is a custom copy.
    public var sourceID: String?
    /// Name of that source, kept so the link still reads if the source is a template rather than a show type.
    public var sourceName: String?
    /// Original GDTF zip contents. Export writes this back, so geometry, wheels, and channel sets survive a round trip.
    public var gdtfPackage: GDTFPackage?

    public init(
        id: String,
        name: String,
        manufacturer: String? = nil,
        modes: [FixtureMode],
        model: String? = nil,
        wheels: [FixtureWheel] = [],
        physical: PhysicalData? = nil,
        origin: ProfileOrigin = .custom,
        sourceID: String? = nil,
        sourceName: String? = nil,
        gdtfPackage: GDTFPackage? = nil
    ) {
        self.id = id
        self.name = name
        self.model = model ?? name
        self.manufacturer = manufacturer
        self.modes = modes
        self.wheels = wheels
        self.physical = physical
        self.origin = origin
        self.sourceID = sourceID
        self.sourceName = sourceName
        self.gdtfPackage = gdtfPackage
    }

    private enum CodingKeys: String, CodingKey {
        case id, name, model, manufacturer, modes, wheels, physical, origin, sourceID, sourceName, gdtfPackage
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        name = try c.decodeIfPresent(String.self, forKey: .name) ?? id
        model = try c.decodeIfPresent(String.self, forKey: .model) ?? name
        manufacturer = try c.decodeIfPresent(String.self, forKey: .manufacturer)
        modes = try c.decodeIfPresent([FixtureMode].self, forKey: .modes) ?? []
        wheels = try c.decodeIfPresent([FixtureWheel].self, forKey: .wheels) ?? []
        physical = try c.decodeIfPresent(PhysicalData.self, forKey: .physical)
        origin = try c.decodeIfPresent(ProfileOrigin.self, forKey: .origin) ?? .custom
        sourceID = try c.decodeIfPresent(String.self, forKey: .sourceID)
        sourceName = try c.decodeIfPresent(String.self, forKey: .sourceName)
        gdtfPackage = try c.decodeIfPresent(GDTFPackage.self, forKey: .gdtfPackage)
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(name, forKey: .name)
        try c.encodeIfPresent(model, forKey: .model)
        try c.encodeIfPresent(manufacturer, forKey: .manufacturer)
        try c.encode(modes, forKey: .modes)
        if !wheels.isEmpty { try c.encode(wheels, forKey: .wheels) }
        try c.encodeIfPresent(physical, forKey: .physical)
        if origin != .custom { try c.encode(origin, forKey: .origin) }
        try c.encodeIfPresent(sourceID, forKey: .sourceID)
        try c.encodeIfPresent(sourceName, forKey: .sourceName)
        try c.encodeIfPresent(gdtfPackage, forKey: .gdtfPackage)
    }
}

/// description.xml plus the resource files from a GDTF zip (DIN SPEC 15800 / GDTF 1.2).
public struct GDTFPackage: Codable, Equatable {
    public var descriptionXML: String
    public var files: [GDTFFile]

    public init(descriptionXML: String, files: [GDTFFile]) {
        self.descriptionXML = descriptionXML
        self.files = files
    }

    public func file(_ name: String) -> Data? {
        files.first { $0.name == name }?.data
    }
}

public struct GDTFFile: Codable, Equatable {
    public var name: String
    public var data: Data

    public init(name: String, data: Data) {
        self.name = name
        self.data = data
    }
}

public struct Fixture: Codable, Equatable {
    public var id: String
    public var name: String
    public var typeID: String
    public var modeID: String
    /// DMX universe, 1-based. sACN uses this number directly.
    public var universe: Int
    /// DMX start address, 1-based.
    public var address: Int
    public var neverMoveInBlack: Bool
    /// Horizontal stage position, 0...1 from stage left. Nil lets the console lay the fixture out in patch order.
    public var stageX: Double?
    /// Vertical stage position, 0...1 from upstage to downstage.
    public var stageY: Double?
    /// Yaw in degrees from an MVR matrix. The 3D stage uses this as the hang direction: 0 faces downstage.
    public var rotation: Double?
    /// Height in millimetres from an MVR matrix.
    public var heightMM: Double?
    public var mvrUUID: String?
    public var layerID: String?
    /// Address as written in the MVR file. The console address may differ when the file would overlap.
    public var mvrAddress: Int?
    /// What this unit is for on the plot, such as "front wash".
    public var purpose: String?
    /// Venue position in millimetres. When set, this is the position the plot, stage, and MVR share.
    public var xMM: Double?
    public var yMM: Double?
    public var zMM: Double?
    /// Degrees, tilting the fixture around stage left-right.
    public var pitch: Double?
    /// Degrees, rolling the fixture around upstage-downstage.
    public var roll: Double?
    /// Per-beam venue positions. Empty means each cell is derived from the fixture pose.
    public var beams: [BeamPose]
    /// A disabled fixture stays patched and sends zeros.
    public var disabled: Bool
    /// This fixture may sit on addresses already used by another fixture that also opts in.
    public var sharedAddress: Bool
    /// Intensity ignores the grand master. Blackout still reaches it.
    public var ignoreGrandMaster: Bool
    /// Pixel grid recorded at patch time.
    public var pixelsWide: Int?
    public var pixelsHigh: Int?
    /// Parked in the storage strip. Hidden on the plot, still patched. A missing key on an old show stays false, except a fixture whose layer is "storage", which was the previous way to park one.
    public var inStorage: Bool
    /// Operator fixture number. Zero means "use patch order" so older shows keep their command-line numbers.
    public var number: Int
    /// Stands on the deck with the home beam pointing up. False hangs from the truss, beam pointing down.
    public var floorMount: Bool

    /// True when this fixture is parked off the plot. Old shows used layer id "storage" before `inStorage` existed.
    public var isParked: Bool { inStorage || layerID == "storage" }

    public init(
        id: String,
        name: String? = nil,
        typeID: String,
        modeID: String,
        universe: Int,
        address: Int,
        neverMoveInBlack: Bool = false,
        stageX: Double? = nil,
        stageY: Double? = nil,
        rotation: Double? = nil,
        heightMM: Double? = nil,
        mvrUUID: String? = nil,
        layerID: String? = nil,
        mvrAddress: Int? = nil,
        purpose: String? = nil,
        xMM: Double? = nil,
        yMM: Double? = nil,
        zMM: Double? = nil,
        pitch: Double? = nil,
        roll: Double? = nil,
        beams: [BeamPose] = [],
        disabled: Bool = false,
        sharedAddress: Bool = false,
        ignoreGrandMaster: Bool = false,
        pixelsWide: Int? = nil,
        pixelsHigh: Int? = nil,
        inStorage: Bool = false,
        number: Int = 0,
        floorMount: Bool = false
    ) {
        self.id = id
        self.name = name ?? id
        self.typeID = typeID
        self.modeID = modeID
        self.universe = universe
        self.address = address
        self.neverMoveInBlack = neverMoveInBlack
        self.stageX = stageX
        self.stageY = stageY
        self.rotation = rotation
        self.heightMM = heightMM
        self.mvrUUID = mvrUUID
        self.layerID = layerID
        self.mvrAddress = mvrAddress
        self.purpose = purpose
        self.xMM = xMM
        self.yMM = yMM
        self.zMM = zMM
        self.pitch = pitch
        self.roll = roll
        self.beams = beams
        self.disabled = disabled
        self.sharedAddress = sharedAddress
        self.ignoreGrandMaster = ignoreGrandMaster
        self.pixelsWide = pixelsWide
        self.pixelsHigh = pixelsHigh
        self.inStorage = inStorage
        self.number = number
        self.floorMount = floorMount
    }

    private enum CodingKeys: String, CodingKey {
        case id, name, universe, address, neverMoveInBlack, stageX, stageY
        case rotation, heightMM, mvrUUID, layerID, mvrAddress, purpose
        case xMM, yMM, zMM, pitch, roll, beams
        case disabled, sharedAddress, ignoreGrandMaster, pixelsWide, pixelsHigh
        case inStorage, number, floorMount
        case typeID = "type"
        case modeID = "mode"
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        name = try c.decodeIfPresent(String.self, forKey: .name) ?? id
        typeID = try c.decode(String.self, forKey: .typeID)
        modeID = try c.decode(String.self, forKey: .modeID)
        universe = try c.decode(Int.self, forKey: .universe)
        address = try c.decode(Int.self, forKey: .address)
        neverMoveInBlack = try c.decodeIfPresent(Bool.self, forKey: .neverMoveInBlack) ?? false
        stageX = try c.decodeIfPresent(Double.self, forKey: .stageX)
        stageY = try c.decodeIfPresent(Double.self, forKey: .stageY)
        rotation = try c.decodeIfPresent(Double.self, forKey: .rotation)
        heightMM = try c.decodeIfPresent(Double.self, forKey: .heightMM)
        mvrUUID = try c.decodeIfPresent(String.self, forKey: .mvrUUID)
        layerID = try c.decodeIfPresent(String.self, forKey: .layerID)
        mvrAddress = try c.decodeIfPresent(Int.self, forKey: .mvrAddress)
        purpose = try c.decodeIfPresent(String.self, forKey: .purpose)
        xMM = try c.decodeIfPresent(Double.self, forKey: .xMM)
        yMM = try c.decodeIfPresent(Double.self, forKey: .yMM)
        zMM = try c.decodeIfPresent(Double.self, forKey: .zMM)
        pitch = try c.decodeIfPresent(Double.self, forKey: .pitch)
        roll = try c.decodeIfPresent(Double.self, forKey: .roll)
        beams = try c.decodeIfPresent([BeamPose].self, forKey: .beams) ?? []
        disabled = try c.decodeIfPresent(Bool.self, forKey: .disabled) ?? false
        sharedAddress = try c.decodeIfPresent(Bool.self, forKey: .sharedAddress) ?? false
        ignoreGrandMaster = try c.decodeIfPresent(Bool.self, forKey: .ignoreGrandMaster) ?? false
        pixelsWide = try c.decodeIfPresent(Int.self, forKey: .pixelsWide)
        pixelsHigh = try c.decodeIfPresent(Int.self, forKey: .pixelsHigh)
        if c.contains(.inStorage) {
            inStorage = try c.decode(Bool.self, forKey: .inStorage)
        } else {
            inStorage = layerID == "storage"
        }
        number = try c.decodeIfPresent(Int.self, forKey: .number) ?? 0
        floorMount = try c.decodeIfPresent(Bool.self, forKey: .floorMount) ?? false
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(name, forKey: .name)
        try c.encode(typeID, forKey: .typeID)
        try c.encode(modeID, forKey: .modeID)
        try c.encode(universe, forKey: .universe)
        try c.encode(address, forKey: .address)
        try c.encode(neverMoveInBlack, forKey: .neverMoveInBlack)
        try c.encodeIfPresent(stageX, forKey: .stageX)
        try c.encodeIfPresent(stageY, forKey: .stageY)
        try c.encodeIfPresent(rotation, forKey: .rotation)
        try c.encodeIfPresent(heightMM, forKey: .heightMM)
        try c.encodeIfPresent(mvrUUID, forKey: .mvrUUID)
        try c.encodeIfPresent(layerID, forKey: .layerID)
        try c.encodeIfPresent(mvrAddress, forKey: .mvrAddress)
        try c.encodeIfPresent(purpose, forKey: .purpose)
        try c.encodeIfPresent(xMM, forKey: .xMM)
        try c.encodeIfPresent(yMM, forKey: .yMM)
        try c.encodeIfPresent(zMM, forKey: .zMM)
        try c.encodeIfPresent(pitch, forKey: .pitch)
        try c.encodeIfPresent(roll, forKey: .roll)
        if !beams.isEmpty { try c.encode(beams, forKey: .beams) }
        if disabled { try c.encode(disabled, forKey: .disabled) }
        if sharedAddress { try c.encode(sharedAddress, forKey: .sharedAddress) }
        if ignoreGrandMaster { try c.encode(ignoreGrandMaster, forKey: .ignoreGrandMaster) }
        try c.encodeIfPresent(pixelsWide, forKey: .pixelsWide)
        try c.encodeIfPresent(pixelsHigh, forKey: .pixelsHigh)
        if inStorage { try c.encode(true, forKey: .inStorage) }
        if number != 0 { try c.encode(number, forKey: .number) }
        if floorMount { try c.encode(true, forKey: .floorMount) }
    }
}

/// A stored cue cell. JSON accepts a bare number, the string "release", or an object.
public struct CueCell: Codable, Equatable {
    public var release: Bool
    public var value: Double
    public var fade: Double?
    public var downFade: Double?
    public var delay: Double?

    public init(value: Double, fade: Double? = nil, downFade: Double? = nil, delay: Double? = nil) {
        self.release = false
        self.value = value
        self.fade = fade
        self.downFade = downFade
        self.delay = delay
    }

    public static func release(fade: Double? = nil, delay: Double? = nil) -> CueCell {
        CueCell(release: true, value: 0, fade: fade, downFade: nil, delay: delay)
    }

    private init(release: Bool, value: Double, fade: Double?, downFade: Double?, delay: Double?) {
        self.release = release
        self.value = value
        self.fade = fade
        self.downFade = downFade
        self.delay = delay
    }

    private struct Object: Codable {
        var value: Double?
        var release: Bool?
        var fade: Double?
        var downFade: Double?
        var delay: Double?
    }

    public init(from decoder: Decoder) throws {
        let single = try decoder.singleValueContainer()
        if single.decodeNil() {
            self = .release()
            return
        }
        if let number = try? single.decode(Double.self) {
            self.init(value: number)
            return
        }
        if let text = try? single.decode(String.self) {
            guard text.lowercased() == "release" else {
                throw DecodingError.dataCorruptedError(
                    in: single,
                    debugDescription: "Cue value \"\(text)\" is not a number or \"release\""
                )
            }
            self = .release()
            return
        }
        let object = try single.decode(Object.self)
        if object.release == true {
            self = .release(fade: object.fade ?? object.downFade, delay: object.delay)
            return
        }
        guard let value = object.value else {
            throw DecodingError.dataCorruptedError(
                in: single,
                debugDescription: "Cue value object needs \"value\" or \"release\": true"
            )
        }
        self.init(value: value, fade: object.fade, downFade: object.downFade, delay: object.delay)
    }

    public func encode(to encoder: Encoder) throws {
        var single = encoder.singleValueContainer()
        if release && fade == nil && delay == nil {
            try single.encode("release")
            return
        }
        if !release && fade == nil && downFade == nil && delay == nil {
            try single.encode(value)
            return
        }
        try single.encode(Object(value: release ? nil : value, release: release ? true : nil, fade: fade, downFade: downFade, delay: delay))
    }

    var overridesTiming: Bool {
        fade != nil || downFade != nil || delay != nil
    }
}

public struct GroupGrid: Codable, Equatable {
    public var columns: Int
    public var rows: Int

    public init(columns: Int, rows: Int) {
        self.columns = max(1, columns)
        self.rows = max(1, rows)
    }
}

public struct Group: Codable, Equatable, Identifiable {
    public var id: String
    public var name: String
    /// RRGGBB. Used by the desk buttons.
    public var color: String
    /// Member order. The first fixture is index 0 for fans and effects.
    public var fixtureIDs: [String]
    /// Other groups included in order after this group's own fixtures.
    public var childGroupIDs: [String]
    /// When set, members are also addressed as a row-major matrix.
    public var grid: GroupGrid?
    /// Scales the intensity of this group's fixtures. 1 leaves them alone.
    public var master: Double

    public init(
        id: String,
        name: String? = nil,
        fixtureIDs: [String],
        color: String = "66aaee",
        childGroupIDs: [String] = [],
        grid: GroupGrid? = nil,
        master: Double = 1
    ) {
        self.id = id
        self.name = name ?? id
        self.color = color
        self.fixtureIDs = fixtureIDs
        self.childGroupIDs = childGroupIDs
        self.grid = grid
        self.master = min(1, max(0, master))
    }

    private enum CodingKeys: String, CodingKey {
        case id, name, color, grid
        case fixtureIDs = "fixtures"
        case childGroupIDs = "children"
        case master
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        name = try c.decodeIfPresent(String.self, forKey: .name) ?? id
        color = try c.decodeIfPresent(String.self, forKey: .color) ?? "66aaee"
        fixtureIDs = try c.decodeIfPresent([String].self, forKey: .fixtureIDs) ?? []
        childGroupIDs = try c.decodeIfPresent([String].self, forKey: .childGroupIDs) ?? []
        grid = try c.decodeIfPresent(GroupGrid.self, forKey: .grid)
        master = try c.decodeIfPresent(Double.self, forKey: .master) ?? 1
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(name, forKey: .name)
        try c.encode(color, forKey: .color)
        try c.encode(fixtureIDs, forKey: .fixtureIDs)
        if !childGroupIDs.isEmpty { try c.encode(childGroupIDs, forKey: .childGroupIDs) }
        try c.encodeIfPresent(grid, forKey: .grid)
        if master != 1 { try c.encode(master, forKey: .master) }
    }
}

public struct Preset: Codable, Equatable {
    public var id: String
    public var name: String
    public var groupValues: [String: [String: CueCell]]
    public var fixtureValues: [String: [String: CueCell]]
    public var effects: [CueEffect]
    /// Recalling one preset in the group releases the others.
    public var exclusiveGroup: String?
    /// A live preset sits above cues and under the programmer.
    public var live: Bool
    /// Folder path in the preset sidebar, such as "Song/Way Maker".
    public var folder: String?

    public init(
        id: String,
        name: String? = nil,
        groupValues: [String: [String: CueCell]] = [:],
        fixtureValues: [String: [String: CueCell]] = [:],
        effects: [CueEffect] = [],
        exclusiveGroup: String? = nil,
        live: Bool = false,
        folder: String? = nil
    ) {
        self.id = id
        self.name = name ?? id
        self.groupValues = groupValues
        self.fixtureValues = fixtureValues
        self.effects = effects
        self.exclusiveGroup = exclusiveGroup
        self.live = live
        self.folder = folder
    }

    private enum CodingKeys: String, CodingKey {
        case id, name, groupValues, fixtureValues, effects, exclusiveGroup, live, folder
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        name = try c.decodeIfPresent(String.self, forKey: .name) ?? id
        groupValues = try c.decodeIfPresent([String: [String: CueCell]].self, forKey: .groupValues) ?? [:]
        fixtureValues = try c.decodeIfPresent([String: [String: CueCell]].self, forKey: .fixtureValues) ?? [:]
        effects = try c.decodeIfPresent([CueEffect].self, forKey: .effects) ?? []
        exclusiveGroup = try c.decodeIfPresent(String.self, forKey: .exclusiveGroup)
        live = try c.decodeIfPresent(Bool.self, forKey: .live) ?? false
        folder = try c.decodeIfPresent(String.self, forKey: .folder)
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(name, forKey: .name)
        try c.encode(groupValues, forKey: .groupValues)
        try c.encode(fixtureValues, forKey: .fixtureValues)
        if !effects.isEmpty { try c.encode(effects, forKey: .effects) }
        try c.encodeIfPresent(exclusiveGroup, forKey: .exclusiveGroup)
        if live { try c.encode(live, forKey: .live) }
        try c.encodeIfPresent(folder, forKey: .folder)
    }
}

public enum LinkWhen: String, Codable, Equatable, CaseIterable {
    /// Run the link when the cue or playback is activated.
    case activate
    /// Run the link when the cue is left, or the playback is released.
    case release
}

public enum LinkVerb: String, Codable, Equatable, CaseIterable {
    /// Assert the target cue, or turn the target playback on at its current cue.
    case activate
    case toggle
    case release
    case go
    case back
    /// Jump to `cueNumber` (1-based), or to `cueID` when that is set.
    case goto
    /// Set the target playback's fader to `level`.
    case fader
}

/// One macro step owned by a cue or a playback.
///
/// Activating the owner runs `when == .activate` steps. Releasing it runs
/// `when == .release` steps. A step does not run again if its target is already
/// in the chain that triggered the owner, so A → B → A stops instead of looping.
public struct LinkedAction: Codable, Equatable, Identifiable {
    public var id: String
    public var when: LinkWhen
    /// Playback that receives the verb. Optional when `cueID` belongs to exactly one playback.
    public var playbackID: String?
    /// Cue to activate, toggle, release, or go to. Nil means the playback as a whole.
    public var cueID: String?
    public var verb: LinkVerb
    /// 1-based. Used by `goto` when `cueID` is nil.
    public var cueNumber: Int?
    /// Fader level, 0...1. Used by `fader`.
    public var level: Double?
    /// Seconds after the owner fires. Zero runs in the same engine call.
    public var delay: Double

    public init(
        id: String,
        when: LinkWhen = .activate,
        playbackID: String? = nil,
        cueID: String? = nil,
        verb: LinkVerb,
        cueNumber: Int? = nil,
        level: Double? = nil,
        delay: Double = 0
    ) {
        self.id = id
        self.when = when
        self.playbackID = playbackID
        self.cueID = cueID
        self.verb = verb
        self.cueNumber = cueNumber
        self.level = level
        self.delay = delay
    }

    private enum CodingKeys: String, CodingKey {
        case id, when, playbackID, cueID, verb, cueNumber, level, delay
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let verb = try c.decode(LinkVerb.self, forKey: .verb)
        let playbackID = try c.decodeIfPresent(String.self, forKey: .playbackID)
        let cueID = try c.decodeIfPresent(String.self, forKey: .cueID)
        id = try c.decodeIfPresent(String.self, forKey: .id) ?? "\(verb.rawValue)-\(playbackID ?? cueID ?? "link")"
        when = try c.decodeIfPresent(LinkWhen.self, forKey: .when) ?? .activate
        self.playbackID = playbackID
        self.cueID = cueID
        self.verb = verb
        cueNumber = try c.decodeIfPresent(Int.self, forKey: .cueNumber)
        level = try c.decodeIfPresent(Double.self, forKey: .level)
        delay = try c.decodeIfPresent(Double.self, forKey: .delay) ?? 0
    }
}

public enum CueEffectKind: String, Codable, Equatable, CaseIterable {
    case colorRainbow, colorChase, colorAlternate, colorFade
    case dimmerSine, dimmerPulse, dimmerRandom, dimmerChase, dimmerStrobe
    case moveCircle, moveFigure8, movePanSweep, moveTiltSweep, moveBallyhoo
    /// Dimmer band moving along an angle through venue space.
    case linearSweep
    /// Dimmer ripple expanding from a point in venue space.
    case radialRipple
    /// Color gradient projected along an angle.
    case gradientMap
    /// Picture projected onto the plan of the selection.
    case imageMap
    /// Ripple using distance through the room, including height.
    case sphericalRipple
    /// Wave that travels around an axis.
    case clockSweep
    /// Wave that travels around an axis and outward at the same time.
    case spiralSweep

    public var usesVenue: Bool {
        switch self {
        case .linearSweep, .radialRipple, .gradientMap, .imageMap, .sphericalRipple, .clockSweep, .spiralSweep:
            return true
        default:
            return false
        }
    }
}

/// Which attributes a spatial effect writes. Nil on the effect means the kind's usual choice.
public enum SpatialTarget: String, Codable, Equatable, CaseIterable {
    case dimmer, color, position
}

/// An effect stored on a cue or preset. It references fixture attributes, the same way a cue value does.
public struct CueEffect: Codable, Equatable, Identifiable {
    public var id: String
    public var kind: CueEffectKind
    public var speedHz: Double
    /// When greater than zero, speed is BPM / 60.
    public var bpm: Double
    public var size: Double
    /// 0...1 cycle offset.
    public var phase: Double
    /// Extra phase added for each selected fixture, in cycles.
    public var fan: Double
    /// Empty means every patched fixture.
    public var fixtureIDs: [String]
    /// Empty means every beam. Otherwise only these beam ids.
    public var beamIDs: [String]
    /// Hex RRGGBB colors for color effects.
    public var colors: [String]
    /// Groups whose ordered members receive this effect, before any loose fixture ids.
    public var groupIDs: [String]
    /// 1 runs the order forward. Negative runs it backward.
    public var direction: Int
    /// 2 mirrors the phase from the ends. 1 leaves the order linear.
    public var wings: Int
    /// Repeat the phase pattern this many times across the selection.
    public var blocks: Int
    /// Fixtures that share one phase step.
    public var grouping: Int
    /// Degrees. 0 sweeps stage left to right. 90 sweeps upstage to downstage.
    public var angle: Double
    /// Degrees above the floor. 0 stays in the plan. 90 runs from the floor up to the truss. For a clock or spiral this tilts the axis, and 90 is straight up.
    public var elevation: Double
    /// For a sweep, the bright fraction of the selection. For a map, how much of the axis one copy covers.
    public var width: Double
    /// Nil keeps the kind's usual output: dimmer for waves, color for maps.
    public var spatialTarget: SpatialTarget?
    /// Ripple origin in millimetres. Nil uses the center of the selection.
    public var originXMM: Double?
    public var originYMM: Double?
    public var originZMM: Double?
    /// Columns in `colors` when the effect is an image map. Rows follow from the color count.
    public var imageColumns: Int

    public init(
        id: String,
        kind: CueEffectKind,
        speedHz: Double = 0.5,
        bpm: Double = 0,
        size: Double = 1,
        phase: Double = 0,
        fan: Double = 0,
        fixtureIDs: [String] = [],
        beamIDs: [String] = [],
        colors: [String] = [],
        groupIDs: [String] = [],
        direction: Int = 1,
        wings: Int = 1,
        blocks: Int = 1,
        grouping: Int = 1,
        angle: Double = 0,
        elevation: Double = 0,
        width: Double = 0.25,
        spatialTarget: SpatialTarget? = nil,
        originXMM: Double? = nil,
        originYMM: Double? = nil,
        originZMM: Double? = nil,
        imageColumns: Int = 0
    ) {
        self.id = id
        self.kind = kind
        self.speedHz = speedHz
        self.bpm = bpm
        self.size = size
        self.phase = phase
        self.fan = fan
        self.fixtureIDs = fixtureIDs
        self.beamIDs = beamIDs
        self.colors = colors
        self.groupIDs = groupIDs
        self.direction = direction
        self.wings = wings
        self.blocks = blocks
        self.grouping = grouping
        self.angle = angle
        self.elevation = elevation
        self.width = width
        self.spatialTarget = spatialTarget
        self.originXMM = originXMM
        self.originYMM = originYMM
        self.originZMM = originZMM
        self.imageColumns = imageColumns
    }

    private enum CodingKeys: String, CodingKey {
        case id, kind, speedHz, bpm, size, phase, fan, fixtureIDs, beamIDs, colors
        case groupIDs, direction, wings, blocks, grouping
        case angle, elevation, width, spatialTarget, originXMM, originYMM, originZMM, imageColumns
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        kind = try c.decode(CueEffectKind.self, forKey: .kind)
        speedHz = try c.decodeIfPresent(Double.self, forKey: .speedHz) ?? 0.5
        bpm = try c.decodeIfPresent(Double.self, forKey: .bpm) ?? 0
        size = try c.decodeIfPresent(Double.self, forKey: .size) ?? 1
        phase = try c.decodeIfPresent(Double.self, forKey: .phase) ?? 0
        fan = try c.decodeIfPresent(Double.self, forKey: .fan) ?? 0
        fixtureIDs = try c.decodeIfPresent([String].self, forKey: .fixtureIDs) ?? []
        beamIDs = try c.decodeIfPresent([String].self, forKey: .beamIDs) ?? []
        colors = try c.decodeIfPresent([String].self, forKey: .colors) ?? []
        groupIDs = try c.decodeIfPresent([String].self, forKey: .groupIDs) ?? []
        direction = try c.decodeIfPresent(Int.self, forKey: .direction) ?? 1
        wings = try c.decodeIfPresent(Int.self, forKey: .wings) ?? 1
        blocks = try c.decodeIfPresent(Int.self, forKey: .blocks) ?? 1
        grouping = try c.decodeIfPresent(Int.self, forKey: .grouping) ?? 1
        angle = try c.decodeIfPresent(Double.self, forKey: .angle) ?? 0
        elevation = try c.decodeIfPresent(Double.self, forKey: .elevation) ?? 0
        width = try c.decodeIfPresent(Double.self, forKey: .width) ?? 0.25
        spatialTarget = try c.decodeIfPresent(SpatialTarget.self, forKey: .spatialTarget)
        originXMM = try c.decodeIfPresent(Double.self, forKey: .originXMM)
        originYMM = try c.decodeIfPresent(Double.self, forKey: .originYMM)
        originZMM = try c.decodeIfPresent(Double.self, forKey: .originZMM)
        imageColumns = try c.decodeIfPresent(Int.self, forKey: .imageColumns) ?? 0
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(kind, forKey: .kind)
        try c.encode(speedHz, forKey: .speedHz)
        try c.encode(bpm, forKey: .bpm)
        try c.encode(size, forKey: .size)
        try c.encode(phase, forKey: .phase)
        try c.encode(fan, forKey: .fan)
        if !fixtureIDs.isEmpty { try c.encode(fixtureIDs, forKey: .fixtureIDs) }
        if !beamIDs.isEmpty { try c.encode(beamIDs, forKey: .beamIDs) }
        if !colors.isEmpty { try c.encode(colors, forKey: .colors) }
        if !groupIDs.isEmpty { try c.encode(groupIDs, forKey: .groupIDs) }
        if direction != 1 { try c.encode(direction, forKey: .direction) }
        if wings != 1 { try c.encode(wings, forKey: .wings) }
        if blocks != 1 { try c.encode(blocks, forKey: .blocks) }
        if grouping != 1 { try c.encode(grouping, forKey: .grouping) }
        if angle != 0 { try c.encode(angle, forKey: .angle) }
        if elevation != 0 { try c.encode(elevation, forKey: .elevation) }
        if width != 0.25 { try c.encode(width, forKey: .width) }
        try c.encodeIfPresent(spatialTarget, forKey: .spatialTarget)
        try c.encodeIfPresent(originXMM, forKey: .originXMM)
        try c.encodeIfPresent(originYMM, forKey: .originYMM)
        try c.encodeIfPresent(originZMM, forKey: .originZMM)
        if imageColumns != 0 { try c.encode(imageColumns, forKey: .imageColumns) }
    }

    public var hertz: Double {
        bpm > 0 ? bpm / 60 : speedHz
    }
}

public struct Cue: Codable, Equatable {
    public var id: String
    public var name: String
    public var fadeIn: Double
    public var fadeOut: Double
    public var delay: Double
    public var snapDelay: Double
    /// Assert fixture defaults for every attribute in scope, then apply stored values.
    public var fullRig: Bool
    /// When fullRig is set, limit that scope to one group. Nil means every patched fixture.
    public var fullRigGroup: String?
    /// Values apply while this cue is current and do not track into later cues.
    public var cueOnly: Bool
    /// Skip move-in-black pre-positioning for this cue.
    public var dontPrePosition: Bool
    /// Fixtures that should dim out, move, then fade back up on the way into this cue.
    public var blackoutWhileMoving: [String]
    public var presets: [String]
    public var groupValues: [String: [String: CueCell]]
    public var fixtureValues: [String: [String: CueCell]]
    /// Macro steps for this cue. They do not run when some other cue on the list is current.
    public var links: [LinkedAction]
    public var effects: [CueEffect]
    /// Seconds the cue stays before the list advances. Nil waits for GO.
    public var hold: Double?
    public var modifier: LookModifier?

    public init(
        id: String,
        name: String? = nil,
        fadeIn: Double = 0,
        fadeOut: Double = 0,
        delay: Double = 0,
        snapDelay: Double = 0,
        fullRig: Bool = false,
        fullRigGroup: String? = nil,
        cueOnly: Bool = false,
        dontPrePosition: Bool = false,
        blackoutWhileMoving: [String] = [],
        presets: [String] = [],
        groupValues: [String: [String: CueCell]] = [:],
        fixtureValues: [String: [String: CueCell]] = [:],
        links: [LinkedAction] = [],
        effects: [CueEffect] = [],
        hold: Double? = nil,
        modifier: LookModifier? = nil
    ) {
        self.id = id
        self.name = name ?? id
        self.fadeIn = fadeIn
        self.fadeOut = fadeOut
        self.delay = delay
        self.snapDelay = snapDelay
        self.fullRig = fullRig
        self.fullRigGroup = fullRigGroup
        self.cueOnly = cueOnly
        self.dontPrePosition = dontPrePosition
        self.blackoutWhileMoving = blackoutWhileMoving
        self.presets = presets
        self.groupValues = groupValues
        self.fixtureValues = fixtureValues
        self.links = links
        self.effects = effects
        self.hold = hold
        self.modifier = modifier
    }

    private enum CodingKeys: String, CodingKey {
        case id, name, fadeIn, fadeOut, delay, snapDelay, fullRig, fullRigGroup
        case cueOnly, dontPrePosition, blackoutWhileMoving, presets, groupValues, fixtureValues, links, effects
        case hold, modifier
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        name = try c.decodeIfPresent(String.self, forKey: .name) ?? id
        fadeIn = try c.decodeIfPresent(Double.self, forKey: .fadeIn) ?? 0
        fadeOut = try c.decodeIfPresent(Double.self, forKey: .fadeOut) ?? 0
        delay = try c.decodeIfPresent(Double.self, forKey: .delay) ?? 0
        snapDelay = try c.decodeIfPresent(Double.self, forKey: .snapDelay) ?? 0
        fullRig = try c.decodeIfPresent(Bool.self, forKey: .fullRig) ?? false
        fullRigGroup = try c.decodeIfPresent(String.self, forKey: .fullRigGroup)
        cueOnly = try c.decodeIfPresent(Bool.self, forKey: .cueOnly) ?? false
        dontPrePosition = try c.decodeIfPresent(Bool.self, forKey: .dontPrePosition) ?? false
        blackoutWhileMoving = try c.decodeIfPresent([String].self, forKey: .blackoutWhileMoving) ?? []
        presets = try c.decodeIfPresent([String].self, forKey: .presets) ?? []
        groupValues = try c.decodeIfPresent([String: [String: CueCell]].self, forKey: .groupValues) ?? [:]
        fixtureValues = try c.decodeIfPresent([String: [String: CueCell]].self, forKey: .fixtureValues) ?? [:]
        links = try c.decodeIfPresent([LinkedAction].self, forKey: .links) ?? []
        effects = try c.decodeIfPresent([CueEffect].self, forKey: .effects) ?? []
        hold = try c.decodeIfPresent(Double.self, forKey: .hold)
        modifier = try c.decodeIfPresent(LookModifier.self, forKey: .modifier)
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(name, forKey: .name)
        try c.encode(fadeIn, forKey: .fadeIn)
        try c.encode(fadeOut, forKey: .fadeOut)
        try c.encode(delay, forKey: .delay)
        try c.encode(snapDelay, forKey: .snapDelay)
        try c.encode(fullRig, forKey: .fullRig)
        try c.encodeIfPresent(fullRigGroup, forKey: .fullRigGroup)
        try c.encode(cueOnly, forKey: .cueOnly)
        try c.encode(dontPrePosition, forKey: .dontPrePosition)
        try c.encode(blackoutWhileMoving, forKey: .blackoutWhileMoving)
        try c.encode(presets, forKey: .presets)
        try c.encode(groupValues, forKey: .groupValues)
        try c.encode(fixtureValues, forKey: .fixtureValues)
        try c.encode(links, forKey: .links)
        if !effects.isEmpty { try c.encode(effects, forKey: .effects) }
        try c.encodeIfPresent(hold, forKey: .hold)
        try c.encodeIfPresent(modifier, forKey: .modifier)
    }
}

public enum FaderMode: String, Codable, Equatable {
    /// Timed fades run on GO. The fader scales intensity only.
    case master
    /// The fader is the crossfade. Snap attributes switch at 50%.
    case manual
}

public enum ButtonMode: String, Codable, Equatable {
    case go
    case toggle
    case flash
    case temp
}

public struct Playback: Codable, Equatable {
    public var id: String
    public var name: String
    /// Higher number wins. Playbacks should stay below 1_000_000; the programmer sits above that.
    public var priority: Int
    public var cueIDs: [String]
    /// Default off. When on, later cues keep earlier values until a cue changes or releases them.
    public var tracking: Bool
    /// Default on. Pre-position dark fixtures before their intensity fades up.
    public var moveInBlack: Bool
    public var activateAtStartup: Bool
    public var wrapAround: Bool
    /// Intensity from this playback competes by level (highest takes precedence) instead of priority.
    public var dimmerHTP: Bool
    public var exclusiveGroup: String?
    public var fader: Double
    public var faderMode: FaderMode
    public var button: ButtonMode
    /// Nil uses the current cue's fade-out time when the playback is released.
    public var releaseTime: Double?
    /// Macro steps for the playback itself. They run when it turns on or is released, not on every cue step.
    public var links: [LinkedAction]

    public init(
        id: String,
        name: String? = nil,
        priority: Int,
        cueIDs: [String],
        tracking: Bool = false,
        moveInBlack: Bool = true,
        activateAtStartup: Bool = false,
        wrapAround: Bool = false,
        dimmerHTP: Bool = false,
        exclusiveGroup: String? = nil,
        fader: Double = 1,
        faderMode: FaderMode = .master,
        button: ButtonMode = .go,
        releaseTime: Double? = nil,
        links: [LinkedAction] = []
    ) {
        self.id = id
        self.name = name ?? id
        self.priority = priority
        self.cueIDs = cueIDs
        self.tracking = tracking
        self.moveInBlack = moveInBlack
        self.activateAtStartup = activateAtStartup
        self.wrapAround = wrapAround
        self.dimmerHTP = dimmerHTP
        self.exclusiveGroup = exclusiveGroup
        self.fader = fader
        self.faderMode = faderMode
        self.button = button
        self.releaseTime = releaseTime
        self.links = links
    }

    private enum CodingKeys: String, CodingKey {
        case id, name, priority, tracking, moveInBlack, activateAtStartup, wrapAround
        case dimmerHTP, exclusiveGroup, fader, faderMode, button, releaseTime, links
        case cueIDs = "cues"
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        name = try c.decodeIfPresent(String.self, forKey: .name) ?? id
        priority = try c.decodeIfPresent(Int.self, forKey: .priority) ?? 0
        cueIDs = try c.decodeIfPresent([String].self, forKey: .cueIDs) ?? []
        tracking = try c.decodeIfPresent(Bool.self, forKey: .tracking) ?? false
        moveInBlack = try c.decodeIfPresent(Bool.self, forKey: .moveInBlack) ?? true
        activateAtStartup = try c.decodeIfPresent(Bool.self, forKey: .activateAtStartup) ?? false
        wrapAround = try c.decodeIfPresent(Bool.self, forKey: .wrapAround) ?? false
        dimmerHTP = try c.decodeIfPresent(Bool.self, forKey: .dimmerHTP) ?? false
        exclusiveGroup = try c.decodeIfPresent(String.self, forKey: .exclusiveGroup)
        fader = try c.decodeIfPresent(Double.self, forKey: .fader) ?? 1
        faderMode = try c.decodeIfPresent(FaderMode.self, forKey: .faderMode) ?? .master
        button = try c.decodeIfPresent(ButtonMode.self, forKey: .button) ?? .go
        releaseTime = try c.decodeIfPresent(Double.self, forKey: .releaseTime)
        links = try c.decodeIfPresent([LinkedAction].self, forKey: .links) ?? []
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(name, forKey: .name)
        try c.encode(priority, forKey: .priority)
        try c.encode(cueIDs, forKey: .cueIDs)
        try c.encode(tracking, forKey: .tracking)
        try c.encode(moveInBlack, forKey: .moveInBlack)
        try c.encode(activateAtStartup, forKey: .activateAtStartup)
        try c.encode(wrapAround, forKey: .wrapAround)
        try c.encode(dimmerHTP, forKey: .dimmerHTP)
        try c.encodeIfPresent(exclusiveGroup, forKey: .exclusiveGroup)
        try c.encode(fader, forKey: .fader)
        try c.encode(faderMode, forKey: .faderMode)
        try c.encode(button, forKey: .button)
        try c.encodeIfPresent(releaseTime, forKey: .releaseTime)
        try c.encode(links, forKey: .links)
    }
}

public struct Page: Codable, Equatable {
    public var id: Int
    public var name: String
    public var playbackIDs: [String]
    public var frames: [LiveFrame]
    public var fade: Double
    /// Higher page priority wins when more than one page is visible.
    public var priority: Int

    public init(id: Int, name: String? = nil, playbackIDs: [String], frames: [LiveFrame] = [], fade: Double = 0, priority: Int = 5) {
        self.id = id
        self.name = name ?? "Page \(id)"
        self.playbackIDs = playbackIDs
        self.frames = frames
        self.fade = fade
        self.priority = priority
    }

    private enum CodingKeys: String, CodingKey {
        case id, name, frames, fade, priority
        case playbackIDs = "playbacks"
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(Int.self, forKey: .id)
        name = try c.decodeIfPresent(String.self, forKey: .name) ?? "Page \(id)"
        playbackIDs = try c.decodeIfPresent([String].self, forKey: .playbackIDs) ?? []
        frames = try c.decodeIfPresent([LiveFrame].self, forKey: .frames) ?? []
        fade = try c.decodeIfPresent(Double.self, forKey: .fade) ?? 0
        priority = try c.decodeIfPresent(Int.self, forKey: .priority) ?? 5
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(name, forKey: .name)
        try c.encode(playbackIDs, forKey: .playbackIDs)
        if !frames.isEmpty { try c.encode(frames, forKey: .frames) }
        if fade != 0 { try c.encode(fade, forKey: .fade) }
        if priority != 5 { try c.encode(priority, forKey: .priority) }
    }
}

public enum MIDIAction: String, Codable, Equatable {
    case go, back, release, toggle, flash, temp, blackout, cue, page
}

public struct MIDIBinding: Codable, Equatable {
    /// 1-based MIDI channel, 1...16.
    public var channel: Int
    public var note: Int
    public var action: MIDIAction
    public var playbackID: String?
    public var cueName: String?
    public var velocityIsFader: Bool
    /// When set, the note only fires while this live page is selected.
    public var livePage: Int?
    /// When set, this binding matches a control-change number instead of a note.
    public var controller: Int?
    /// CC value that selects this binding. Nil matches any value.
    public var controllerValue: Int?
    /// When set, `note` is a program number and the binding listens for program change.
    public var programChange: Bool

    public init(
        channel: Int,
        note: Int,
        action: MIDIAction,
        playbackID: String? = nil,
        cueName: String? = nil,
        velocityIsFader: Bool = false,
        livePage: Int? = nil,
        controller: Int? = nil,
        controllerValue: Int? = nil,
        programChange: Bool = false
    ) {
        self.channel = channel
        self.note = note
        self.action = action
        self.playbackID = playbackID
        self.cueName = cueName
        self.velocityIsFader = velocityIsFader
        self.livePage = livePage
        self.controller = controller
        self.controllerValue = controllerValue
        self.programChange = programChange
    }

    private enum CodingKeys: String, CodingKey {
        case channel, note, action, velocityIsFader, livePage, controller, controllerValue, programChange
        case playbackID = "playback"
        case cueName = "cue"
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        channel = try c.decode(Int.self, forKey: .channel)
        note = try c.decode(Int.self, forKey: .note)
        action = try c.decode(MIDIAction.self, forKey: .action)
        playbackID = try c.decodeIfPresent(String.self, forKey: .playbackID)
        cueName = try c.decodeIfPresent(String.self, forKey: .cueName)
        velocityIsFader = try c.decodeIfPresent(Bool.self, forKey: .velocityIsFader) ?? false
        livePage = try c.decodeIfPresent(Int.self, forKey: .livePage)
        controller = try c.decodeIfPresent(Int.self, forKey: .controller)
        controllerValue = try c.decodeIfPresent(Int.self, forKey: .controllerValue)
        programChange = try c.decodeIfPresent(Bool.self, forKey: .programChange) ?? false
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(channel, forKey: .channel)
        try c.encode(note, forKey: .note)
        try c.encode(action, forKey: .action)
        try c.encodeIfPresent(playbackID, forKey: .playbackID)
        try c.encodeIfPresent(cueName, forKey: .cueName)
        if velocityIsFader { try c.encode(velocityIsFader, forKey: .velocityIsFader) }
        try c.encodeIfPresent(livePage, forKey: .livePage)
        try c.encodeIfPresent(controller, forKey: .controller)
        try c.encodeIfPresent(controllerValue, forKey: .controllerValue)
        if programChange { try c.encode(programChange, forKey: .programChange) }
    }
}

public enum OutputProtocol: String, Codable, Equatable, CaseIterable {
    case loopback
    case artnet
    case sacn
}

/// A second DMX destination for a visualiser such as BlenderDMX. It does not replace the desk output.
public enum VisualizerLink: String, Codable, Equatable, CaseIterable {
    case none
    case artnet
    case sacn
}

/// One show universe routed to one port on a 10-port node such as an ENTTEC Storm10.
public struct StormPortMap: Codable, Equatable {
    /// Show universe, 1-based.
    public var universe: Int
    /// Node port, 1...10. Port 1 is Art-Net port-address 0 when the show offset is -1, and sACN universe 1.
    public var port: Int

    public init(universe: Int, port: Int) {
        self.universe = universe
        self.port = port
    }
}

public struct ShowSettings: Codable, Equatable {
    public var mibDelay: Double
    public var mibFade: Double
    public var mibThreshold: Double
    public var refreshHz: Double
    /// Added to the show universe when building an Art-Net port-address.
    /// Default -1 sends show universe 1 as Art-Net port-address 0.
    public var artNetUniverseOffset: Int
    public var sacnPriority: Int
    public var sacnSourceName: String
    /// Where the console sends DMX. Loopback keeps packets off the network.
    public var outputProtocol: OutputProtocol
    /// Unicast destination. Ignored for loopback and sACN multicast.
    public var outputHost: String
    public var sacnMulticast: Bool
    /// UDP port the console listens on for OSC.
    public var oscPort: Int
    /// Explicit Storm10 (or similar) port routing. An empty list keeps show universe N on output universe N.
    public var storm10: [StormPortMap]
    /// Code asked for when a locked console is unlocked for programming.
    public var adminCode: String
    /// Extra Art-Net or sACN stream for a visualiser. The Storm10 map is not applied to it.
    public var visualizer: VisualizerLink
    /// Localhost or a LAN address for the visualiser. Default is this Mac.
    public var visualizerHost: String
    /// Leaving a page forgets which buttons were on, instead of restoring them.
    public var clearCuesOnPageChange: Bool
    /// Hex colors saved from the Design color ring.
    public var colorFavorites: [String]
    /// Lightkey's built-in Live Triggers scheme on MIDI channel 16, used when no explicit binding handles a message.
    public var liveTriggerScheme: Bool
    /// MIDI Show Control device ID this console answers to (0x7F all-call always works).
    public var mscDeviceID: Int
    /// Draw and monitor the rendered frame locally. Art-Net and sACN are not opened.
    public var simulateOutput: Bool
    /// CoreMIDI source unique id. Empty accepts every source.
    public var midiInputSource: String
    /// Send note-on and note-off back out for learned button bindings.
    public var midiButtonFeedback: Bool
    /// `tap`, `midiClock`, or `link`. Link stays a stub until the SDK is vendored.
    public var tempoSource: String
    /// Scale effect speed and beat chases from the tempo source.
    public var syncTempo: Bool
    /// Authored tempo that effect speeds were written against. Live BPM is compared with this.
    public var tempoReferenceBPM: Double
    /// OSC templates for cue go/back, button fire/release, fader, and blackout.
    public var oscTriggers: OSCTriggerAddresses

    public init(
        mibDelay: Double = 1,
        mibFade: Double = 3,
        mibThreshold: Double = 0.02,
        refreshHz: Double = 44,
        artNetUniverseOffset: Int = -1,
        sacnPriority: Int = 100,
        sacnSourceName: String = "LightEngine",
        outputProtocol: OutputProtocol = .loopback,
        outputHost: String = "127.0.0.1",
        sacnMulticast: Bool = false,
        oscPort: Int = 8000,
        storm10: [StormPortMap] = [],
        adminCode: String = "2468",
        visualizer: VisualizerLink = .none,
        visualizerHost: String = "127.0.0.1",
        clearCuesOnPageChange: Bool = false,
        colorFavorites: [String] = [],
        liveTriggerScheme: Bool = false,
        mscDeviceID: Int = 1,
        simulateOutput: Bool = false,
        midiInputSource: String = "",
        midiButtonFeedback: Bool = true,
        tempoSource: String = "tap",
        syncTempo: Bool = false,
        tempoReferenceBPM: Double = 120,
        oscTriggers: OSCTriggerAddresses = .standard
    ) {
        self.mibDelay = mibDelay
        self.mibFade = mibFade
        self.mibThreshold = mibThreshold
        self.refreshHz = refreshHz
        self.artNetUniverseOffset = artNetUniverseOffset
        self.sacnPriority = sacnPriority
        self.sacnSourceName = sacnSourceName
        self.outputProtocol = outputProtocol
        self.outputHost = outputHost
        self.sacnMulticast = sacnMulticast
        self.oscPort = oscPort
        self.storm10 = storm10
        self.adminCode = adminCode
        self.visualizer = visualizer
        self.visualizerHost = visualizerHost
        self.clearCuesOnPageChange = clearCuesOnPageChange
        self.colorFavorites = colorFavorites
        self.liveTriggerScheme = liveTriggerScheme
        self.mscDeviceID = mscDeviceID
        self.simulateOutput = simulateOutput
        self.midiInputSource = midiInputSource
        self.midiButtonFeedback = midiButtonFeedback
        self.tempoSource = tempoSource
        self.syncTempo = syncTempo
        self.tempoReferenceBPM = tempoReferenceBPM
        self.oscTriggers = oscTriggers
    }

    private enum CodingKeys: String, CodingKey {
        case mibDelay, mibFade, mibThreshold, refreshHz, artNetUniverseOffset, sacnPriority, sacnSourceName
        case outputProtocol, outputHost, sacnMulticast, oscPort, storm10, adminCode, visualizer, visualizerHost
        case clearCuesOnPageChange, colorFavorites, liveTriggerScheme, mscDeviceID, simulateOutput
        case midiInputSource, midiButtonFeedback, tempoSource, syncTempo, tempoReferenceBPM, oscTriggers
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let defaults = ShowSettings()
        mibDelay = try c.decodeIfPresent(Double.self, forKey: .mibDelay) ?? defaults.mibDelay
        mibFade = try c.decodeIfPresent(Double.self, forKey: .mibFade) ?? defaults.mibFade
        mibThreshold = try c.decodeIfPresent(Double.self, forKey: .mibThreshold) ?? defaults.mibThreshold
        refreshHz = try c.decodeIfPresent(Double.self, forKey: .refreshHz) ?? defaults.refreshHz
        artNetUniverseOffset = try c.decodeIfPresent(Int.self, forKey: .artNetUniverseOffset) ?? defaults.artNetUniverseOffset
        sacnPriority = try c.decodeIfPresent(Int.self, forKey: .sacnPriority) ?? defaults.sacnPriority
        sacnSourceName = try c.decodeIfPresent(String.self, forKey: .sacnSourceName) ?? defaults.sacnSourceName
        outputProtocol = try c.decodeIfPresent(OutputProtocol.self, forKey: .outputProtocol) ?? defaults.outputProtocol
        outputHost = try c.decodeIfPresent(String.self, forKey: .outputHost) ?? defaults.outputHost
        sacnMulticast = try c.decodeIfPresent(Bool.self, forKey: .sacnMulticast) ?? defaults.sacnMulticast
        oscPort = try c.decodeIfPresent(Int.self, forKey: .oscPort) ?? defaults.oscPort
        storm10 = try c.decodeIfPresent([StormPortMap].self, forKey: .storm10) ?? []
        adminCode = try c.decodeIfPresent(String.self, forKey: .adminCode) ?? defaults.adminCode
        visualizer = try c.decodeIfPresent(VisualizerLink.self, forKey: .visualizer) ?? .none
        visualizerHost = try c.decodeIfPresent(String.self, forKey: .visualizerHost) ?? defaults.visualizerHost
        clearCuesOnPageChange = try c.decodeIfPresent(Bool.self, forKey: .clearCuesOnPageChange) ?? false
        colorFavorites = try c.decodeIfPresent([String].self, forKey: .colorFavorites) ?? []
        liveTriggerScheme = try c.decodeIfPresent(Bool.self, forKey: .liveTriggerScheme) ?? false
        mscDeviceID = try c.decodeIfPresent(Int.self, forKey: .mscDeviceID) ?? 1
        simulateOutput = try c.decodeIfPresent(Bool.self, forKey: .simulateOutput) ?? false
        midiInputSource = try c.decodeIfPresent(String.self, forKey: .midiInputSource) ?? ""
        midiButtonFeedback = try c.decodeIfPresent(Bool.self, forKey: .midiButtonFeedback) ?? true
        tempoSource = try c.decodeIfPresent(String.self, forKey: .tempoSource) ?? "tap"
        syncTempo = try c.decodeIfPresent(Bool.self, forKey: .syncTempo) ?? false
        tempoReferenceBPM = try c.decodeIfPresent(Double.self, forKey: .tempoReferenceBPM) ?? 120
        oscTriggers = try c.decodeIfPresent(OSCTriggerAddresses.self, forKey: .oscTriggers) ?? .standard
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(mibDelay, forKey: .mibDelay)
        try c.encode(mibFade, forKey: .mibFade)
        try c.encode(mibThreshold, forKey: .mibThreshold)
        try c.encode(refreshHz, forKey: .refreshHz)
        try c.encode(artNetUniverseOffset, forKey: .artNetUniverseOffset)
        try c.encode(sacnPriority, forKey: .sacnPriority)
        try c.encode(sacnSourceName, forKey: .sacnSourceName)
        try c.encode(outputProtocol, forKey: .outputProtocol)
        try c.encode(outputHost, forKey: .outputHost)
        try c.encode(sacnMulticast, forKey: .sacnMulticast)
        try c.encode(oscPort, forKey: .oscPort)
        try c.encode(storm10, forKey: .storm10)
        try c.encode(adminCode, forKey: .adminCode)
        if visualizer != .none { try c.encode(visualizer, forKey: .visualizer) }
        if visualizerHost != "127.0.0.1" { try c.encode(visualizerHost, forKey: .visualizerHost) }
        if clearCuesOnPageChange { try c.encode(clearCuesOnPageChange, forKey: .clearCuesOnPageChange) }
        if !colorFavorites.isEmpty { try c.encode(colorFavorites, forKey: .colorFavorites) }
        if liveTriggerScheme { try c.encode(liveTriggerScheme, forKey: .liveTriggerScheme) }
        if mscDeviceID != 1 { try c.encode(mscDeviceID, forKey: .mscDeviceID) }
        if simulateOutput { try c.encode(simulateOutput, forKey: .simulateOutput) }
        if !midiInputSource.isEmpty { try c.encode(midiInputSource, forKey: .midiInputSource) }
        if !midiButtonFeedback { try c.encode(midiButtonFeedback, forKey: .midiButtonFeedback) }
        if tempoSource != "tap" { try c.encode(tempoSource, forKey: .tempoSource) }
        if syncTempo { try c.encode(syncTempo, forKey: .syncTempo) }
        if tempoReferenceBPM != 120 { try c.encode(tempoReferenceBPM, forKey: .tempoReferenceBPM) }
        if oscTriggers != .standard { try c.encode(oscTriggers, forKey: .oscTriggers) }
    }
}

public struct Show: Codable, Equatable {
    public var name: String
    public var settings: ShowSettings
    public var fixtureTypes: [FixtureType]
    public var fixtures: [Fixture]
    public var groups: [Group]
    public var presets: [Preset]
    public var cues: [Cue]
    public var playbacks: [Playback]
    public var pages: [Page]
    public var midi: [MIDIBinding]
    /// Layers, classes, focus points, and reference geometry from an MVR scene.
    public var scene: StageScene?
    /// Empty means the console uses the global default set instead of a show-specific map.
    public var hotkeys: [HotkeyBinding]
    /// Volunteers can still use the keys. They cannot learn or delete them.
    public var hotkeysLocked: Bool
    /// Also listen while another app is in front. Requires Accessibility permission.
    public var globalHotkeys: Bool
    public var sequences: [Sequence]
    public var universeOutputs: [UniverseOutput]
    public var tapBPM: Double

    public init(
        name: String,
        settings: ShowSettings = ShowSettings(),
        fixtureTypes: [FixtureType],
        fixtures: [Fixture],
        groups: [Group] = [],
        presets: [Preset] = [],
        cues: [Cue],
        playbacks: [Playback],
        pages: [Page] = [],
        midi: [MIDIBinding] = [],
        scene: StageScene? = nil,
        hotkeys: [HotkeyBinding] = [],
        hotkeysLocked: Bool = false,
        globalHotkeys: Bool = false,
        sequences: [Sequence] = [],
        universeOutputs: [UniverseOutput] = [],
        tapBPM: Double = 120
    ) {
        self.name = name
        self.settings = settings
        self.fixtureTypes = fixtureTypes
        self.fixtures = fixtures
        self.groups = groups
        self.presets = presets
        self.cues = cues
        self.playbacks = playbacks
        self.pages = pages
        self.midi = midi
        self.scene = scene
        self.hotkeys = hotkeys
        self.hotkeysLocked = hotkeysLocked
        self.globalHotkeys = globalHotkeys
        self.sequences = sequences
        self.universeOutputs = universeOutputs
        self.tapBPM = tapBPM
    }

    private enum CodingKeys: String, CodingKey {
        case name, settings, fixtureTypes, fixtures, groups, presets, cues, playbacks, pages, midi, scene
        case hotkeys, hotkeysLocked, globalHotkeys, sequences, universeOutputs, tapBPM
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        name = try c.decodeIfPresent(String.self, forKey: .name) ?? "Untitled show"
        settings = try c.decodeIfPresent(ShowSettings.self, forKey: .settings) ?? ShowSettings()
        fixtureTypes = try c.decodeIfPresent([FixtureType].self, forKey: .fixtureTypes) ?? []
        fixtures = try c.decodeIfPresent([Fixture].self, forKey: .fixtures) ?? []
        groups = try c.decodeIfPresent([Group].self, forKey: .groups) ?? []
        presets = try c.decodeIfPresent([Preset].self, forKey: .presets) ?? []
        cues = try c.decodeIfPresent([Cue].self, forKey: .cues) ?? []
        playbacks = try c.decodeIfPresent([Playback].self, forKey: .playbacks) ?? []
        pages = try c.decodeIfPresent([Page].self, forKey: .pages) ?? []
        midi = try c.decodeIfPresent([MIDIBinding].self, forKey: .midi) ?? []
        scene = try c.decodeIfPresent(StageScene.self, forKey: .scene)
        hotkeys = try c.decodeIfPresent([HotkeyBinding].self, forKey: .hotkeys) ?? []
        hotkeysLocked = try c.decodeIfPresent(Bool.self, forKey: .hotkeysLocked) ?? false
        globalHotkeys = try c.decodeIfPresent(Bool.self, forKey: .globalHotkeys) ?? false
        sequences = try c.decodeIfPresent([Sequence].self, forKey: .sequences) ?? []
        universeOutputs = try c.decodeIfPresent([UniverseOutput].self, forKey: .universeOutputs) ?? []
        tapBPM = try c.decodeIfPresent(Double.self, forKey: .tapBPM) ?? 120
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(name, forKey: .name)
        try c.encode(settings, forKey: .settings)
        try c.encode(fixtureTypes, forKey: .fixtureTypes)
        try c.encode(fixtures, forKey: .fixtures)
        try c.encode(groups, forKey: .groups)
        try c.encode(presets, forKey: .presets)
        try c.encode(cues, forKey: .cues)
        try c.encode(playbacks, forKey: .playbacks)
        try c.encode(pages, forKey: .pages)
        try c.encode(midi, forKey: .midi)
        try c.encodeIfPresent(scene, forKey: .scene)
        if !hotkeys.isEmpty { try c.encode(hotkeys, forKey: .hotkeys) }
        if hotkeysLocked { try c.encode(hotkeysLocked, forKey: .hotkeysLocked) }
        if globalHotkeys { try c.encode(globalHotkeys, forKey: .globalHotkeys) }
        if !sequences.isEmpty { try c.encode(sequences, forKey: .sequences) }
        if !universeOutputs.isEmpty { try c.encode(universeOutputs, forKey: .universeOutputs) }
        if tapBPM != 120 { try c.encode(tapBPM, forKey: .tapBPM) }
    }

    public static func load(from url: URL) throws -> Show {
        let data = try Data(contentsOf: url)
        return try load(from: data)
    }

    public static func load(from data: Data) throws -> Show {
        let show: Show
        do {
            show = try JSONDecoder().decode(Show.self, from: data)
        } catch let error as DecodingError {
            throw LightError("Could not read show JSON: \(error.pretty)")
        }
        do {
            _ = try ShowIndex(show)
        } catch {
            throw error
        }
        return show
    }
}

extension DecodingError {
    var pretty: String {
        switch self {
        case .keyNotFound(let key, let context):
            return "Missing \(key.stringValue) at \(context.codingPath.map(\.stringValue).joined(separator: "."))"
        case .typeMismatch(let type, let context):
            return "Wrong type for \(type) at \(context.codingPath.map(\.stringValue).joined(separator: ".")): \(context.debugDescription)"
        case .valueNotFound(let type, let context):
            return "Missing \(type) at \(context.codingPath.map(\.stringValue).joined(separator: "."))"
        case .dataCorrupted(let context):
            return "\(context.codingPath.map(\.stringValue).joined(separator: ".")): \(context.debugDescription)"
        @unknown default:
            return "\(self)"
        }
    }
}
