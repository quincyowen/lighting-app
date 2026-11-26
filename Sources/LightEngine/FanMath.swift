public enum FanOrder: String, CaseIterable, Codable { case leftToRight, rightToLeft, topToBottom, bottomToTop, nameAscending, nameDescending, byAddress }

public enum FanShape: String, CaseIterable, Codable {
    case linear, fromCenter, toCenter
}

public enum FanMath {
    /// Returns fixture ids in fanning order. `fixtures` is in show (patch) order.
    public static func order(_ fixtures: [Fixture], by order: FanOrder) -> [String] {
        switch order {
        case .leftToRight:
            return orderFixtures(fixtures) { $0.stageX }
        case .rightToLeft:
            return orderFixtures(fixtures) { $0.stageX.map { -$0 } }
        case .topToBottom:
            return orderFixtures(fixtures) { $0.stageY }
        case .bottomToTop:
            return orderFixtures(fixtures) { $0.stageY.map { -$0 } }
        case .nameAscending:
            return orderFixtures(fixtures) { $0.name }
        case .nameDescending:
            return orderFixtures(fixtures, ascending: false) { $0.name }
        case .byAddress:
            return orderFixturesByAddress(fixtures)
        }
    }
    
    private static func orderFixtures<T: Comparable>(_ fixtures: [Fixture], ascending: Bool = true, sortKey key: (Fixture) -> T?) -> [String] {
        // Create array of (fixture, index) pairs to maintain stable sorting
        var indexedFixtures = fixtures.enumerated().map { (fixture: $0.element, index: $0.offset) }
        
        // Sort by the key and then by original index for ties
        indexedFixtures.sort { fixture1, fixture2 in
            let key1 = key(fixture1.fixture)
            let key2 = key(fixture2.fixture)
            
            // Handle nil values - they should always go last (in all cases)
            if key1 == nil && key2 == nil {
                return fixture1.index < fixture2.index  // Keep show order for ties
            } else if key1 == nil {
                // key2 is not nil, so key2 goes first (nils last)
                return false
            } else if key2 == nil {
                // key1 is not nil, so key1 goes first (nils last) 
                return true
            }
            
            // Both are not nil - compare normally
            if key1! == key2! {
                return fixture1.index < fixture2.index  // Keep show order for ties
            }
            
            // For strings specifically, use localizedStandardCompare for proper alphabetical ordering
            if let string1 = key1 as? String, let string2 = key2 as? String {
                let comparison = string1.localizedStandardCompare(string2)
                return ascending ? comparison == .orderedAscending : comparison == .orderedDescending
            }
            
            return ascending ? key1! < key2! : key1! > key2!
        }
        
        return indexedFixtures.map { $0.fixture.id }
    }
    
    private static func orderFixturesByAddress(_ fixtures: [Fixture]) -> [String] {
        // Create array of (fixture, index) pairs to maintain stable sorting
        var indexedFixtures = fixtures.enumerated().map { (fixture: $0.element, index: $0.offset) }
        
        // Sort by universe and address and then by original index for ties
        indexedFixtures.sort { fixture1, fixture2 in
            let addr1 = (fixture1.fixture.universe, fixture1.fixture.address)
            let addr2 = (fixture2.fixture.universe, fixture2.fixture.address)
            
            if addr1 == addr2 {
                return fixture1.index < fixture2.index  // Keep show order for ties
            }
            
            return addr1 < addr2
        }
        
        return indexedFixtures.map { $0.fixture.id }
    }
    
    public static func values(count: Int, start: Double, end: Double, shape: FanShape) -> [Double] {
        // Handle edge cases
        if count < 1 {
            return []
        }
        
        // Clamp start and end to 0...1 first
        let clampedStart = max(0, min(1, start))
        let clampedEnd = max(0, min(1, end))
        
        // Special case for single value
        if count == 1 {
            return [clampedStart]
        }
        
        var result: [Double] = []
        
        switch shape {
        case .linear:
            for i in 0..<count {
                let value = clampedStart + (clampedEnd - clampedStart) * Double(i) / Double(count - 1)
                result.append(value)
            }
            
        case .fromCenter:
            let c = Double(count - 1) / 2.0
            for i in 0..<count {
                let d = abs(Double(i) - c) / c
                let value = clampedStart + (clampedEnd - clampedStart) * d
                result.append(value)
            }
            
        case .toCenter:
            let c = Double(count - 1) / 2.0
            for i in 0..<count {
                let d = abs(Double(i) - c) / c
                let value = clampedEnd + (clampedStart - clampedEnd) * d
                result.append(value)
            }
        }
        
        return result
    }
    
    /// `defined` maps a position in fanning order (0-based) to a value. Needs at least 2 valid defined positions.
    public static func interpolate(count: Int, defined: [Int: Double]) -> [Double] {
        // If count < 1, or fewer than 2 valid defined positions remain, return []
        if count < 1 || defined.count < 2 {
            return []
        }
        
        // Filter and clamp defined values to 0...1
        var validDefined = [(Int, Double)]()
        for (position, value) in defined {
            // Ignore keys outside 0..<count
            if position >= 0 && position < count {
                // Clamp every defined value to 0...1
                let clampedValue = max(0, min(1, value))
                validDefined.append((position, clampedValue))
            }
        }
        
        // If fewer than 2 valid defined positions remain after filtering, return []
        if validDefined.count < 2 {
            return []
        }
        
        // Sort by position
        validDefined.sort { $0.0 < $1.0 }
        
        // Create result array
        var result = Array(repeating: 0.0, count: count)
        
        // Handle positions before first defined point - take the first defined value
        let firstPosition = validDefined[0].0
        for i in 0..<firstPosition {
            result[i] = validDefined[0].1
        }
        
        // Handle positions after last defined point - take the last defined value
        let lastPosition = validDefined.last!.0
        for i in (lastPosition + 1)..<count {
            result[i] = validDefined.last!.1
        }
        
        // Fill in between defined points with linear interpolation
        for i in 0..<(validDefined.count - 1) {
            let pos1 = validDefined[i].0
            let value1 = validDefined[i].1
            let pos2 = validDefined[i + 1].0
            let value2 = validDefined[i + 1].1
            
            // Linear interpolation between pos1 and pos2
            for j in (pos1 + 1)..<pos2 {
                let t = Double(j - pos1) / Double(pos2 - pos1)
                result[j] = value1 + t * (value2 - value1)
            }
        }
        
        // Set defined positions to their exact values
        for (position, value) in validDefined {
            result[position] = value
        }
        
        return result
    }
}