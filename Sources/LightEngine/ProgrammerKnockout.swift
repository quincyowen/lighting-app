import Foundation

public enum ProgrammerKnockout {
    public static func fixture(of key: String) -> String {
        if let dotIndex = key.firstIndex(of: ".") {
            return String(key[..<dotIndex])
        }
        return key
    }
    
    public static func knockout(_ values: [String: Double], fixtures: Set<String>) -> [String: Double] {
        return values.filter { key, _ in
            let fixtureName = fixture(of: key)
            return !fixtures.contains(fixtureName)
        }
    }
    
    public static func keepOnly(_ values: [String: Double], fixtures: Set<String>) -> [String: Double] {
        return values.filter { key, _ in
            let fixtureName = fixture(of: key)
            return fixtures.contains(fixtureName)
        }
    }
    
    public static func fixtures(in values: [String: Double]) -> [String] {
        let fixtures = Set(values.keys.compactMap { key in
            fixture(of: key)
        })
        return Array(fixtures).sorted()
    }
}