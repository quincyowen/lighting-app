import Foundation

/// How a pad layer writes red, green, and blue.
///
/// Intensity is separate: `PadMergeMode.htp` keeps the brighter dimmer, and
/// `PadMergeMode.ltp` takes the pad whenever its level is above zero.
/// The live effect canvas uses HTP for intensity and `.blend` for color.
/// The older cell pad uses HTP and `.replace`.
public enum PadColorMix: Equatable {
    /// Take the paint color wherever the pad level is above zero.
    case replace
    /// Mix the paint over the color already chosen, by the pad level after `master`.
    /// `out = underneath * (1 - w) + paint * w`. A full stroke takes the paint.
    /// A fading stroke eases back toward the playback. A dark cell leaves color alone.
    case blend
}

public struct PadOutputLayer: Equatable {
    public var enabled: Bool
    /// One entry per cell or per fixture. An empty id skips that entry.
    public var fixtureIDs: [String]
    /// 0...1, parallel to `fixtureIDs`.
    public var intensities: [Double]
    /// Parallel to `fixtureIDs`.
    public var colors: [PadRGB]
    public var master: Double
    public var mode: PadMergeMode
    public var writesColor: Bool
    public var colorMix: PadColorMix
    public init(fixtureIDs: [String]) {
        self.enabled = false
        self.fixtureIDs = fixtureIDs
        self.intensities = []
        self.colors = []
        self.master = 1
        self.mode = .htp
        self.writesColor = false
        self.colorMix = .replace
    }

    /// Merge this layer onto levels that playbacks, presets, and the programmer already produced.
    /// Parked attributes are restored by the engine after this returns. The grand master and
    /// blackout run after that.
    public func apply(to levels: inout [FixtureAttribute: Double]) {
        guard enabled else { return }
        let masterScale = min(1, max(0, master))
        for (i, id) in fixtureIDs.enumerated() where !id.isEmpty {
            let raw = i < intensities.count ? intensities[i] : 0
            let key = FixtureAttribute(fixture: id, attribute: "dimmer")
            let base = levels[key] ?? 0
            levels[key] = PadLayerMerge.merge(base: [base], pad: [raw], master: master, mode: mode)[0]
            guard writesColor, i < colors.count else { continue }
            let paint = colors[i]
            switch colorMix {
            case .replace:
                guard raw > 0 else { continue }
                levels[FixtureAttribute(fixture: id, attribute: "red")] = paint.r
                levels[FixtureAttribute(fixture: id, attribute: "green")] = paint.g
                levels[FixtureAttribute(fixture: id, attribute: "blue")] = paint.b
            case .blend:
                let weight = min(1, max(0, raw * masterScale))
                guard weight > 0 else { continue }
                mix(paint.r, onto: "red", fixture: id, weight: weight, levels: &levels)
                mix(paint.g, onto: "green", fixture: id, weight: weight, levels: &levels)
                mix(paint.b, onto: "blue", fixture: id, weight: weight, levels: &levels)
            }
        }
    }

    private func mix(_ channel: Double, onto attribute: String, fixture: String, weight: Double, levels: inout [FixtureAttribute: Double]) {
        let key = FixtureAttribute(fixture: fixture, attribute: attribute)
        let base = levels[key] ?? 0
        levels[key] = min(1, max(0, base * (1 - weight) + channel * weight))
    }
}