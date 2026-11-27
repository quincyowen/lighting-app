import Foundation

/// Builds the effect pad's output layer from stage-plot positions, so the pad drives real fixtures.
public enum PadStageMap {
    /// Fixture id -> [x, y] in 0...1. Placed fixtures use stageX/stageY. Unplaced fixtures are spread
    /// across the middle of the stage in patch order.
    public static func positions(_ fixtures: [Fixture]) -> [String: [Double]] {
        var out: [String: [Double]] = [:]
        let unplaced = fixtures.filter { $0.stageX == nil || $0.stageY == nil }
        for fixture in fixtures {
            if let x = fixture.stageX, let y = fixture.stageY { out[fixture.id] = [x, y] }
        }
        for (i, fixture) in unplaced.enumerated() {
            out[fixture.id] = [(Double(i) + 0.5) / Double(unplaced.count), 0.5]
        }
        return out
    }

    public static func layer(
        fixtures: [Fixture], cols: Int, rows: Int, levels: [Double], colors: [PadRGB],
        master: Double = 1, writesColor: Bool = true, enabled: Bool = true
    ) -> PadOutputLayer {
        var layer = PadOutputLayer(fixtureIDs: PadFixtureMap.assign(positions: positions(fixtures), cols: cols, rows: rows))
        layer.enabled = enabled
        layer.intensities = levels
        layer.colors = colors
        layer.master = master
        layer.writesColor = writesColor
        return layer
    }
}
