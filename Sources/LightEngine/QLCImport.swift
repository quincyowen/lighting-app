import Foundation

/// QLC+ fixture definition (`.qxf`), which is XML. Channel numbers in a mode
/// are the QLC+ zero-based indexes. Cue values still use the channel name.
enum QLCImport {
    static func read(_ data: Data, id: String? = nil) throws -> FixtureType {
        let root = try XMLTree.parse(data)
        let document = root.name.lowercased() == "fixturedefinition" ? root : root.child(named: "FixtureDefinition")
        guard let document else { throw LightError("QLC+ file has no FixtureDefinition") }
        let manufacturer = document.child(named: "Manufacturer")?.text.trimmingCharacters(in: .whitespacesAndNewlines)
        let model = document.child(named: "Model")?.text.trimmingCharacters(in: .whitespacesAndNewlines) ?? id ?? "QLC fixture"
        let definitions = Dictionary(uniqueKeysWithValues: document.children(named: "Channel").map { channel in
            (channel.attribute("Name") ?? "", channel)
        })
        let modes = document.children(named: "Mode")
        guard !modes.isEmpty else { throw LightError("QLC+ fixture \(model) has no modes") }
        let parsed = modes.map { mode -> FixtureMode in
            let modeName = mode.attribute("Name") ?? "Default"
            let ordered = mode.children(named: "Channel").sorted {
                Int($0.attribute("Number") ?? "0") ?? 0 < Int($1.attribute("Number") ?? "0") ?? 0
            }
            var channels: [ChannelDef] = []
            var expected = 0
            for entry in ordered {
                let number = Int(entry.attribute("Number") ?? "0") ?? channels.count
                while expected < number {
                    channels.append(ChannelDef(attribute: "", kind: .other, fadeable: false, gap: true))
                    expected += 1
                }
                let name = entry.text.trimmingCharacters(in: .whitespacesAndNewlines)
                channels.append(channel(name: name, definition: definitions[name]))
                expected = number + 1
            }
            return FixtureMode(
                id: slug(modeName).isEmpty ? "default" : slug(modeName),
                name: modeName,
                channels: channels,
                physical: physical(document.child(named: "Physical"))
            )
        }
        return FixtureType(
            id: (id ?? slug(model)).isEmpty ? "fixture" : (id ?? slug(model)),
            name: model,
            manufacturer: manufacturer,
            modes: parsed,
            model: model,
            physical: physical(document.child(named: "Physical"))
        )
    }

    private static func channel(name: String, definition: XMLNode?) -> ChannelDef {
        let group = definition?.child(named: "Group")?.text.trimmingCharacters(in: .whitespacesAndNewlines) ?? name
        let mapped = map(group: group, name: name)
        let capabilities = definition?.children(named: "Capability").map { cap -> CapabilityRange in
            let from = Int(cap.attribute("Min") ?? "0") ?? 0
            let to = Int(cap.attribute("Max") ?? "255") ?? 255
            let label = cap.text.trimmingCharacters(in: .whitespacesAndNewlines)
            return CapabilityRange(name: label.isEmpty ? name : label, dmxFrom: from, dmxTo: to)
        } ?? []
        return ChannelDef(
            attribute: mapped.attribute,
            kind: mapped.kind,
            fadeable: mapped.fadeable,
            sourceName: name,
            capabilities: capabilities
        )
    }

    private static func map(group: String, name: String) -> (attribute: String, kind: AttributeKind, fadeable: Bool) {
        let text = (group + " " + name).lowercased()
        if text.contains("intensity") || name.lowercased().contains("dimmer") { return ("dimmer", .intensity, true) }
        if text.contains("colour") || text.contains("color") || ["red", "green", "blue", "white", "amber"].contains(name.lowercased()) {
            return (slug(name).isEmpty ? "color" : slug(name), .color, true)
        }
        if name.lowercased().contains("pan") { return ("pan", .position, true) }
        if name.lowercased().contains("tilt") { return ("tilt", .position, true) }
        if text.contains("gobo") { return (slug(name).isEmpty ? "gobo" : slug(name), .gobo, false) }
        if text.contains("beam") || text.contains("zoom") || text.contains("focus") || text.contains("shutter") {
            return (slug(name).isEmpty ? "beam" : slug(name), .beam, !text.contains("shutter"))
        }
        return (slug(name).isEmpty ? "control" : slug(name), .control, false)
    }

    private static func physical(_ node: XMLNode?) -> PhysicalData? {
        guard let node else { return nil }
        let dimensions = node.child(named: "Dimensions")
        let lens = node.child(named: "Lens")
        let focus = node.child(named: "Focus")
        let bulb = node.child(named: "Bulb")
        return PhysicalData(
            widthMM: Double(dimensions?.attribute("Width") ?? ""),
            heightMM: Double(dimensions?.attribute("Height") ?? ""),
            depthMM: Double(dimensions?.attribute("Depth") ?? ""),
            weightKG: Double(dimensions?.attribute("Weight") ?? ""),
            colorTemperature: Double(bulb?.attribute("ColourTemperature") ?? ""),
            beamAngleMin: Double(lens?.attribute("DegreesMin") ?? ""),
            beamAngleMax: Double(lens?.attribute("DegreesMax") ?? ""),
            panMax: Double(focus?.attribute("PanMax") ?? ""),
            tiltMax: Double(focus?.attribute("TiltMax") ?? "")
        )
    }
}
