import Foundation

public enum UniversalPreset {
    public static func resolve(fixtureTypes: [String: String], perType: [String: [String: Double]], perFixture: [String: [String: Double]]) -> [String: [String: Double]] {
        var result: [String: [String: Double]] = [:]
        
        for (id, type) in fixtureTypes {
            var values: [String: Double] = perType[type] ?? [:]
            
            if let fixtureValues = perFixture[id] {
                for (property, value) in fixtureValues {
                    values[property] = value
                }
            }
            
            if !values.isEmpty {
                result[id] = values
            }
        }
        
        return result
    }
    
    public static func newlyCovered(fixtureTypes: [String: String], perType: [String: [String: Double]], perFixture: [String: [String: Double]]) -> [String] {
        var covered: [String] = []
        
        for (id, type) in fixtureTypes {
            if perFixture[id] == nil, let typeValues = perType[type], !typeValues.isEmpty {
                covered.append(id)
            }
        }
        
        return covered.sorted()
    }
}