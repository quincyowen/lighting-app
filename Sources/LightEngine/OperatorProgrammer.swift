import Foundation

/// RGB and HSB writes for the programmer. Cell attributes such as `red-1` count as red.
public enum ColorMix {
    /// The color role of an attribute name, or nil when it is not a mix channel.
    public static func role(_ attribute: String) -> String? {
        let token = attribute.lowercased().split { $0 == "-" || $0 == " " || $0 == "_" }.first.map(String.init) ?? ""
        switch token {
        case "red", "green", "blue", "cyan", "magenta", "yellow", "white", "amber", "uv":
            return token
        default:
            return nil
        }
    }

    /// Programmer levels for the attributes a fixture actually has.
    /// White, amber, and UV go to zero when a mix channel is written, so the picked color is what the fixture shows.
    public static func levels(red: Double, green: Double, blue: Double, attributes: [String]) -> [String: Double] {
        let red = clamp01(red)
        let green = clamp01(green)
        let blue = clamp01(blue)
        var result: [String: Double] = [:]
        var wroteMix = false
        for attribute in attributes {
            guard let role = role(attribute) else { continue }
            switch role {
            case "red":
                result[attribute] = red
                wroteMix = true
            case "green":
                result[attribute] = green
                wroteMix = true
            case "blue":
                result[attribute] = blue
                wroteMix = true
            case "cyan":
                result[attribute] = 1 - red
                wroteMix = true
            case "magenta":
                result[attribute] = 1 - green
                wroteMix = true
            case "yellow":
                result[attribute] = 1 - blue
                wroteMix = true
            default:
                break
            }
        }
        guard wroteMix else { return result }
        for attribute in attributes {
            guard let role = role(attribute) else { continue }
            if role == "white" || role == "amber" || role == "uv" {
                result[attribute] = 0
            }
        }
        return result
    }
}

extension Engine {
    /// Writes every intensity channel on the targets. A pixel bar's `dimmer-1` channels are included.
    @discardableResult
    public func setProgrammerIntensity(targets: [String], level: Double) -> [String] {
        let value = clamp01(level)
        var written: [String] = []
        for fixture in resolveTargets(targets) {
            var hit = false
            for channel in channels(of: fixture) where channel.kind == .intensity {
                if trySetProgrammer(fixture: fixture, attribute: channel.attribute, value: value) {
                    hit = true
                }
            }
            if hit { written.append(fixture) }
        }
        if !written.isEmpty { setProgrammerEnabled(true) }
        return written
    }

    /// Writes RGB or CMY programmer values for the targets. Fixtures with no mix channels are skipped.
    @discardableResult
    public func setProgrammerColor(targets: [String], red: Double, green: Double, blue: Double) -> [String] {
        var written: [String] = []
        for fixture in resolveTargets(targets) {
            let names = channels(of: fixture).map(\.attribute)
            let mix = ColorMix.levels(red: red, green: green, blue: blue, attributes: names)
            guard !mix.isEmpty else { continue }
            var hit = false
            for (attribute, value) in mix {
                if trySetProgrammer(fixture: fixture, attribute: attribute, value: value) {
                    hit = true
                }
            }
            if hit { written.append(fixture) }
        }
        if !written.isEmpty { setProgrammerEnabled(true) }
        return written
    }
}
