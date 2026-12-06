import Foundation

/// One Lightkey capability setting: a DMX range and its parameters (gobo id, wheel colour, strobe mode).
struct LightkeySetting {
    var from: Int
    var to: Int
    var params: [String: Any]

    var middle: Double { Double(from + to) / 2 / 255 }
}

/// Where each Lightkey feature lands in one imported fixture mode.
struct LightkeyModeMap {
    /// Fixture-wide features: "dimmer", "red", "pan", "zoom", "gobo0", "colorwheel0", ...
    var global: [String: String] = [:]
    /// Per-beam colour and dimmer channels, keyed by Lightkey's 0-based beam index.
    var beams: [Int: [String: String]] = [:]
    /// 0-based Lightkey channel to our attribute name.
    var channels: [Int: String] = [:]
    /// Capability settings by attribute.
    var settings: [String: [LightkeySetting]] = [:]
    /// Zoom beam angles in degrees, when the profile gives them.
    var zoomAngles: (min: Double, max: Double)?
    /// Capabilities that cover several beam ranges and were mapped fixture-wide.
    var multiRangeBeams = 0
}

/// What the importer approximated or left out, counted for the import summary.
struct LightkeyImportStats {
    var positionsApproximated = 0
    var strobesApproximated = 0
    var colorWheelsMatched = 0
    var extraSegmentsSkipped = 0
    var effectsMapped = 0
    var effectsSkipped = 0
    var skippedFeatures: [String: Int] = [:]
    var cuesWithSequence = 0

    mutating func skip(_ feature: String) {
        skippedFeatures[feature, default: 0] += 1
    }
}

/// Pure conversions for Lightkey project values. Field meanings were worked out from a user's own project file.
enum LightkeyValues {
    /// Preset files key fixtures by dashed upper-case UUID; the archive stores raw bytes. Both become plain lower-case hex.
    static func uuidKey(_ text: String) -> String {
        text.replacingOccurrences(of: "-", with: "").lowercased()
    }

    /// Lightkey stores DMX range ends as signed bytes, so 255 reads back as -1.
    static func dmxByte(_ value: Int) -> Int {
        value & 0xff
    }

    /// Lightkey packs a colour as 16-bit red, green, blue in one integer (red in the high word).
    static func unpackColor(_ packed: Int64) -> (red: Double, green: Double, blue: Double) {
        (
            Double((packed >> 32) & 0xffff) / 65535,
            Double((packed >> 16) & 0xffff) / 65535,
            Double(packed & 0xffff) / 65535
        )
    }

    /// Pan and tilt are radians from the centre. A fader of 0.5 is the centre of the fixture's range.
    static func angleToFader(radians: Double, rangeDegrees: Double) -> Double {
        guard radians.isFinite, rangeDegrees.isFinite, rangeDegrees > 0 else { return 0.5 }
        let degrees = radians * 180 / .pi
        return min(1, max(0, 0.5 + degrees / rangeDegrees))
    }

    /// A value inside one setting's DMX range, as a 0...1 channel level.
    static func level(in setting: LightkeySetting, fraction: Double) -> Double {
        let f = fraction.isFinite ? min(1, max(0, fraction)) : 0
        let low = Double(min(setting.from, setting.to))
        let high = Double(max(setting.from, setting.to))
        return (low + (high - low) * f) / 255
    }

    /// Zoom angle in degrees to a 0...1 level across the profile's beam angles.
    static func zoomLevel(degrees: Double, minAngle: Double, maxAngle: Double) -> Double? {
        guard degrees.isFinite, maxAngle > minAngle else { return nil }
        return min(1, max(0, (degrees - minAngle) / (maxAngle - minAngle)))
    }

    /// The colour-wheel slot whose colour is closest to the wanted RGB, by squared distance.
    static func nearestSlot(red: Double, green: Double, blue: Double, in settings: [LightkeySetting]) -> LightkeySetting? {
        var best: (LightkeySetting, Double)?
        for setting in settings {
            guard let hex = setting.params["color"] as? String, let rgb = hexRGB(hex) else { continue }
            let d = pow(rgb.0 - red, 2) + pow(rgb.1 - green, 2) + pow(rgb.2 - blue, 2)
            if best == nil || d < best!.1 { best = (setting, d) }
        }
        return best?.0
    }

    static func hexRGB(_ hex: String) -> (Double, Double, Double)? {
        let clean = hex.hasPrefix("#") ? String(hex.dropFirst()) : hex
        guard clean.count >= 6, let value = UInt32(clean.prefix(6), radix: 16) else { return nil }
        return (Double((value >> 16) & 0xff) / 255, Double((value >> 8) & 0xff) / 255, Double(value & 0xff) / 255)
    }

    /// Lightkey keyboard modifier flags (AppKit values) to a chord.
    static func chord(key: String, modifierFlags: Int) -> HotkeyChord {
        HotkeyChord(
            key: key,
            command: modifierFlags & (1 << 20) != 0,
            option: modifierFlags & (1 << 19) != 0,
            shift: modifierFlags & (1 << 17) != 0,
            control: modifierFlags & (1 << 18) != 0
        )
    }
}

/// Lightkey effect classes to the nearest built-in effect. Nil means there is no close match.
enum LightkeyEffects {
    static func kind(effectClass: Int, feature: String) -> CueEffectKind? {
        switch (effectClass, feature) {
        case (1000, "Color"): return .colorChase
        case (1000, "Intensity"): return .dimmerChase
        case (2000, "PanTilt"): return .moveCircle
        case (3000, "Intensity"): return .dimmerSine
        case (3000, "Color"): return .colorFade
        case (3000, "PanTilt"): return .movePanSweep
        case (6000, "Color"): return .colorRainbow
        case (6000, "Intensity"): return .dimmerPulse
        default: return nil
        }
    }

    /// Seconds per cycle to hertz. Lightkey leaves duration out when it is the default.
    static func speedHz(duration: Double?) -> Double {
        guard let duration, duration.isFinite, duration > 0 else { return 0.5 }
        return min(20, 1 / duration)
    }
}
