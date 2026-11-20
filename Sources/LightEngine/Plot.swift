import Foundation

public struct PlotSymbol: Equatable {
    public var widthMM: Double
    public var depthMM: Double
    public var heightMM: Double
}

public struct PlotMark: Equatable, Identifiable {
    public var id: String
    public var name: String
    public var purpose: String
    public var universe: Int
    public var address: Int
    public var mode: String
    public var channels: Int
    public var topX: Double
    public var topY: Double
    public var frontX: Double
    public var frontZ: Double
    public var rotation: Double
    public var pitch: Double
    public var roll: Double
    public var symbol: PlotSymbol

    public var label: String {
        let job = purpose.isEmpty ? name : purpose
        return "\(job)  U\(universe).\(address)  \(mode)  \(channels)ch"
    }
}

public struct PaperworkRow: Equatable, Identifiable {
    public var id: String
    public var purpose: String
    public var name: String
    public var mode: String
    public var universe: Int
    public var address: Int
    public var channels: Int
}

public struct MeshShape: Equatable {
    public var vertices: [SIMD3<Float>]
}

/// Plot marks and paperwork derived from the live patch. A patch edit changes the next read.
public enum PlotMath {
    public static func room(_ show: Show) -> StageRoom {
        show.scene?.room ?? .default
    }

    public static func marks(_ show: Show) -> [PlotMark] {
        let space = room(show)
        return show.fixtures.enumerated().map { index, fixture in
            let type = show.fixtureTypes.first { $0.id == fixture.typeID }
            let mode = type?.modes.first { $0.id == fixture.modeID }
            let symbol = symbolSize(type)
            let pose = VenueMath.millimeters(fixture, room: space, index: index, count: show.fixtures.count)
            return PlotMark(
                id: fixture.id,
                name: fixture.name,
                purpose: fixture.purpose ?? "",
                universe: fixture.universe,
                address: fixture.address,
                mode: mode?.name ?? fixture.modeID,
                channels: mode?.channels.count ?? 0,
                topX: pose.xMM,
                topY: pose.yMM,
                frontX: pose.xMM,
                frontZ: pose.zMM,
                rotation: pose.yaw,
                pitch: pose.pitch,
                roll: pose.roll,
                symbol: symbol
            )
        }
    }

    public static func schedule(_ show: Show) -> [PaperworkRow] {
        marks(show).map {
            PaperworkRow(id: $0.id, purpose: $0.purpose, name: $0.name, mode: $0.mode, universe: $0.universe, address: $0.address, channels: $0.channels)
        }
    }

    /// First GDTF model's physical size, in millimetres. Missing models use a 400 mm symbol.
    public static func symbolSize(_ type: FixtureType?) -> PlotSymbol {
        guard let xml = type?.gdtfPackage?.descriptionXML,
              let model = xml.range(of: "<Model ") else {
            return PlotSymbol(widthMM: 400, depthMM: 400, heightMM: 300)
        }
        let end = xml[model.upperBound...].firstIndex(of: ">") ?? xml.endIndex
        let tag = String(xml[model.lowerBound..<end])
        func metres(_ name: String) -> Double {
            guard let start = tag.range(of: " \(name)=\""),
                  let finish = tag[start.upperBound...].firstIndex(of: "\""),
                  let value = Double(tag[start.upperBound..<finish]) else { return 0.4 }
            return value
        }
        return PlotSymbol(widthMM: metres("Width") * 1000, depthMM: metres("Length") * 1000, heightMM: metres("Height") * 1000)
    }

    public static func pdf(show: Show) -> Data {
        let marks = marks(show)
        var lines = ["Instrument schedule"]
        for row in schedule(show) {
            let job = row.purpose.isEmpty ? row.name : row.purpose
            lines.append("\(job) | \(row.name) | \(row.mode) | U\(row.universe).\(row.address) | \(row.channels) ch")
        }
        lines.append("Top plot")
        for mark in marks {
            lines.append("\(mark.label) at \(Int(mark.topX)),\(Int(mark.topY)) mm")
        }
        lines.append("Front plot")
        for mark in marks {
            lines.append("\(mark.label) front \(Int(mark.frontX)),\(Int(mark.frontZ)) mm")
        }
        return PDFText.render(lines)
    }
}

enum PDFText {
    static func render(_ lines: [String]) -> Data {
        let content = lines.enumerated().map { index, line in
            let y = 760 - index * 14
            return "BT /F1 10 Tf 40 \(y) Td (\(escape(line))) Tj ET"
        }.joined(separator: "\n")
        let stream = Data(content.utf8)
        let objects = [
            "1 0 obj << /Type /Catalog /Pages 2 0 R >> endobj\n",
            "2 0 obj << /Type /Pages /Kids [3 0 R] /Count 1 >> endobj\n",
            "3 0 obj << /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] /Contents 4 0 R /Resources << /Font << /F1 5 0 R >> >> >> endobj\n",
            "4 0 obj << /Length \(stream.count) >> stream\n\(content)\nendstream endobj\n",
            "5 0 obj << /Type /Font /Subtype /Type1 /BaseFont /Helvetica >> endobj\n",
        ]
        var body = "%PDF-1.4\n"
        var offsets: [Int] = []
        for object in objects {
            offsets.append(body.utf8.count)
            body += object
        }
        let xref = body.utf8.count
        body += "xref\n0 \(objects.count + 1)\n0000000000 65535 f \n"
        for offset in offsets {
            body += String(format: "%010d 00000 n \n", offset)
        }
        body += "trailer << /Size \(objects.count + 1) /Root 1 0 R >>\nstartxref\n\(xref)\n%%EOF\n"
        return Data(body.utf8)
    }

    private static func escape(_ text: String) -> String {
        text
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "(", with: "\\(")
            .replacingOccurrences(of: ")", with: "\\)")
    }
}

/// Original readers for the geometry GDTF packages carry. Not derived from BlenderDMX.
public enum MeshImport {
    public static func vertices3DS(_ data: Data) -> [SIMD3<Float>] {
        let bytes = [UInt8](data)
        var vertices: [SIMD3<Float>] = []
        walk(bytes, 0, bytes.count) { id, start, length in
            guard id == 0x4110, start + 8 <= bytes.count else { return }
            let count = Int(UInt16(bytes[start + 6]) | (UInt16(bytes[start + 7]) << 8))
            var cursor = start + 8
            for _ in 0..<count {
                guard cursor + 12 <= start + length else { break }
                vertices.append(SIMD3(float(bytes, cursor), float(bytes, cursor + 4), float(bytes, cursor + 8)))
                cursor += 12
            }
        }
        return vertices
    }

    /// JSON glTF with a base64 buffer and a VEC3 float position accessor.
    public static func verticesGLTF(_ data: Data) -> [SIMD3<Float>] {
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let accessors = json["accessors"] as? [[String: Any]],
              let accessor = accessors.first,
              (accessor["type"] as? String) == "VEC3",
              let viewIndex = accessor["bufferView"] as? Int,
              let views = json["bufferViews"] as? [[String: Any]],
              views.indices.contains(viewIndex),
              let buffers = json["buffers"] as? [[String: Any]],
              let uri = buffers.first?["uri"] as? String,
              let raw = dataURI(uri) else { return [] }
        let offset = views[viewIndex]["byteOffset"] as? Int ?? 0
        let count = accessor["count"] as? Int ?? 0
        let bytes = [UInt8](raw)
        var vertices: [SIMD3<Float>] = []
        var cursor = offset
        for _ in 0..<count {
            guard cursor + 12 <= bytes.count else { break }
            vertices.append(SIMD3(float(bytes, cursor), float(bytes, cursor + 4), float(bytes, cursor + 8)))
            cursor += 12
        }
        return vertices
    }

    private static func walk(_ bytes: [UInt8], _ start: Int, _ end: Int, visit: (UInt16, Int, Int) -> Void) {
        var cursor = start
        while cursor + 6 <= end {
            let id = UInt16(bytes[cursor]) | (UInt16(bytes[cursor + 1]) << 8)
            let length = Int(UInt32(bytes[cursor + 2]) | (UInt32(bytes[cursor + 3]) << 8) | (UInt32(bytes[cursor + 4]) << 16) | (UInt32(bytes[cursor + 5]) << 24))
            guard length >= 6, cursor + length <= end else { return }
            visit(id, cursor, length)
            if id == 0x4D4D || id == 0x3D3D || id == 0x4100 {
                let child = id == 0x4D4D || id == 0x3D3D ? cursor + 6 : cursor + 6
                walk(bytes, child, cursor + length, visit: visit)
            } else if id == 0x4000 {
                var name = cursor + 6
                while name < cursor + length, bytes[name] != 0 { name += 1 }
                walk(bytes, name + 1, cursor + length, visit: visit)
            }
            cursor += length
        }
    }

    private static func float(_ bytes: [UInt8], _ offset: Int) -> Float {
        var value: UInt32 = 0
        for shift in 0..<4 { value |= UInt32(bytes[offset + shift]) << (8 * shift) }
        return Float(bitPattern: value)
    }

    private static func dataURI(_ uri: String) -> Data? {
        guard let comma = uri.firstIndex(of: ",") else { return nil }
        return Data(base64Encoded: String(uri[uri.index(after: comma)...]))
    }
}
