import Foundation

public struct LRUCache<Value> {
    /// capacity below 1 is treated as 1.
    public init(capacity: Int) {
        self._capacity = max(1, capacity)
        self.order = []
        self.values = [:]
    }
    
    public var capacity: Int {
        return _capacity
    }
    public var count: Int {
        return order.count
    }
    /// Keys from most to least recently used.
    public var keys: [String] {
        return order
    }
    /// Value for key, and marks the key most recently used. nil if missing.
    public mutating func get(_ key: String) -> Value? {
        guard let value = values[key] else {
            return nil
        }
        
        // Move key to front (most recent)
        order.removeAll { $0 == key }
        order.insert(key, at: 0)
        
        return value
    }
    
    /// Insert or update, mark most recently used. Returns the evicted key when an insert went over capacity, else nil.
    @discardableResult public mutating func set(_ key: String, _ value: Value) -> String? {
        if values[key] != nil {
            // Key exists, update value and move to front
            values[key] = value
            order.removeAll { $0 == key }
            order.insert(key, at: 0)
            return nil
        } else {
            // New key, insert at front
            values[key] = value
            order.insert(key, at: 0)
            
            // Check if we need to evict
            if order.count > _capacity {
                let lastKey = order.removeLast()
                values.removeValue(forKey: lastKey)
                return lastKey
            }
            return nil
        }
    }
    
    public mutating func remove(_ key: String) {
        order.removeAll { $0 == key }
        values.removeValue(forKey: key)
    }
    
    private var _capacity: Int
    private var order: [String]
    private var values: [String: Value]
}