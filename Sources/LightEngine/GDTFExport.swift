import Foundation

/// Writes a minimal GDTF 1.2 description and a stored zip. It is enough to
/// round-trip the channels, ranges, wheels, and physical size this app edits.
public enum GDTFExport {
    public static func descriptionXML(_ type: FixtureType) -> String {
        let name = xml(type.model ?? type.name)
        let maker = xml(type.manufacturer ?? "Generic")
        var body = ""
        body += "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n"
        body += "<GDTF DataVersion=\"1.2\">\n"
        body += "  <FixtureType Name=\"\(name)\" Manufacturer=\"\(maker)\" ShortName=\"\(xml(type.id))\">\n"
        if !type.wheels.isEmpty {
            body += "    <Wheels>\n"
            for wheel in type.wheels {
                body += "      <Wheel Name=\"\(xml(wheel.name))\">\n"
                for slot in wheel.slots {
                    let color = slot.color.map { " Color=\"\(xml($0))\"" } ?? ""
                    body += "        <Slot Name=\"\(xml(slot.name))\"\(color)/>\n"
                }
                body += "      </Wheel>\n"
            }
            body += "    </Wheels>\n"
        }
        if let physical = type.physical {
            let length = (physical.depthMM ?? 0) / 1000
            let width = (physical.widthMM ?? 0) / 1000
            let height = (physical.heightMM ?? 0) / 1000
            body += "    <Models><Model Name=\"Body\" Length=\"\(length)\" Width=\"\(width)\" Height=\"\(height)\" PrimitiveType=\"Cube\"/></Models>\n"
        }
        body += "    <DMXModes>\n"
        for mode in type.modes {
            body += "      <DMXMode Name=\"\(xml(mode.name))\" Geometry=\"Body\"><DMXChannels>\n"
            var offset = 1
            for channel in mode.channels {
                if channel.gap {
                    offset += channel.resolution.footprint
                    continue
                }
                let attribute = xml(channel.sourceName ?? channel.attribute)
                let offsets = channel.resolution == .bit16 ? "\(offset),\(offset + 1)" : "\(offset)"
                let snap = channel.fadeable ? "No" : "Yes"
                let span = channel.resolution == .bit16 ? 65535.0 : 255.0
                let dmxDefault = Int((channel.defaultValue * span).rounded())
                let bytes = channel.resolution == .bit16 ? 2 : 1
                body += "        <DMXChannel Offset=\"\(offsets)\"><LogicalChannel Attribute=\"\(attribute)\" Snap=\"\(snap)\">"
                body += "<ChannelFunction Name=\"\(attribute)\" Attribute=\"\(attribute)\" DMXFrom=\"0/\(bytes)\" Default=\"\(dmxDefault)/\(bytes)\""
                if let wheel = channel.wheel { body += " Wheel=\"\(xml(wheel))\"" }
                body += ">"
                for range in channel.capabilities {
                    body += "<ChannelSet Name=\"\(xml(range.name))\" DMXFrom=\"\(range.dmxFrom)/\(bytes)\"/>"
                }
                body += "</ChannelFunction></LogicalChannel></DMXChannel>\n"
                offset += channel.resolution.footprint
            }
            body += "      </DMXChannels></DMXMode>\n"
        }
        body += "    </DMXModes>\n  </FixtureType>\n</GDTF>\n"
        return body
    }

    public static func zip(_ type: FixtureType) -> Data {
        ZipArchive.stored(name: "description.xml", data: Data(descriptionXML(type).utf8))
    }

    public static func json(_ type: FixtureType) throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return try encoder.encode(type)
    }

    private static func xml(_ text: String) -> String {
        text
            .replacingOccurrences(of: "&", with: "&amp;")
            .replacingOccurrences(of: "\"", with: "&quot;")
            .replacingOccurrences(of: "<", with: "&lt;")
            .replacingOccurrences(of: ">", with: "&gt;")
    }
}
