import Foundation

public enum NetworkLoad {
    /// Each ArtDmx packet is 576 bytes on the wire (530 Art-Net + 8 UDP + 20 IPv4 + 18 Ethernet).
    public static func artNetBitsPerSecond(universes: Int, fps: Double) -> Double {
        if universes <= 0 || fps <= 0 {
            return 0
        }
        return Double(universes) * fps * 576 * 8
    }
    
    /// "12.98 Mbit/s (13.0% of link)", plus " - too high" above 80%.
    public static func text(bitsPerSecond: Double, linkMbit: Double) -> String {
        let mbit = bitsPerSecond / 1_000_000
        if linkMbit <= 0 {
            return String(format: "%.2f Mbit/s", mbit)
        }
        let pct = mbit / linkMbit * 100
        var s = String(format: "%.2f Mbit/s (%.1f%% of link)", mbit, pct)
        if pct > 80 {
            s += " - too high"
        }
        return s
    }
}
