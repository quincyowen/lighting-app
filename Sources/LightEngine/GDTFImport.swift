import Foundation

/// Reads a GDTF 1.2 personality (DIN SPEC 15800). A `.gdtf` file is a zip whose
/// `description.xml` is the public document described at
/// https://github.com/mvrdevelopment/spec. Meshes, images, and emitters are
/// reported and skipped. No manufacturer library is bundled.
enum GDTFImport {
    static func read(_ data: Data, id: String? = nil) throws -> (FixtureType, [String]) {
        let xmlData: Data
        if data.starts(with: [0x50, 0x4b]) {
            xmlData = try ZipArchive.entry(data, named: "description.xml")
        } else {
            xmlData = data
        }
        let root = try XMLTree.parse(xmlData)
        let fixture = root.name.lowercased() == "fixturetype" ? root : root.child(named: "FixtureType")
        guard let fixture else { throw LightError("GDTF description has no FixtureType") }
        let modelName = fixture.attribute("Name") ?? id ?? "GDTF fixture"
        let manufacturer = fixture.attribute("Manufacturer")
        var notes = ["GDTF meshes, thumbnails, and emitters were not imported."]

        let wheels = fixture.child(named: "Wheels")?.children(named: "Wheel").map { wheel -> FixtureWheel in
            let slots = wheel.children(named: "Slot").map { slot in
                WheelSlot(
                    name: slot.attribute("Name") ?? "Slot",
                    color: slot.attribute("Color"),
                    mediaFile: slot.attribute("MediaFileName") ?? slot.child(named: "MediaFileName")?.text
                )
            }
            return FixtureWheel(name: wheel.attribute("Name") ?? "Wheel", slots: slots)
        } ?? []

        var physical = physicalData(fixture)
        if fixture.child(named: "Geometries") != nil {
            notes.append("GDTF geometry tree was not imported; channels come from DMXModes.")
        }

        let modes = fixture.child(named: "DMXModes")?.children(named: "DMXMode") ?? []
        guard !modes.isEmpty else { throw LightError("GDTF fixture \(modelName) has no DMXModes") }
        var parsed: [FixtureMode] = []
        for mode in modes {
            let modeName = mode.attribute("Name") ?? "Default"
            let channels = channels(in: mode, notes: &notes)
            if channels.isEmpty {
                notes.append("GDTF mode \(modeName) had no DMX channels.")
                continue
            }
            parsed.append(FixtureMode(
                id: slug(modeName).isEmpty ? "default" : slug(modeName),
                name: modeName,
                channels: channels,
                physical: physical
            ))
        }
        guard !parsed.isEmpty else { throw LightError("GDTF fixture \(modelName) produced no channels") }
        let package = package(from: data, xml: xmlData)
        let type = FixtureType(
            id: id ?? slug(modelName),
            name: modelName,
            manufacturer: manufacturer,
            modes: parsed,
            model: modelName,
            wheels: wheels,
            physical: physical,
            origin: .imported,
            gdtfPackage: package
        )
        return (type, notes)
    }

    private static func package(from data: Data, xml: Data) -> GDTFPackage {
        let xmlText = String(decoding: xml, as: UTF8.self)
        let files = (try? ZipArchive.extract(data)) ?? [:]
        let stored = files.map { GDTFFile(name: $0.key, data: $0.value) }.sorted { $0.name < $1.name }
        if stored.isEmpty {
            return GDTFPackage(descriptionXML: xmlText, files: [GDTFFile(name: "description.xml", data: xml)])
        }
        return GDTFPackage(descriptionXML: xmlText, files: stored)
    }

    private static func physicalData(_ fixture: XMLNode) -> PhysicalData? {
        guard let model = fixture.child(named: "Models")?.child(named: "Model") else { return nil }
        func meters(_ key: String) -> Double? {
            guard let raw = model.attribute(key), let value = Double(raw) else { return nil }
            return value * 1000
        }
        return PhysicalData(widthMM: meters("Width"), heightMM: meters("Height"), depthMM: meters("Length"))
    }

    private static func channels(in mode: XMLNode, notes: inout [String]) -> [ChannelDef] {
        let raw = mode.child(named: "DMXChannels")?.children(named: "DMXChannel") ?? []
        var placed: [(offset: Int, channel: ChannelDef)] = []
        for entry in raw {
            let offsetText = entry.attribute("Offset") ?? "1"
            let parts = offsetText.split(separator: ",").compactMap { Int($0.trimmingCharacters(in: .whitespaces)) }
            let offset = parts.first ?? 1
            let resolution: Resolution = parts.count > 1 ? .bit16 : .bit8
            let logicals = entry.children(named: "LogicalChannel")
            if logicals.count > 1 {
                notes.append("DMX channel at offset \(offset) has \(logicals.count) logical channels; the first is used.")
            }
            guard let logical = logicals.first else { continue }
            let attributeName = logical.attribute("Attribute")
                ?? logical.child(named: "ChannelFunction")?.attribute("Attribute")
                ?? "Control"
            let mapped = mapGDTF(attributeName)
            let function = logical.child(named: "ChannelFunction")
            let snap = (logical.attribute("Snap") ?? "").lowercased() == "yes"
            let sets = function?.children(named: "ChannelSet") ?? []
            let ranges = sets.map { set -> CapabilityRange in
                let from = dmxValue(set.attribute("DMXFrom"))
                return CapabilityRange(
                    name: set.attribute("Name") ?? attributeName,
                    dmxFrom: from.value,
                    dmxTo: from.value,
                    physicalFrom: Double(set.attribute("PhysicalFrom") ?? ""),
                    physicalTo: Double(set.attribute("PhysicalTo") ?? ""),
                    wheelSlot: set.attribute("WheelSlotIndex")
                )
            }
            let defaultDMX = dmxValue(function?.attribute("Default"))
            let span = resolution == .bit16 ? 65535.0 : 255.0
            let channel = ChannelDef(
                attribute: mapped.attribute,
                kind: mapped.kind,
                resolution: resolution,
                fadeable: !snap && mapped.fadeable,
                defaultValue: span == 0 ? 0 : clamp01(Double(defaultDMX.value) / span),
                sourceName: attributeName,
                capabilities: ranges,
                wheel: function?.attribute("Wheel"),
                physicalFrom: Double(function?.attribute("PhysicalFrom") ?? ""),
                physicalTo: Double(function?.attribute("PhysicalTo") ?? "")
            )
            placed.append((offset, channel))
        }
        placed.sort { $0.offset < $1.offset }
        var channels: [ChannelDef] = []
        var expected = 1
        for item in placed {
            while expected < item.offset {
                channels.append(ChannelDef(attribute: "", kind: .other, fadeable: false, gap: true))
                expected += 1
            }
            channels.append(item.channel)
            expected = item.offset + item.channel.resolution.footprint
        }
        return channels
    }

    private static func dmxValue(_ text: String?) -> (value: Int, bytes: Int) {
        guard let text, !text.isEmpty else { return (0, 1) }
        let parts = text.split(separator: "/")
        let value = Int(parts.first ?? "0") ?? 0
        let bytes = parts.count > 1 ? Int(parts[1]) ?? 1 : 1
        return (value, bytes)
    }

    static func mapGDTF(_ name: String) -> (attribute: String, kind: AttributeKind, fadeable: Bool) {
        switch name.lowercased() {
        case "dimmer": return ("dimmer", .intensity, true)
        case "pan": return ("pan", .position, true)
        case "tilt": return ("tilt", .position, true)
        case "coloradd_r", "colorrgb_red", "colorrgb_r": return ("red", .color, true)
        case "coloradd_g", "colorrgb_green", "colorrgb_g": return ("green", .color, true)
        case "coloradd_b", "colorrgb_blue", "colorrgb_b": return ("blue", .color, true)
        case "coloradd_w", "colorrgb_white": return ("white", .color, true)
        case "coloradd_a", "coloradd_amber": return ("amber", .color, true)
        case "coloradd_uv": return ("uv", .color, true)
        case "zoom": return ("zoom", .beam, true)
        case "focus1", "focus": return ("focus", .beam, true)
        case "iris": return ("iris", .beam, true)
        case "frost1", "frost": return ("frost", .beam, true)
        case "shutter1", "shutter1strobe": return ("shutter", .beam, false)
        case "gobo1", "gobo1select": return ("gobo", .gobo, false)
        default:
            let attribute = slug(name)
            let kind = kind(from: name)
            let fadeable = kind == .intensity || kind == .color || kind == .position || kind == .beam
            return (attribute.isEmpty ? "control" : attribute, kind, fadeable)
        }
    }

    private static func kind(from name: String) -> AttributeKind {
        let text = name.lowercased()
        if text.contains("dimmer") || text.contains("intensity") { return .intensity }
        if text.contains("color") || text.contains("colour") { return .color }
        if text.contains("pan") || text.contains("tilt") { return .position }
        if text.contains("gobo") { return .gobo }
        if text.contains("zoom") || text.contains("focus") || text.contains("iris") || text.contains("shutter") { return .beam }
        return .control
    }
}
