import Foundation

/// Colors the live effect pad paints with.
///
/// Saved Design favorites come first. Presets that are actually recalled on the
/// palette layer add their stored color after that. Duplicates drop out. When
/// the show has neither, the pad uses the same six swatches as the Design color buttons.
public enum ShowPalette {
    public static let stageDefaults: [PadRGB] = [
        PadRGB(1, 1, 1),
        PadRGB(1, 0.1, 0.1),
        PadRGB(1, 0.55, 0.1),
        PadRGB(1, 0.9, 0.2),
        PadRGB(0.1, 0.8, 0.3),
        PadRGB(0.2, 0.4, 1),
    ]

    public static func colors(favorites: [String], presets: [Preset], activePresetIDs: Set<String>) -> [PadRGB] {
        var out: [PadRGB] = []
        func append(_ color: PadRGB) {
            if !out.contains(color) { out.append(color) }
        }
        for hex in favorites {
            if let color = rgb(hex) { append(color) }
        }
        for preset in presets where activePresetIDs.contains(preset.id) {
            if let color = color(of: preset) { append(color) }
        }
        return out.isEmpty ? stageDefaults : out
    }

    public static func rgb(_ text: String) -> PadRGB? {
        guard let parsed = HexColorParse.parse(text), parsed.count == 3 else { return nil }
        return PadRGB(Double(parsed[0]) / 255, Double(parsed[1]) / 255, Double(parsed[2]) / 255)
    }

    private static func color(of preset: Preset) -> PadRGB? {
        let bags = Array(preset.fixtureValues.values) + Array(preset.groupValues.values)
        for bag in bags {
            let red = bag["red"]
            let green = bag["green"]
            let blue = bag["blue"]
            guard red != nil || green != nil || blue != nil else { continue }
            if red?.release == true && green?.release == true && blue?.release == true { continue }
            func channel(_ cell: CueCell?) -> Double {
                guard let cell, !cell.release else { return 0 }
                return min(1, max(0, cell.value))
            }
            return PadRGB(channel(red), channel(green), channel(blue))
        }
        for effect in preset.effects {
            for hex in effect.colors {
                if let color = rgb(hex) { return color }
            }
        }
        return nil
    }
}
