import Foundation

extension Engine {
    @discardableResult public func setColor(targets: [String], hex: String) throws -> [String] {
        guard let rgb = HexColorParse.parse(hex) else {
            throw LightError("Not a color: \(hex)")
        }
        
        let resolvedTargets = resolveTargets(targets)
        var result: [String] = []
        
        for f in resolvedTargets {
            let red = Double(rgb[0]) / 255
            let green = Double(rgb[1]) / 255
            let blue = Double(rgb[2]) / 255
            
            let redSet = trySetProgrammer(fixture: f, attribute: "red", value: red)
            let greenSet = trySetProgrammer(fixture: f, attribute: "green", value: green)
            let blueSet = trySetProgrammer(fixture: f, attribute: "blue", value: blue)
            
            if redSet || greenSet || blueSet {
                // Set white, amber and uv to 0
                _ = trySetProgrammer(fixture: f, attribute: "white", value: 0)
                _ = trySetProgrammer(fixture: f, attribute: "amber", value: 0)
                _ = trySetProgrammer(fixture: f, attribute: "uv", value: 0)
                
                result.append(f)
            }
        }
        
        if !result.isEmpty {
            setProgrammerEnabled(true)
        }
        
        return result
    }
}