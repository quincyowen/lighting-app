import Foundation

public enum PaletteLook {
    public static func colors(_ hexes: [String]) -> [[Int]] {
        var result: [[Int]] = []
        var seen: Set<String> = []
        
        for hex in hexes {
            guard let rgb = HexColorParse.parse(hex) else {
                continue
            }
            
            let hexString = HexColorParse.hex(rgb)
            if seen.contains(hexString) {
                continue
            }
            
            seen.insert(hexString)
            result.append(rgb)
        }
        
        return result
    }
    
    public static func assign(count: Int, colors: [[Int]], mode: String) -> [[Int]] {
        if count <= 0 || colors.isEmpty {
            return []
        }
        
        let k = colors.count
        var result: [[Int]] = []
        
        for i in 0..<count {
            let colorIndex: Int
            if mode == "blocks" {
                colorIndex = i * k / count
            } else {
                colorIndex = i % k
            }
            result.append(colors[colorIndex])
        }
        
        return result
    }
}

extension Engine {
    @discardableResult public func applyPalette(_ hexes: [String], targets: [String], mode: String = "alternate") -> [String] {
        let palette = PaletteLook.colors(hexes)
        let fixtures = resolveTargets(targets).filter { fixture in
            channels(of: fixture).contains { channel in
                channel.attribute == "red"
            }
        }
        
        let chosen = PaletteLook.assign(count: fixtures.count, colors: palette, mode: mode)
        
        var result: [String] = []
        
        for (i, fixture) in fixtures.enumerated() {
            guard i < chosen.count else { break }
            let c = chosen[i]
            
            trySetProgrammer(fixture: fixture, attribute: "red", value: Double(c[0]) / 255)
            trySetProgrammer(fixture: fixture, attribute: "green", value: Double(c[1]) / 255)
            trySetProgrammer(fixture: fixture, attribute: "blue", value: Double(c[2]) / 255)
            
            // Set white and amber to 0
            trySetProgrammer(fixture: fixture, attribute: "white", value: 0)
            trySetProgrammer(fixture: fixture, attribute: "amber", value: 0)
            
            let hexColor = HexColorParse.hex(c)
            result.append("\(fixture)=\(hexColor)")
        }
        
        if !result.isEmpty {
            setProgrammerEnabled(true)
        }
        
        return result
    }
}