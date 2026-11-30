import Foundation

public enum ZOrder {
    /// order is back-to-front (index 0 is drawn first).
    public static func forward(_ order: [String], selected: Set<String>) -> [String] {
        guard order.count >= 2 else { return order }
        
        var a = order
        for i in (0..<a.count - 1).reversed() {
            if selected.contains(a[i]) && !selected.contains(a[i + 1]) {
                a.swapAt(i, i + 1)
            }
        }
        return a
    }
    
    public static func backward(_ order: [String], selected: Set<String>) -> [String] {
        guard order.count >= 2 else { return order }
        
        var a = order
        for i in 1..<a.count {
            if selected.contains(a[i]) && !selected.contains(a[i - 1]) {
                a.swapAt(i, i - 1)
            }
        }
        return a
    }
    
    public static func toFront(_ order: [String], selected: Set<String>) -> [String] {
        guard !order.isEmpty else { return [] }
        
        let unselected = order.filter { !selected.contains($0) }
        let selectedItems = order.filter { selected.contains($0) }
        return unselected + selectedItems
    }
    
    public static func toBack(_ order: [String], selected: Set<String>) -> [String] {
        guard !order.isEmpty else { return [] }
        
        let selectedItems = order.filter { selected.contains($0) }
        let unselected = order.filter { !selected.contains($0) }
        return selectedItems + unselected
    }
}