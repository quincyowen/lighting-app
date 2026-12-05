import Foundation
#if os(Linux) && canImport(FoundationEssentials)
import FoundationEssentials
#endif
#if os(Linux) && canImport(FoundationInternationalization)
import FoundationInternationalization
#endif

/// Text field style for fade and delay times: accepts "2.5", "2.5s", "1:30", "1:02:03".
/// Display keeps up to 3 decimals so a 0.25 s fade is not rounded when the field commits.
public struct TimeEntryStyle: ParseableFormatStyle {
    public init() {}

    public var parseStrategy: Strategy { Strategy() }

    public func format(_ value: Double) -> String {
        if value >= 60 && value == value.rounded() { return TimeEntry.format(value) }
        var text = String(format: "%.3f", value)
        while text.hasSuffix("0") { text.removeLast() }
        if text.hasSuffix(".") { text.removeLast() }
        return text + "s"
    }

    public struct Strategy: ParseStrategy {
        public init() {}
        public func parse(_ value: String) throws -> Double {
            guard let seconds = TimeEntry.parse(value) else { throw LightError("Not a time: \(value)") }
            return seconds
        }
    }
}

extension ConsoleCommand {
    /// Command-line numbers pick a fixture whose id is that number, otherwise the n-th patched fixture (1-based).
    public static func fixtureIDs(_ selection: ConsoleSelection, fixtures: [String]) -> [String] {
        var out: [String] = []
        for number in selection.ids {
            let id: String?
            if fixtures.contains(String(number)) {
                id = String(number)
            } else if number >= 1 && number <= fixtures.count {
                id = fixtures[number - 1]
            } else {
                id = nil
            }
            if let id, !out.contains(id) { out.append(id) }
        }
        return out
    }

    /// Same rules, but an explicit fixture number wins over patch order. An id that is the digits still wins over both.
    public static func fixtureIDs(_ selection: ConsoleSelection, fixtures: [Fixture]) -> [String] {
        var byNumber: [Int: String] = [:]
        for (index, fixture) in fixtures.enumerated() {
            let number = fixture.number > 0 ? fixture.number : index + 1
            if byNumber[number] == nil { byNumber[number] = fixture.id }
        }
        var out: [String] = []
        for number in selection.ids {
            let id: String?
            if fixtures.contains(where: { $0.id == String(number) }) {
                id = String(number)
            } else {
                id = byNumber[number]
            }
            if let id, !out.contains(id) { out.append(id) }
        }
        return out
    }
}
