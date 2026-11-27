import Foundation

public enum VirtualDimmer {
    public static func needsVirtual(attributes: Set<String>) -> Bool
    {
        !attributes.contains("dimmer") && (attributes.contains("red") || attributes.contains("green") || attributes.contains("blue"))
    }
    
    public static func rgb(_ rgb: [Double], dimmer: Double) -> [Double]
    {
        let d = min(1, max(0, dimmer))
        return rgb.map { min(1, max(0, $0)) * d }
    }
    
    public static func masterScale(master: Double, ignoresMaster: Bool) -> Double
    {
        ignoresMaster ? 1 : min(1, max(0, master))
    }
}