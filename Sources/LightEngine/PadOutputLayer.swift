import Foundation

public struct PadOutputLayer: Equatable {
    public var enabled: Bool
    public var fixtureIDs: [String]   // one per pad cell, row-major; "" = no fixture in that cell
    public var intensities: [Double]  // one per pad cell, 0...1
    public var colors: [PadRGB]       // one per pad cell
    public var master: Double
    public var mode: PadMergeMode
    public var writesColor: Bool
    public init(fixtureIDs: [String]) {
        self.enabled = false; self.fixtureIDs = fixtureIDs; self.intensities = []; self.colors = []
        self.master = 1; self.mode = .htp; self.writesColor = false
    }
    public func apply(to levels: inout [FixtureAttribute: Double]) {
        guard enabled else { return }
        for (i, id) in fixtureIDs.enumerated() where !id.isEmpty {
            let p = i < intensities.count ? intensities[i] : 0
            let key = FixtureAttribute(fixture: id, attribute: "dimmer")
            let base = levels[key] ?? 0
            levels[key] = PadLayerMerge.merge(base: [base], pad: [p], master: master, mode: mode)[0]
            if writesColor && p > 0 && i < colors.count {
                levels[FixtureAttribute(fixture: id, attribute: "red")] = colors[i].r
                levels[FixtureAttribute(fixture: id, attribute: "green")] = colors[i].g
                levels[FixtureAttribute(fixture: id, attribute: "blue")] = colors[i].b
            }
        }
    }
}