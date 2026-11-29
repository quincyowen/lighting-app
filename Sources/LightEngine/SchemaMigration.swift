import Foundation

public struct SchemaMigration {
    public typealias Step = ([String: Any]) throws -> [String: Any]
    public enum Failure: Error, Equatable {
        case tooNew(Int)
        case missingStep(Int)
    }
    
    private let current: Int
    private let steps: [Int: Step]
    
    /// steps[v] upgrades a version-v document to version v + 1.
    public init(current: Int, steps: [Int: Step]) {
        self.current = current
        self.steps = steps
    }
    
    public func version(of document: [String: Any]) -> Int {
        return document["schemaVersion"] as? Int ?? 1
    }
    
    public func migrate(_ document: [String: Any]) throws -> [String: Any] {
        var doc = document
        var v = version(of: doc)
        
        if v > current {
            throw Failure.tooNew(v)
        }
        
        while v < current {
            if let step = steps[v] {
                doc = try step(doc)
                v += 1
                doc["schemaVersion"] = v
            } else {
                throw Failure.missingStep(v)
            }
        }
        
        // Ensure the final version is set to current
        doc["schemaVersion"] = current
        return doc
    }
}