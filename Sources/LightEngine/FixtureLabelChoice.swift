import Foundation

public enum FixtureLabelMode: String, CaseIterable {
    case none
    case name
    case address
    case id
    case auto
}

public enum FixtureLabelChoice {
    public static func addressText(universe: Int, address: Int) -> String {
        if universe < 1 || address < 1 || address > 512 {
            return "unpatched"
        }
        return "\(universe).\(String(format: "%03d", address))"
    }
    
    public static func label(mode: FixtureLabelMode, name: String, id: String, universe: Int, address: Int, pixelSize: Double, selected: Bool) -> String? {
        let display = name.trimmingCharacters(in: .whitespaces)
        let actualId = display.isEmpty ? id : display
        
        switch mode {
        case .none:
            return nil
        case .name:
            return actualId
        case .address:
            return addressText(universe: universe, address: address)
        case .id:
            return id
        case .auto:
            if selected {
                return actualId
            }
            if pixelSize < 6 {
                return nil
            } else if pixelSize < 14 {
                return id
            } else {
                return actualId
            }
        }
    }
}