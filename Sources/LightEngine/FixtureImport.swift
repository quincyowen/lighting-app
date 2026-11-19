import Foundation

/// Importers for fixture personalities.
///
/// Open Fixture Library JSON is the MIT-licensed community format. The parser
/// covers the common case: `availableChannels`, string channel lists, fine
/// channel aliases, and a single capability or a list of capabilities. Matrix
/// `repeatFor` blocks and template channels are not expanded.
///
/// Lightkey does not publish a stable fixture-export schema. `lightkeyTable`
/// reads a CSV or TSV with a header row so a library can be brought across
/// without waiting on that format. Unknown columns are ignored.
public enum FixtureImport {
    public static func openFixtureLibrary(_ data: Data, id: String? = nil) throws -> FixtureType {
        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw LightError("Open Fixture Library file is not a JSON object")
        }
        let name = json["name"] as? String ?? id ?? "Imported fixture"
        let manufacturer = (json["manufacturer"] as? String)
            ?? ((json["meta"] as? [String: Any])?["manufacturer"] as? String)
        let channels = json["availableChannels"] as? [String: Any] ?? [:]
        guard let modes = json["modes"] as? [[String: Any]], !modes.isEmpty else {
            throw LightError("Open Fixture Library fixture \(name) has no modes")
        }

        var fineOwner: [String: String] = [:]
        for (channelName, raw) in channels {
            guard let body = raw as? [String: Any] else { continue }
            let aliases = body["fineChannelAliases"] as? [String] ?? []
            for alias in aliases {
                fineOwner[alias] = channelName
            }
        }

        var parsedModes: [FixtureMode] = []
        for mode in modes {
            let modeName = mode["name"] as? String ?? "Default"
            let modeID = slug(mode["shortName"] as? String ?? modeName)
            guard let list = mode["channels"] as? [Any] else {
                throw LightError("Mode \(modeName) on \(name) has no channel list")
            }
            var defs: [ChannelDef] = []
            var indexByOFLName: [String: Int] = [:]
            for entry in list {
                if entry is NSNull {
                    defs.append(ChannelDef(attribute: "", kind: .other, fadeable: false, gap: true))
                    continue
                }
                let channelName: String?
                if let text = entry as? String {
                    channelName = text
                } else if let object = entry as? [String: Any], let insert = object["insert"] as? String {
                    channelName = insert
                } else {
                    defs.append(ChannelDef(attribute: "", kind: .other, fadeable: false, gap: true))
                    continue
                }
                guard let channelName else { continue }
                if let owner = fineOwner[channelName], let existing = indexByOFLName[owner], existing < defs.count {
                    defs[existing].resolution = .bit16
                    continue
                }
                let body = channels[channelName] as? [String: Any] ?? [:]
                let definition = channelDefinition(name: channelName, body: body)
                indexByOFLName[channelName] = defs.count
                defs.append(definition)
            }
            if defs.isEmpty {
                throw LightError("Mode \(modeName) on \(name) produced no channels")
            }
            parsedModes.append(FixtureMode(id: modeID.isEmpty ? "default" : modeID, name: modeName, channels: defs))
        }

        let typeID = id ?? slug(name)
        return FixtureType(
            id: typeID.isEmpty ? "fixture" : typeID,
            name: name,
            manufacturer: manufacturer,
            modes: parsedModes
        )
    }

    public static func lightkeyTable(_ data: Data, id: String? = nil) throws -> FixtureType {
        guard let text = String(data: data, encoding: .utf8) ?? String(data: data, encoding: .utf16) else {
            throw LightError("Lightkey fixture table is not text")
        }
        let rows = text.split(whereSeparator: \.isNewline).map(String.init).filter { line in
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            return !trimmed.isEmpty && !trimmed.hasPrefix("#")
        }
        guard let headerLine = rows.first else {
            throw LightError("Lightkey fixture table is empty")
        }
        let delimiter: Character = headerLine.contains("\t") ? "\t" : ","
        let header = split(headerLine, delimiter).map { $0.lowercased() }
        func column(_ names: [String]) -> Int? {
            header.firstIndex { names.contains($0) }
        }
        guard let attributeColumn = column(["attribute", "parameter", "param", "channelname", "name"]) else {
            throw LightError("Lightkey table needs an attribute column")
        }
        let channelColumn = column(["channel", "dmx", "address", "offset"])
        let kindColumn = column(["kind", "type", "category"])
        let fadeColumn = column(["fade", "fadeable", "curve"])
        let defaultColumn = column(["default", "defaultvalue", "home"])
        let resolutionColumn = column(["resolution", "bits", "width"])
        let modeColumn = column(["mode", "personality"])
        let nameColumn = column(["fixture", "fixturename", "model"])

        struct Row {
            var number: Int
            var attribute: String
            var kind: AttributeKind
            var fadeable: Bool
            var defaultValue: Double
            var resolution: Resolution
            var mode: String
            var fixtureName: String
        }
        var parsed: [Row] = []
        for (offset, line) in rows.dropFirst().enumerated() {
            let fields = split(line, delimiter)
            func field(_ index: Int?) -> String {
                guard let index, index < fields.count else { return "" }
                return fields[index]
            }
            let attribute = slug(field(attributeColumn))
            if attribute.isEmpty { continue }
            let number = Int(field(channelColumn)) ?? (offset + 1)
            let kind = kindFromName(field(kindColumn).isEmpty ? attribute : field(kindColumn))
            let fadeText = field(fadeColumn).lowercased()
            let fadeable: Bool
            if fadeText.isEmpty {
                fadeable = kind == .intensity || kind == .color || kind == .position || kind == .beam
            } else {
                fadeable = !["snap", "false", "0", "no", "step"].contains(fadeText)
            }
            let resolution: Resolution = ["16", "bit16", "16bit", "fine"].contains(field(resolutionColumn).lowercased()) ? .bit16 : .bit8
            let defaultRaw = Double(field(defaultColumn)) ?? 0
            let defaultValue = defaultRaw > 1 ? clamp01(defaultRaw / (resolution == .bit16 ? 65535 : 255)) : clamp01(defaultRaw)
            parsed.append(Row(
                number: number,
                attribute: attribute,
                kind: kind,
                fadeable: fadeable,
                defaultValue: defaultValue,
                resolution: resolution,
                mode: field(modeColumn).isEmpty ? "default" : field(modeColumn),
                fixtureName: field(nameColumn)
            ))
        }
        if parsed.isEmpty {
            throw LightError("Lightkey table has no channel rows")
        }
        let fixtureName = parsed.first(where: { !$0.fixtureName.isEmpty })?.fixtureName ?? id ?? "Imported fixture"
        let grouped = Dictionary(grouping: parsed, by: \.mode)
        let modes = grouped.keys.sorted().map { modeName -> FixtureMode in
            let rows = grouped[modeName]!.sorted { $0.number < $1.number }
            var channels: [ChannelDef] = []
            var expected = 1
            for row in rows {
                while expected < row.number {
                    channels.append(ChannelDef(attribute: "", kind: .other, fadeable: false, gap: true))
                    expected += 1
                }
                channels.append(ChannelDef(
                    attribute: row.attribute,
                    kind: row.kind,
                    resolution: row.resolution,
                    fadeable: row.fadeable,
                    defaultValue: row.defaultValue
                ))
                expected = row.number + row.resolution.footprint
            }
            return FixtureMode(id: slug(modeName).isEmpty ? "default" : slug(modeName), name: modeName, channels: channels)
        }
        let typeID = id ?? slug(fixtureName)
        return FixtureType(id: typeID.isEmpty ? "fixture" : typeID, name: fixtureName, modes: modes)
    }

    private static func channelDefinition(name: String, body: [String: Any]) -> ChannelDef {
        let capabilities = capabilityList(body)
        let primary = capabilities.first ?? "NoFunction"
        let mapped = mapCapability(primary, channelName: name, color: colorName(body))
        let defaultRaw = body["defaultValue"] as? Double ?? (body["defaultValue"] as? Int).map(Double.init) ?? 0
        let defaultValue = defaultRaw > 255 ? clamp01(defaultRaw / 65535) : clamp01(defaultRaw / 255)
        let fadeable = fadeTypes.contains(primary)
        return ChannelDef(
            attribute: mapped.attribute,
            kind: mapped.kind,
            resolution: .bit8,
            fadeable: fadeable,
            defaultValue: defaultValue
        )
    }

    private static func capabilityList(_ body: [String: Any]) -> [String] {
        if let one = body["capability"] as? [String: Any], let type = one["type"] as? String {
            return [type]
        }
        if let many = body["capabilities"] as? [[String: Any]] {
            return many.compactMap { $0["type"] as? String }
        }
        return []
    }

    private static func colorName(_ body: [String: Any]) -> String? {
        if let one = body["capability"] as? [String: Any], let color = one["color"] as? String {
            return color
        }
        return nil
    }

    private static let fadeTypes: Set<String> = [
        "Intensity", "ColorIntensity", "Pan", "Tilt", "PanContinuous", "TiltContinuous",
        "Zoom", "Focus", "Iris", "Frost", "ColorTemperature", "EffectSpeed",
        "EffectParameter", "StrobeSpeed", "PrismRotation", "Speed",
    ]

    private static func mapCapability(_ type: String, channelName: String, color: String?) -> (attribute: String, kind: AttributeKind) {
        switch type {
        case "Intensity":
            return ("dimmer", .intensity)
        case "ColorIntensity":
            let attribute = slug(color ?? channelName)
            return (attribute.isEmpty ? "color" : attribute, .color)
        case "Pan", "PanContinuous":
            return ("pan", .position)
        case "Tilt", "TiltContinuous":
            return ("tilt", .position)
        case "Zoom":
            return ("zoom", .beam)
        case "Focus":
            return ("focus", .beam)
        case "Iris":
            return ("iris", .beam)
        case "Frost":
            return ("frost", .beam)
        case "ShutterStrobe":
            return ("shutter", .beam)
        case "Gobo", "WheelSlot", "WheelShake":
            return (slug(channelName).isEmpty ? "gobo" : slug(channelName), .gobo)
        case "Maintenance", "NoFunction":
            return (slug(channelName).isEmpty ? "control" : slug(channelName), .control)
        default:
            let attribute = slug(channelName)
            return (attribute.isEmpty ? "attribute" : attribute, kindFromName(type + " " + channelName))
        }
    }

    private static func kindFromName(_ text: String) -> AttributeKind {
        let name = text.lowercased()
        if ["dimmer", "intensity", "master"].contains(where: name.contains) { return .intensity }
        if ["red", "green", "blue", "white", "amber", "uv", "color", "cyan", "magenta", "yellow"].contains(where: name.contains) {
            return .color
        }
        if name.contains("pan") || name.contains("tilt") { return .position }
        if name.contains("gobo") { return .gobo }
        if ["zoom", "focus", "iris", "frost", "prism", "shutter", "strobe"].contains(where: name.contains) {
            return .beam
        }
        if name.contains("control") || name.contains("mode") || name.contains("macro") { return .control }
        return .other
    }

    private static func split(_ line: String, _ delimiter: Character) -> [String] {
        line.split(separator: delimiter, omittingEmptySubsequences: false).map {
            $0.trimmingCharacters(in: .whitespacesAndNewlines).trimmingCharacters(in: CharacterSet(charactersIn: "\""))
        }
    }
}

func slug(_ text: String) -> String {
    var result = ""
    var pendingDash = false
    for character in text.lowercased() {
        if character.isLetter || character.isNumber {
            if pendingDash && !result.isEmpty { result.append("-") }
            pendingDash = false
            result.append(character)
        } else {
            pendingDash = true
        }
    }
    return result
}
