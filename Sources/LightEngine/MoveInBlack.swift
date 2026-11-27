public struct MIBFixture: Equatable {
    public var id: String
    public var currentDimmer: Double
    public var nextDimmer: Double
    public var darkSince: Double?   // time the dimmer reached 0, nil if it is lit
    public init(id: String, currentDimmer: Double, nextDimmer: Double, darkSince: Double?) {
        self.id = id
        self.currentDimmer = currentDimmer
        self.nextDimmer = nextDimmer
        self.darkSince = darkSince
    }
}

public enum MoveInBlack {
    public static func prepositionIDs(_ fixtures: [MIBFixture], now: Double, delay: Double) -> [String] {
        return fixtures
            .filter { $0.currentDimmer == 0 && $0.nextDimmer > 0 && $0.darkSince != nil && now - $0.darkSince! >= delay }
            .map { $0.id }
            .sorted()
    }
    
    public static func earlyStart(goTime: Double, moveTime: Double, darkSince: Double) -> Double? {
        let start = goTime - moveTime
        return start >= darkSince ? start : nil
    }
}