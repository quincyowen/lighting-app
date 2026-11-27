import Foundation

public enum PadRecord {
    public static func cueValues(_ layer: PadOutputLayer, threshold: Double = 0.001) -> [String: [String: Double]]
    {
        var out: [String: [String: Double]] = [:]
        let m = min(1, max(0, layer.master))
        
        for (i, id) in layer.fixtureIDs.enumerated() where !id.isEmpty {
            let p = (i < layer.intensities.count ? layer.intensities[i] : 0) * m
            if p < threshold {
                continue
            }
            
            var vals: [String: Double] = ["dimmer": min(1, p)]
            
            if layer.writesColor && i < layer.colors.count {
                vals["red"] = layer.colors[i].r
                vals["green"] = layer.colors[i].g
                vals["blue"] = layer.colors[i].b
            }
            
            out[id] = vals
        }
        
        return out
    }
}