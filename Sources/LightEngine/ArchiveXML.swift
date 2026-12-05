import Foundation
#if os(Linux) && canImport(FoundationXML)
import FoundationXML
#endif

struct XMLNode {
    var name: String
    var attributes: [String: String]
    var children: [XMLNode]
    var text: String

    func children(named name: String) -> [XMLNode] {
        let wanted = name.lowercased()
        return children.filter { $0.name.lowercased() == wanted }
    }

    func child(named name: String) -> XMLNode? {
        children(named: name).first
    }

    func attribute(_ key: String) -> String? {
        if let value = attributes[key] { return value }
        let wanted = key.lowercased()
        return attributes.first { $0.key.lowercased() == wanted }?.value
    }
}

final class XMLTree: NSObject, XMLParserDelegate {
    private var stack: [XMLNode] = []
    private(set) var root: XMLNode?

    static func parse(_ data: Data) throws -> XMLNode {
        let tree = XMLTree()
        let parser = XMLParser(data: data)
        parser.delegate = tree
        guard parser.parse(), let root = tree.root else {
            throw LightError("XML could not be read")
        }
        return root
    }

    func parser(_ parser: XMLParser, didStartElement elementName: String, namespaceURI: String?, qualifiedName qName: String?, attributes: [String: String] = [:]) {
        stack.append(XMLNode(name: elementName, attributes: attributes, children: [], text: ""))
    }

    func parser(_ parser: XMLParser, foundCharacters string: String) {
        guard var current = stack.popLast() else { return }
        current.text += string
        stack.append(current)
    }

    func parser(_ parser: XMLParser, didEndElement elementName: String, namespaceURI: String?, qualifiedName qName: String?) {
        guard let finished = stack.popLast() else { return }
        if stack.isEmpty {
            root = finished
            return
        }
        var parent = stack.removeLast()
        parent.children.append(finished)
        stack.append(parent)
    }
}

enum ZipArchive {
    /// Reads one entry from a zip. Stored entries are read here. Deflated entries
    /// are inflated with zlib when it is available.
    static func entry(_ data: Data, named wanted: String) throws -> Data {
        let bytes = [UInt8](data)
        var offset = 0
        while offset + 30 <= bytes.count {
            guard bytes[offset] == 0x50, bytes[offset + 1] == 0x4b, bytes[offset + 2] == 0x03, bytes[offset + 3] == 0x04 else {
                break
            }
            let flags = int16(bytes, offset + 6)
            let method = int16(bytes, offset + 8)
            let compressed = int32(bytes, offset + 18)
            let nameLength = int16(bytes, offset + 26)
            let extraLength = int16(bytes, offset + 28)
            let nameStart = offset + 30
            guard nameStart + nameLength + extraLength <= bytes.count else { break }
            let name = String(decoding: bytes[nameStart..<(nameStart + nameLength)], as: UTF8.self)
            let payloadStart = nameStart + nameLength + extraLength
            if flags & 0x08 != 0 {
                throw LightError("Zip entry \(name) stores its size after the data, which this reader does not unpack")
            }
            guard payloadStart + compressed <= bytes.count else { break }
            let payload = Data(bytes[payloadStart..<(payloadStart + compressed)])
            if name == wanted || name.hasSuffix("/\(wanted)") {
                switch method {
                case 0: return payload
                case 8: return try unzip(data, wanted)
                default: throw LightError("Zip entry \(name) uses compression method \(method)")
                }
            }
            offset = payloadStart + compressed
        }
        throw LightError("Archive has no \(wanted)")
    }

    static func names(_ data: Data) -> [String] {
        let bytes = [UInt8](data)
        var offset = 0
        var names: [String] = []
        while offset + 30 <= bytes.count {
            guard bytes[offset] == 0x50, bytes[offset + 1] == 0x4b, bytes[offset + 2] == 0x03, bytes[offset + 3] == 0x04 else { break }
            let method = int16(bytes, offset + 8)
            let compressed = int32(bytes, offset + 18)
            let nameLength = int16(bytes, offset + 26)
            let extraLength = int16(bytes, offset + 28)
            let nameStart = offset + 30
            guard nameStart + nameLength <= bytes.count else { break }
            let name = String(decoding: bytes[nameStart..<(nameStart + nameLength)], as: UTF8.self)
            if !name.hasSuffix("/") { names.append(name) }
            let payloadStart = nameStart + nameLength + extraLength
            if method == 0 {
                offset = payloadStart + compressed
            } else {
                break
            }
        }
        if names.isEmpty || offset < bytes.count {
            return unzipNames(data) ?? names
        }
        return names
    }

    static func extract(_ data: Data) throws -> [String: Data] {
        let listed = names(data)
        var files: [String: Data] = [:]
        for name in listed {
            files[name] = try entry(data, named: name)
        }
        return files
    }

    /// Stored (uncompressed) zip of several files. Paths may contain slashes.
    static func archive(_ files: [(name: String, data: Data)]) -> Data {
        var locals = Data()
        var directory = Data()
        for (name, data) in files {
            let offset = UInt32(locals.count)
            let nameBytes = Array(name.utf8)
            var header = Data()
            header.append(contentsOf: [0x50, 0x4b, 0x03, 0x04])
            header.append(contentsOf: [20, 0])
            header.append(contentsOf: [0, 0])
            header.append(contentsOf: [0, 0])
            header.append(contentsOf: [0, 0, 0, 0])
            header.appendLE32(crc32(data))
            header.appendLE32(UInt32(data.count))
            header.appendLE32(UInt32(data.count))
            header.appendLE16(UInt16(nameBytes.count))
            header.appendLE16(0)
            header.append(contentsOf: nameBytes)
            header.append(data)
            locals.append(header)
            directory.append(contentsOf: [0x50, 0x4b, 0x01, 0x02])
            directory.append(contentsOf: [20, 0, 20, 0])
            directory.append(contentsOf: [0, 0, 0, 0, 0, 0, 0, 0])
            directory.appendLE32(crc32(data))
            directory.appendLE32(UInt32(data.count))
            directory.appendLE32(UInt32(data.count))
            directory.appendLE16(UInt16(nameBytes.count))
            directory.appendLE16(0)
            directory.appendLE16(0)
            directory.appendLE16(0)
            directory.appendLE16(0)
            directory.appendLE32(0)
            directory.appendLE32(offset)
            directory.append(contentsOf: nameBytes)
        }
        var end = Data()
        end.append(contentsOf: [0x50, 0x4b, 0x05, 0x06])
        end.append(contentsOf: [0, 0, 0, 0])
        end.appendLE16(UInt16(files.count))
        end.appendLE16(UInt16(files.count))
        end.appendLE32(UInt32(directory.count))
        end.appendLE32(UInt32(locals.count))
        end.appendLE16(0)
        var archive = locals
        archive.append(directory)
        archive.append(end)
        return archive
    }

    static func stored(name: String, data: Data) -> Data {
        var header = Data()
        let nameBytes = Array(name.utf8)
        header.append(contentsOf: [0x50, 0x4b, 0x03, 0x04])
        header.append(contentsOf: [20, 0])
        header.append(contentsOf: [0, 0])
        header.append(contentsOf: [0, 0])
        header.append(contentsOf: [0, 0, 0, 0])
        header.appendLE32(crc32(data))
        header.appendLE32(UInt32(data.count))
        header.appendLE32(UInt32(data.count))
        header.appendLE16(UInt16(nameBytes.count))
        header.appendLE16(0)
        header.append(contentsOf: nameBytes)
        header.append(data)
        var directory = Data()
        directory.append(contentsOf: [0x50, 0x4b, 0x01, 0x02])
        directory.append(contentsOf: [20, 0, 20, 0])
        directory.append(contentsOf: [0, 0, 0, 0, 0, 0, 0, 0])
        directory.appendLE32(crc32(data))
        directory.appendLE32(UInt32(data.count))
        directory.appendLE32(UInt32(data.count))
        directory.appendLE16(UInt16(nameBytes.count))
        directory.appendLE16(0)
        directory.appendLE16(0)
        directory.appendLE16(0)
        directory.appendLE16(0)
        directory.appendLE32(0)
        directory.appendLE32(0)
        directory.append(contentsOf: nameBytes)
        var end = Data()
        end.append(contentsOf: [0x50, 0x4b, 0x05, 0x06])
        end.append(contentsOf: [0, 0, 0, 0])
        end.appendLE16(1)
        end.appendLE16(1)
        end.appendLE32(UInt32(directory.count))
        end.appendLE32(UInt32(header.count))
        end.appendLE16(0)
        var archive = header
        archive.append(directory)
        archive.append(end)
        return archive
    }

    private static func int16(_ bytes: [UInt8], _ offset: Int) -> Int {
        Int(bytes[offset]) | (Int(bytes[offset + 1]) << 8)
    }

    private static func int32(_ bytes: [UInt8], _ offset: Int) -> Int {
        Int(bytes[offset]) | (Int(bytes[offset + 1]) << 8) | (Int(bytes[offset + 2]) << 16) | (Int(bytes[offset + 3]) << 24)
    }

    private static func crc32(_ data: Data) -> UInt32 {
        var crc: UInt32 = 0xffff_ffff
        for byte in data {
            crc ^= UInt32(byte)
            for _ in 0..<8 {
                let mask = (crc & 1) * 0xedb8_8320
                crc = (crc >> 1) ^ mask
            }
        }
        return ~crc
    }

    private static func unzipNames(_ data: Data) -> [String]? {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID().uuidString).zip")
        do { try data.write(to: url) } catch { return nil }
        defer { try? FileManager.default.removeItem(at: url) }
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/usr/bin/unzip")
        task.arguments = ["-Z1", url.path]
        let pipe = Pipe()
        task.standardOutput = pipe
        do { try task.run() } catch { return nil }
        task.waitUntilExit()
        let output = pipe.fileHandleForReading.readDataToEndOfFile()
        guard task.terminationStatus == 0 else { return nil }
        let text = String(decoding: output, as: UTF8.self)
        return text.split(whereSeparator: \.isNewline).map(String.init).filter { !$0.isEmpty && !$0.hasSuffix("/") }
    }

    private static func unzip(_ data: Data, _ wanted: String) throws -> Data {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID().uuidString).gdtf")
        try data.write(to: url)
        defer { try? FileManager.default.removeItem(at: url) }
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/usr/bin/unzip")
        task.arguments = ["-p", url.path, wanted]
        let outputURL = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID().uuidString).out")
        FileManager.default.createFile(atPath: outputURL.path, contents: nil)
        let handle = try FileHandle(forWritingTo: outputURL)
        task.standardOutput = handle
        try task.run()
        task.waitUntilExit()
        try handle.close()
        defer { try? FileManager.default.removeItem(at: outputURL) }
        let output = try Data(contentsOf: outputURL)
        guard task.terminationStatus == 0, !output.isEmpty else {
            throw LightError("Could not unzip \(wanted)")
        }
        return output
    }
}

private extension Data {
    mutating func appendLE32(_ value: UInt32) {
        append(UInt8(value & 0xff))
        append(UInt8((value >> 8) & 0xff))
        append(UInt8((value >> 16) & 0xff))
        append(UInt8((value >> 24) & 0xff))
    }
}
