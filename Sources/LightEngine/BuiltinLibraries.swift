import Foundation
#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif

/// Original gobo drawings. These are names and shape ids, not scanned artwork.
public struct GoboDefinition: Equatable, Identifiable {
    public var id: String
    public var name: String
    public var group: String
}

public enum GoboLibrary {
    public static let all: [GoboDefinition] = [
        GoboDefinition(id: "dot", name: "Dot", group: "Dots"),
        GoboDefinition(id: "dots-3", name: "Three dots", group: "Dots"),
        GoboDefinition(id: "dots-5", name: "Five dots", group: "Dots"),
        GoboDefinition(id: "breakup", name: "Breakup", group: "Breakups"),
        GoboDefinition(id: "breakup-soft", name: "Soft breakup", group: "Breakups"),
        GoboDefinition(id: "foliage", name: "Foliage", group: "Foliage"),
        GoboDefinition(id: "leaves", name: "Leaves", group: "Foliage"),
        GoboDefinition(id: "lines", name: "Lines", group: "Lines"),
        GoboDefinition(id: "bars", name: "Bars", group: "Lines"),
        GoboDefinition(id: "star", name: "Star", group: "Stars"),
        GoboDefinition(id: "stars", name: "Star field", group: "Stars"),
        GoboDefinition(id: "cone", name: "Cone", group: "Cones"),
        GoboDefinition(id: "cones", name: "Cone row", group: "Cones"),
        GoboDefinition(id: "ring", name: "Ring", group: "Rings"),
        GoboDefinition(id: "rings", name: "Rings", group: "Rings"),
        GoboDefinition(id: "cross", name: "Cross", group: "Lines"),
        GoboDefinition(id: "triangle", name: "Triangle", group: "Cones"),
    ]

    public static func named(_ id: String) -> GoboDefinition? {
        all.first { $0.id == id }
    }
}

/// Approximate filter colors. RGB and CIE xy are derived here from sRGB, not copied from a swatchbook.
public struct GelColor: Equatable, Identifiable {
    public var id: String
    public var name: String
    public var red: Double
    public var green: Double
    public var blue: Double
    public var cieX: Double
    public var cieY: Double
    public var note: String

    public var hex: String {
        String(format: "%02x%02x%02x", Int(red * 255), Int(green * 255), Int(blue * 255))
    }
}

public enum GelLibrary {
    public static let disclaimer = "Approximate colors derived from sRGB. Not a commercial gel swatchbook, and not matched to any brand."

    public static let all: [GelColor] = palette.map { entry in
        let cie = cieXY(red: entry.1, green: entry.2, blue: entry.3)
        return GelColor(id: slug(entry.0), name: entry.0, red: entry.1, green: entry.2, blue: entry.3, cieX: cie.0, cieY: cie.1, note: disclaimer)
    }

    public static func named(_ id: String) -> GelColor? {
        all.first { $0.id == id || $0.name == id }
    }

    /// sRGB 0...1 to CIE xy, using the IEC 61966-2-1 matrix.
    public static func cieXY(red: Double, green: Double, blue: Double) -> (Double, Double) {
        func linear(_ channel: Double) -> Double {
            channel <= 0.04045 ? channel / 12.92 : pow((channel + 0.055) / 1.055, 2.4)
        }
        let r = linear(red)
        let g = linear(green)
        let b = linear(blue)
        let x = 0.4124564 * r + 0.3575761 * g + 0.1804375 * b
        let y = 0.2126729 * r + 0.7151522 * g + 0.0721750 * b
        let z = 0.0193339 * r + 0.1191920 * g + 0.9503041 * b
        let sum = x + y + z
        guard sum > 0 else { return (0, 0) }
        return (x / sum, y / sum)
    }

    private static let palette: [(String, Double, Double, Double)] = [
        ("Deep red", 0.55, 0.02, 0.04),
        ("Red", 0.85, 0.05, 0.06),
        ("Light red", 0.95, 0.25, 0.25),
        ("Orange", 0.95, 0.35, 0.05),
        ("Deep amber", 0.95, 0.45, 0.05),
        ("Amber", 1.0, 0.62, 0.12),
        ("Straw", 1.0, 0.82, 0.35),
        ("Yellow", 1.0, 0.92, 0.15),
        ("Pale yellow", 1.0, 0.96, 0.55),
        ("Lime", 0.7, 0.9, 0.15),
        ("Light green", 0.4, 0.85, 0.3),
        ("Green", 0.05, 0.65, 0.15),
        ("Dark green", 0.02, 0.35, 0.1),
        ("Pea green", 0.45, 0.7, 0.2),
        ("Cyan", 0.1, 0.8, 0.85),
        ("Light blue", 0.45, 0.7, 0.95),
        ("Blue", 0.08, 0.25, 0.9),
        ("Deep blue", 0.04, 0.08, 0.55),
        ("Indigo", 0.15, 0.05, 0.45),
        ("Violet", 0.4, 0.1, 0.7),
        ("Magenta", 0.85, 0.1, 0.55),
        ("Pink", 0.95, 0.45, 0.65),
        ("Rose", 0.9, 0.3, 0.45),
        ("Lavender", 0.7, 0.6, 0.9),
        ("Pale lavender", 0.85, 0.8, 0.95),
        ("Warm white", 1.0, 0.85, 0.65),
        ("Cool white", 0.85, 0.92, 1.0),
        ("No color", 1, 1, 1),
    ]
}

public struct OpticPreset: Equatable, Identifiable {
    public var id: String
    public var name: String
    public var detail: String
}

public enum OpticLibrary {
    public static let prisms: [OpticPreset] = [
        OpticPreset(id: "prism-3", name: "3-facet prism", detail: "Three rotating wedges"),
        OpticPreset(id: "prism-5", name: "5-facet prism", detail: "Five-facet breakup"),
        OpticPreset(id: "prism-8", name: "8-facet prism", detail: "Eight-facet wash"),
        OpticPreset(id: "prism-linear", name: "Linear prism", detail: "One-axis stretch"),
    ]
    public static let frost: [OpticPreset] = [
        OpticPreset(id: "frost-light", name: "Light frost", detail: "Edge softener"),
        OpticPreset(id: "frost-medium", name: "Medium frost", detail: "Noticeable diffusion"),
        OpticPreset(id: "frost-heavy", name: "Heavy frost", detail: "Near wash"),
    ]
}

public struct CCTPreset: Equatable, Identifiable {
    public var id: String
    public var kelvin: Int
    public var red: Double
    public var green: Double
    public var blue: Double
    public var note: String
}

public enum CCTLibrary {
    public static let disclaimer = "Blackbody approximation (Tanner–Helland). Not a measured lamp."
    public static let all: [CCTPreset] = [2700, 3000, 3200, 4000, 4300, 5000, 5600, 6500].map { kelvin in
        let rgb = rgb(kelvin: Double(kelvin))
        return CCTPreset(id: "cct-\(kelvin)", kelvin: kelvin, red: rgb.0, green: rgb.1, blue: rgb.2, note: disclaimer)
    }

    /// Approximate sRGB for a blackbody at `kelvin`.
    public static func rgb(kelvin: Double) -> (Double, Double, Double) {
        let temp = max(1000, kelvin) / 100
        let red: Double
        let green: Double
        let blue: Double
        if temp <= 66 {
            red = 255
            green = 99.4708025861 * log(temp) - 161.1195681661
        } else {
            red = 329.698727446 * pow(temp - 60, -0.1332047592)
            green = 288.1221695283 * pow(temp - 60, -0.0755148492)
        }
        if temp >= 66 {
            blue = 255
        } else if temp <= 19 {
            blue = 0
        } else {
            blue = 138.5177312231 * log(temp - 10) - 305.0447927307
        }
        func unit(_ value: Double) -> Double { min(1, max(0, value / 255)) }
        return (unit(red), unit(green), unit(blue))
    }
}

public enum FixtureTemplates {
    public static let all: [FixtureType] = [
        par(id: "par-rgb", name: "Generic PAR RGB", channels: [("red", .color), ("green", .color), ("blue", .color)], withDimmer: true),
        par(id: "par-rgbw", name: "Generic PAR RGBW", channels: [("red", .color), ("green", .color), ("blue", .color), ("white", .color)], withDimmer: true),
        par(id: "par-rgba", name: "Generic PAR RGBA", channels: [("red", .color), ("green", .color), ("blue", .color), ("amber", .color)], withDimmer: true),
        par(id: "par-rgbawuv", name: "Generic PAR RGBAW+UV", channels: [("red", .color), ("green", .color), ("blue", .color), ("amber", .color), ("white", .color), ("uv", .color)], withDimmer: true),
        dimmer(),
        mover(id: "mh-spot", name: "Generic moving head spot", extra: [("gobo", .gobo, false), ("prism", .beam, false)]),
        mover(id: "mh-wash", name: "Generic moving head wash", extra: [("zoom", .beam, true)]),
        mover(id: "mh-beam", name: "Generic moving head beam", extra: [("zoom", .beam, true), ("frost", .beam, true)]),
        bar(cells: 7, name: "Generic LED bar"),
        bar(cells: 8, name: "Generic pixel bar"),
        strobe(),
        fog(id: "fog", name: "Generic fog"),
        fog(id: "haze", name: "Generic haze"),
    ].map { type in
        var type = type
        type.origin = .builtin
        return type
    }

    public static func named(_ id: String) -> FixtureType? {
        all.first { $0.id == id }
    }

    /// Personalities File > New Show can patch with no import: a dimmer, an RGB par, an RGBW par, and a wash mover.
    public static let stockIDs = ["dimmer", "par-rgb", "par-rgbw", "mh-wash"]

    public static var stock: [FixtureType] {
        stockIDs.compactMap { named($0) }
    }

    /// Adds any missing stock personalities. Types already in the show are left as they are.
    public static func installingStock(into show: Show) -> Show {
        var copy = show
        let present = Set(copy.fixtureTypes.map(\.id))
        for type in stock where !present.contains(type.id) {
            copy.fixtureTypes.append(type)
        }
        return copy
    }

    private static func par(id: String, name: String, channels: [(String, AttributeKind)], withDimmer: Bool) -> FixtureType {
        var list: [ChannelDef] = []
        if withDimmer {
            list.append(ChannelDef(attribute: "dimmer", kind: .intensity, sourceName: "Dimmer"))
        }
        list.append(contentsOf: channels.map { ChannelDef(attribute: $0.0, kind: $0.1, sourceName: $0.0) })
        return FixtureType(id: id, name: name, manufacturer: "Generic", modes: [
            FixtureMode(id: "standard", name: "Standard", channels: list),
        ], model: name)
    }

    private static func dimmer() -> FixtureType {
        FixtureType(id: "dimmer", name: "Generic dimmer", manufacturer: "Generic", modes: [
            FixtureMode(id: "1ch", name: "1 channel", channels: [
                ChannelDef(attribute: "dimmer", kind: .intensity, sourceName: "Dimmer"),
            ]),
        ], model: "Dimmer")
    }

    private static func mover(id: String, name: String, extra: [(String, AttributeKind, Bool)]) -> FixtureType {
        var channels: [ChannelDef] = [
            ChannelDef(attribute: "dimmer", kind: .intensity, sourceName: "Dimmer"),
            ChannelDef(attribute: "pan", kind: .position, resolution: .bit16, sourceName: "Pan"),
            ChannelDef(attribute: "tilt", kind: .position, resolution: .bit16, sourceName: "Tilt"),
            ChannelDef(attribute: "red", kind: .color, sourceName: "Red"),
            ChannelDef(attribute: "green", kind: .color, sourceName: "Green"),
            ChannelDef(attribute: "blue", kind: .color, sourceName: "Blue"),
        ]
        channels.append(contentsOf: extra.map {
            ChannelDef(attribute: $0.0, kind: $0.1, fadeable: $0.2, sourceName: $0.0)
        })
        return FixtureType(id: id, name: name, manufacturer: "Generic", modes: [
            FixtureMode(id: "standard", name: "Standard", channels: channels),
        ], model: name)
    }

    private static func bar(cells: Int, name: String) -> FixtureType {
        let layout = BeamLayout.grid(columns: cells, rows: 1, shape: "circle")
        var channels: [ChannelDef] = []
        for cell in layout.cells {
            if let dimmer = cell.dimmer { channels.append(ChannelDef(attribute: dimmer, kind: .intensity, sourceName: dimmer)) }
            if let red = cell.red { channels.append(ChannelDef(attribute: red, kind: .color, sourceName: red)) }
            if let green = cell.green { channels.append(ChannelDef(attribute: green, kind: .color, sourceName: green)) }
            if let blue = cell.blue { channels.append(ChannelDef(attribute: blue, kind: .color, sourceName: blue)) }
        }
        return FixtureType(id: slug(name), name: name, manufacturer: "Generic", modes: [
            FixtureMode(id: "\(cells)cell", name: "\(cells) cell", channels: channels, beams: layout),
        ], model: name)
    }

    private static func strobe() -> FixtureType {
        FixtureType(id: "strobe", name: "Generic strobe", manufacturer: "Generic", modes: [
            FixtureMode(id: "2ch", name: "2 channel", channels: [
                ChannelDef(attribute: "dimmer", kind: .intensity, sourceName: "Dimmer"),
                ChannelDef(attribute: "shutter", kind: .beam, fadeable: false, sourceName: "Strobe", capabilities: [
                    CapabilityRange(name: "Open", dmxFrom: 0, dmxTo: 15, kind: "open"),
                    CapabilityRange(name: "Strobe speed", dmxFrom: 16, dmxTo: 255, kind: "strobe"),
                ]),
            ]),
        ], model: "Strobe")
    }

    private static func fog(id: String, name: String) -> FixtureType {
        FixtureType(id: id, name: name, manufacturer: "Generic", modes: [
            FixtureMode(id: "2ch", name: "2 channel", channels: [
                ChannelDef(attribute: "dimmer", kind: .intensity, sourceName: "Output"),
                ChannelDef(attribute: "fan", kind: .control, fadeable: true, sourceName: "Fan"),
            ]),
        ], model: name)
    }
}
