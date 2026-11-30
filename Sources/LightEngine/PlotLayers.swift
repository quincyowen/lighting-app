import Foundation

public struct PlotLayer: Equatable {
    public var name: String
    public var visible: Bool
    public var locked: Bool
    public init(name: String, visible: Bool, locked: Bool) {
        self.name = name
        self.visible = visible
        self.locked = locked
    }
}

public enum PlotLayers {
    /// items: item name → layer name.
    public static func visible(_ items: [String: String], layers: [PlotLayer]) -> [String] {
        var result: [String] = []
        
        for (itemName, layerName) in items {
            // Find the layer for this item
            let layer = layers.first { $0.name == layerName }
            
            // If layer exists and is visible, or if layer doesn't exist (defaults to visible)
            if let layer = layer, layer.visible || layerName.isEmpty {
                result.append(itemName)
            } else if layer == nil {
                result.append(itemName)
            }
        }
        
        return result.sorted()
    }
    
    public static func selectable(_ items: [String: String], layers: [PlotLayer]) -> [String] {
        var result: [String] = []
        
        for (itemName, layerName) in items {
            // Find the layer for this item
            let layer = layers.first { $0.name == layerName }
            
            // If layer exists and is visible and not locked, or if layer doesn't exist (defaults to visible and unlocked)
            if let layer = layer {
                if layer.visible && !layer.locked {
                    result.append(itemName)
                }
            } else {
                // Items with no matching layer are considered visible and unlocked
                result.append(itemName)
            }
        }
        
        return result.sorted()
    }
    
    public static func drawOrder(_ items: [String: String], layers: [PlotLayer]) -> [String] {
        var result: [String] = []
        
        for (itemName, layerName) in items {
            // Find the layer for this item
            let layer = layers.first { $0.name == layerName }
            
            // If layer exists and is visible, or if layer doesn't exist (defaults to visible)
            if let layer = layer, layer.visible || layerName.isEmpty {
                result.append(itemName)
            } else if layer == nil {
                result.append(itemName)
            }
        }
        
        return result.sorted { itemName1, itemName2 in
            // Get the layer index for each item
            let layer1 = layers.first { $0.name == items[itemName1] }
            let layer2 = layers.first { $0.name == items[itemName2] }
            
            // If layer doesn't exist, use -1 as index (drawn first)
            let index1 = layer1?.name == nil ? -1 : layers.firstIndex(of: layer1!) ?? -1
            let index2 = layer2?.name == nil ? -1 : layers.firstIndex(of: layer2!) ?? -1
            
            // Sort by layer index first, then by item name
            if index1 != index2 {
                return index1 < index2
            } else {
                return itemName1 < itemName2
            }
        }
    }
}