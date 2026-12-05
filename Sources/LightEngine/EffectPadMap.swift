import Foundation

/// One bilinear sample of the effect-pad canvas.
public struct EffectPadSample: Equatable {
    public var level: Double
    public var color: PadRGB

    public init(level: Double, color: PadRGB) {
        self.level = level
        self.color = color
    }
}

/// Projects the finger-paint canvas onto fixture stage positions.
///
/// The sample point is the same normalized plan coordinate the stage visualizer
/// draws (`StagePlacement`). Several fixtures can share a neighborhood; each one
/// reads the canvas under its own point. The resulting layer uses HTP for
/// intensity and `PadColorMix.blend` for color.
public enum EffectPadMap {
    public static func sample(pixels: [EffectPadPixel], width: Int, height: Int, x: Double, y: Double) -> EffectPadSample {
        let empty = EffectPadSample(level: 0, color: PadRGB(0, 0, 0))
        guard width > 0, height > 0, pixels.count >= width * height else { return empty }
        let gx = min(Double(width - 1), max(0, min(1, max(0, x)) * Double(width) - 0.5))
        let gy = min(Double(height - 1), max(0, min(1, max(0, y)) * Double(height) - 0.5))
        let x0 = Int(gx)
        let y0 = Int(gy)
        let x1 = min(width - 1, x0 + 1)
        let y1 = min(height - 1, y0 + 1)
        let tx = gx - Double(x0)
        let ty = gy - Double(y0)
        let corners: [(EffectPadPixel, Double)] = [
            (pixel(pixels, width: width, col: x0, row: y0), (1 - tx) * (1 - ty)),
            (pixel(pixels, width: width, col: x1, row: y0), tx * (1 - ty)),
            (pixel(pixels, width: width, col: x0, row: y1), (1 - tx) * ty),
            (pixel(pixels, width: width, col: x1, row: y1), tx * ty),
        ]
        var level = 0.0
        var red = 0.0
        var green = 0.0
        var blue = 0.0
        for (sample, weight) in corners {
            level += sample.level * weight
            red += sample.red * sample.level * weight
            green += sample.green * sample.level * weight
            blue += sample.blue * sample.level * weight
        }
        guard level > 0.000001 else { return empty }
        return EffectPadSample(
            level: min(1, max(0, level)),
            color: PadRGB(red / level, green / level, blue / level)
        )
    }

    /// One sample per fixture, in patch order.
    public static func layer(_ pad: EffectPad, fixtures: [Fixture], room: StageRoom) -> PadOutputLayer {
        let count = fixtures.count
        var ids: [String] = []
        var levels: [Double] = []
        var colors: [PadRGB] = []
        ids.reserveCapacity(count)
        levels.reserveCapacity(count)
        colors.reserveCapacity(count)
        for (index, fixture) in fixtures.enumerated() {
            let spot = StagePlacement.point(of: fixture, index: index, count: count, room: room)
            let sample = pad.sample(x: spot.x, y: spot.y)
            ids.append(fixture.id)
            levels.append(sample.level)
            colors.append(sample.color)
        }
        var output = PadOutputLayer(fixtureIDs: ids)
        output.enabled = true
        output.intensities = levels
        output.colors = colors
        output.master = pad.master
        output.mode = .htp
        output.writesColor = true
        output.colorMix = .blend
        return output
    }

    private static func pixel(_ pixels: [EffectPadPixel], width: Int, col: Int, row: Int) -> EffectPadPixel {
        let index = row * width + col
        guard pixels.indices.contains(index) else { return .clear }
        return pixels[index]
    }
}
