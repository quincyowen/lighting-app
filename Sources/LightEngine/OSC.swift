import Foundation

public enum OSCArgument: Equatable {
    case int(Int32)
    case float(Double)
    case string(String)
    case bool(Bool)
}

public struct OSCMessage: Equatable {
    public var address: String
    public var arguments: [OSCArgument]

    public init(address: String, arguments: [OSCArgument] = []) {
        self.address = address
        self.arguments = arguments
    }
}

public enum OSC {
    public static func encode(_ message: OSCMessage) -> Data {
        var data = oscString(message.address)
        var tags = ","
        var payload = Data()
        for argument in message.arguments {
            switch argument {
            case .int(let value):
                tags.append("i")
                payload.appendBE32(UInt32(bitPattern: value))
            case .float(let value):
                tags.append("f")
                payload.appendBE32(floatBits(value))
            case .string(let value):
                tags.append("s")
                payload.append(oscString(value))
            case .bool(let value):
                tags.append(value ? "T" : "F")
            }
        }
        data.append(oscString(tags))
        data.append(payload)
        return data
    }

    public static func decode(_ data: Data) -> [OSCMessage] {
        if data.count >= 16, Array(data.prefix(8)) == Array("#bundle\0".utf8) {
            return decodeBundle(data)
        }
        guard let message = decodeOne(data) else { return [] }
        return [message]
    }

    private static func decodeBundle(_ data: Data) -> [OSCMessage] {
        var offset = 16
        var messages: [OSCMessage] = []
        while offset + 4 <= data.count {
            let size = Int(data.readBE32(offset))
            offset += 4
            guard size > 0, offset + size <= data.count else { break }
            let slice = Data(data[offset..<(offset + size)])
            messages.append(contentsOf: decode(slice))
            offset += size
        }
        return messages
    }

    private static func decodeOne(_ data: Data) -> OSCMessage? {
        var offset = 0
        guard let address = readString(data, &offset), address.hasPrefix("/") else { return nil }
        guard let tags = readString(data, &offset), tags.hasPrefix(",") else { return nil }
        var arguments: [OSCArgument] = []
        for tag in tags.dropFirst() {
            switch tag {
            case "i":
                guard offset + 4 <= data.count else { return nil }
                let raw = Int32(bitPattern: data.readBE32(offset))
                offset += 4
                arguments.append(.int(raw))
            case "f":
                guard offset + 4 <= data.count else { return nil }
                arguments.append(.float(floatValue(data.readBE32(offset))))
                offset += 4
            case "s":
                guard let string = readString(data, &offset) else { return nil }
                arguments.append(.string(string))
            case "T":
                arguments.append(.bool(true))
            case "F":
                arguments.append(.bool(false))
            default:
                return nil
            }
        }
        return OSCMessage(address: address, arguments: arguments)
    }

    private static func oscString(_ text: String) -> Data {
        var data = Data(text.utf8)
        data.append(0)
        while data.count % 4 != 0 { data.append(0) }
        return data
    }

    private static func readString(_ data: Data, _ offset: inout Int) -> String? {
        let start = offset
        while offset < data.count && data[offset] != 0 { offset += 1 }
        guard offset < data.count else { return nil }
        let bytes = Array(data[start..<offset])
        offset += 1
        let consumed = offset - start
        offset = start + ((consumed + 3) & ~3)
        if offset > data.count { return nil }
        return String(bytes: bytes, encoding: .utf8) ?? ""
    }

    private static func floatBits(_ value: Double) -> UInt32 {
        Float(value).bitPattern
    }

    private static func floatValue(_ bits: UInt32) -> Double {
        Double(Float(bitPattern: bits))
    }
}

extension Data {
    mutating func appendBE32(_ value: UInt32) {
        append(UInt8((value >> 24) & 0xFF))
        append(UInt8((value >> 16) & 0xFF))
        append(UInt8((value >> 8) & 0xFF))
        append(UInt8(value & 0xFF))
    }
}
