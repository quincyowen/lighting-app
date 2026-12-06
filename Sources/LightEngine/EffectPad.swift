import Foundation
#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif

/// One pixel of the finger-paint canvas. Color is the paint hue. `level` is how
/// much of it is still visible, 0...1. The trail fades `level`, not the hue.
public struct EffectPadPixel: Equatable {
    public var red: Double
    public var green: Double
    public var blue: Double
    public var level: Double

    public init(red: Double, green: Double, blue: Double, level: Double) {
        self.red = red
        self.green = green
        self.blue = blue
        self.level = level
    }

    public static let clear = EffectPadPixel(red: 0, green: 0, blue: 0, level: 0)
}

/// A spark thrown by a burst or a swipe. It keeps stamping until `life` runs out.
public struct EffectParticle: Equatable {
    public var x: Double
    public var y: Double
    public var vx: Double
    public var vy: Double
    public var life: Double
    public var maxLife: Double
    public var radius: Double
    public var color: PadRGB

    public init(x: Double, y: Double, vx: Double, vy: Double, life: Double, maxLife: Double, radius: Double, color: PadRGB) {
        self.x = x
        self.y = y
        self.vx = vx
        self.vy = vy
        self.life = life
        self.maxLife = maxLife
        self.radius = radius
        self.color = color
    }
}

/// A bright band traveling away from a swipe. `dirX` and `dirY` are a unit vector.
public struct EffectWave: Equatable {
    public var originX: Double
    public var originY: Double
    public var dirX: Double
    public var dirY: Double
    public var age: Double
    public var speed: Double
    public var width: Double
    public var color: PadRGB

    public init(originX: Double, originY: Double, dirX: Double, dirY: Double, age: Double, speed: Double, width: Double, color: PadRGB) {
        self.originX = originX
        self.originY = originY
        self.dirX = dirX
        self.dirY = dirY
        self.age = age
        self.speed = speed
        self.width = width
        self.color = color
    }
}

/// Fingerlight-style paint buffer in stage space.
///
/// X is 0 at stage left and 1 at stage right. Y is 0 upstage and 1 downstage,
/// matching the stage visualizer. `beginStroke` / `continueStroke` / `endStroke`
/// are the finger. `tick` decays the trail and advances particles and swipe waves.
/// `outputLayer` samples the buffer at each fixture and builds the layer `Engine`
/// merges: HTP intensity, blended color, then park and blackout. See `PadColorMix`.
public struct EffectPad: Equatable {
    public enum Brush: String, Equatable, Hashable, CaseIterable {
        case dot
        case swipe
        case burst
    }

    /// Grid size. Changing either one re-clamps it to 1...512 and resets the canvas so
    /// `pixels` always holds exactly `width * height` cells.
    public var width: Int { didSet { syncGrid() } }
    public var height: Int { didSet { syncGrid() } }
    public var brush: Brush
    public var radius: Double
    /// Half-life of paint left on the canvas, in seconds. Zero clears on the next tick.
    public var trailSeconds: Double
    /// Scales the layer sent to fixtures. The on-screen canvas stays full brightness.
    public var master: Double
    public var palette: [PadRGB]
    public var colorIndex: Int
    public var burstCount: Int
    public var particleSpeed: Double
    public var particleLife: Double
    public var waveSpeed: Double
    public private(set) var pixels: [EffectPadPixel]
    public private(set) var particles: [EffectParticle]
    public private(set) var waves: [EffectWave]

    private var rngState: UInt64
    private var stroke: [PadPoint]
    private var painting: Bool

    public init(
        width: Int = 32,
        height: Int = 18,
        brush: Brush = .dot,
        radius: Double = 0.12,
        trailSeconds: Double = 0.7,
        master: Double = 1,
        palette: [PadRGB] = ShowPalette.stageDefaults,
        seed: UInt64 = 1
    ) {
        self.width = min(512, max(1, width))
        self.height = min(512, max(1, height))
        self.brush = brush
        self.radius = max(0, radius)
        self.trailSeconds = max(0, trailSeconds)
        self.master = master
        self.palette = palette.isEmpty ? ShowPalette.stageDefaults : palette
        self.colorIndex = 0
        self.burstCount = 8
        self.particleSpeed = 0.85
        self.particleLife = 0.7
        self.waveSpeed = 1.1
        self.pixels = Array(repeating: .clear, count: self.width * self.height)
        self.particles = []
        self.waves = []
        self.rngState = seed == 0 ? 0x9E3779B97F4A7C15 : seed
        self.stroke = []
        self.painting = false
    }

    public var activeColor: PadRGB {
        let colors = palette.isEmpty ? ShowPalette.stageDefaults : palette
        let index = colorIndex % colors.count
        let wrapped = index < 0 ? index + colors.count : index
        return colors[wrapped]
    }

    private mutating func syncGrid() {
        let w = min(512, max(1, width))
        let h = min(512, max(1, height))
        if w != width { width = w }
        if h != height { height = h }
        if pixels.count != w * h { pixels = Array(repeating: .clear, count: w * h) }
    }

    public mutating func adoptPalette(_ colors: [PadRGB]) {
        let next = colors.isEmpty ? ShowPalette.stageDefaults : colors
        guard next != palette else { return }
        palette = next
        if colorIndex >= palette.count { colorIndex = 0 }
    }

    public mutating func beginStroke(x: Double, y: Double) {
        let point = clamped(x, y)
        painting = true
        stroke = [point]
        stamp(x: point.x, y: point.y, amount: 1, color: activeColor, radius: stampRadius)
        if brush == .burst { spawnBurst(at: point) }
    }

    public mutating func continueStroke(x: Double, y: Double) {
        let point = clamped(x, y)
        guard painting else {
            beginStroke(x: point.x, y: point.y)
            return
        }
        let previous = stroke.last ?? point
        stampSegment(from: previous, to: point)
        let dx = point.x - previous.x
        let dy = point.y - previous.y
        let distance = sqrt(dx * dx + dy * dy)
        if brush == .burst && distance >= max(0.01, radius * 0.45) {
            spawnBurst(at: point)
        }
        if brush == .swipe && distance >= 0.03 {
            launchWave(from: point, dx: dx, dy: dy)
        }
        remember(point)
    }

    public mutating func endStroke() {
        if brush == .swipe, stroke.count >= 2, waves.isEmpty {
            let start = stroke[0]
            let end = stroke[stroke.count - 1]
            let dx = end.x - start.x
            let dy = end.y - start.y
            if sqrt(dx * dx + dy * dy) >= 0.08 {
                launchWave(from: end, dx: dx, dy: dy)
            }
        }
        painting = false
    }

    public mutating func clear() {
        pixels = Array(repeating: .clear, count: width * height)
        particles = []
        waves = []
        stroke = []
        painting = false
    }

    /// Decay the trail, then move particles and swipe waves and let them paint.
    public mutating func tick(dt: Double) {
        // dt comes from wall-clock frame times; NaN, negative or huge values must not leak into positions.
        let step = dt.isFinite ? min(max(0, dt), 1) : 0
        let factor = TrailDecay.factor(dt: step, halfLife: trailSeconds)
        for index in pixels.indices {
            var level = pixels[index].level * factor
            if level < 0.001 { level = 0 }
            pixels[index].level = level
        }
        for index in particles.indices {
            particles[index].life -= step
            particles[index].x += particles[index].vx * step
            particles[index].y += particles[index].vy * step
        }
        particles.removeAll { particle in
            !particle.x.isFinite || !particle.y.isFinite || !particle.life.isFinite
                || particle.life <= 0 || particle.x < -0.25 || particle.x > 1.25 || particle.y < -0.25 || particle.y > 1.25
        }
        for particle in particles {
            let life = particle.maxLife <= 0 ? 0 : particle.life / particle.maxLife
            stamp(x: particle.x, y: particle.y, amount: life, color: particle.color, radius: particle.radius)
        }
        var live: [EffectWave] = []
        live.reserveCapacity(waves.count)
        for var wave in waves {
            wave.age += step
            paint(wave)
            if !waveIsFinished(wave) { live.append(wave) }
        }
        waves = live
    }

    public func sample(x: Double, y: Double) -> EffectPadSample {
        EffectPadMap.sample(pixels: pixels, width: width, height: height, x: x, y: y)
    }

    /// Canvas colors with the trail already multiplied in, row-major. This is what the view draws.
    public func displayColors() -> [PadRGB] {
        pixels.map { PadRGB($0.red * $0.level, $0.green * $0.level, $0.blue * $0.level) }
    }

    public func outputLayer(fixtures: [Fixture], room: StageRoom) -> PadOutputLayer {
        EffectPadMap.layer(self, fixtures: fixtures, room: room)
    }

    /// Replace the buffer with an incoming picture. Level is the brightest channel, times `gain`.
    public mutating func ingest(_ frame: PixelFrame, gain: Double = 1) {
        guard frame.width > 0, frame.height > 0, frame.rgba.count >= frame.width * frame.height * 4 else { return }
        let scale = min(1, max(0, gain))
        for row in 0..<height {
            for col in 0..<width {
                let x = (Double(col) + 0.5) / Double(width)
                let y = (Double(row) + 0.5) / Double(height)
                let sx = min(frame.width - 1, max(0, Int(x * Double(frame.width))))
                let sy = min(frame.height - 1, max(0, Int(y * Double(frame.height))))
                let offset = (sy * frame.width + sx) * 4
                let red = Double(frame.rgba[offset]) / 255
                let green = Double(frame.rgba[offset + 1]) / 255
                let blue = Double(frame.rgba[offset + 2]) / 255
                let index = row * width + col
                pixels[index].red = red
                pixels[index].green = green
                pixels[index].blue = blue
                pixels[index].level = max(red, max(green, blue)) * scale
            }
        }
    }

    private var stampRadius: Double {
        brush == .burst ? radius * 0.55 : radius
    }

    private mutating func remember(_ point: PadPoint) {
        stroke.append(point)
        if stroke.count > 64 { stroke.remove(at: 1) }
    }

    private func clamped(_ x: Double, _ y: Double) -> PadPoint {
        PadPoint(x: min(1, max(0, x)), y: min(1, max(0, y)))
    }

    private mutating func stampSegment(from start: PadPoint, to end: PadPoint) {
        let dx = end.x - start.x
        let dy = end.y - start.y
        let distance = sqrt(dx * dx + dy * dy)
        let step = radius.isFinite ? max(radius * 0.35, 0.01) : 0.01
        guard distance.isFinite else { return }
        let count = min(512, max(1, Int((distance / step).rounded(.up))))
        let color = activeColor
        let brushRadius = stampRadius
        for index in 0...count {
            let t = Double(index) / Double(count)
            stamp(x: start.x + dx * t, y: start.y + dy * t, amount: 1, color: color, radius: brushRadius)
        }
    }

    private mutating func stamp(x: Double, y: Double, amount: Double, color: PadRGB, radius: Double) {
        // Particles live until they are 0.25 past an edge, so x/y may lie outside 0...1, and radius
        // comes from user settings. Reject non-finite input, clamp the cell bounds in Double space
        // before converting to Int, and skip stamps whose footprint misses the grid entirely
        // (an empty `top...bottom` range traps).
        guard amount > 0, amount.isFinite, x.isFinite, y.isFinite, !radius.isNaN, width > 0, height > 0 else { return }
        if radius <= 0 {
            deposit(col: nearestCol(x), row: nearestRow(y), amount: amount, color: color)
            return
        }
        let r = min(radius, 2)
        let w = Double(width)
        let h = Double(height)
        guard let left = Self.cell((x - r) * w, .down, last: width - 1),
              let right = Self.cell((x + r) * w, .up, last: width - 1),
              let top = Self.cell((y - r) * h, .down, last: height - 1),
              let bottom = Self.cell((y + r) * h, .up, last: height - 1),
              left <= right, top <= bottom,
              (x + r) * w >= 0, (x - r) * w <= w, (y + r) * h >= 0, (y - r) * h <= h else { return }
        for row in top...bottom {
            for col in left...right {
                let px = (Double(col) + 0.5) / Double(width)
                let py = (Double(row) + 0.5) / Double(height)
                let falloff = falloff(distance: sqrt((px - x) * (px - x) + (py - y) * (py - y)), radius: r)
                if falloff > 0 { deposit(col: col, row: row, amount: amount * falloff, color: color) }
            }
        }
    }

    /// Grid index for a cell coordinate, clamped to 0...last, or nil when not finite.
    static func cell(_ value: Double, _ rule: FloatingPointRoundingRule, last: Int) -> Int? {
        guard value.isFinite, last >= 0 else { return nil }
        return Int(min(max(value.rounded(rule), 0), Double(last)))
    }

    private func falloff(distance: Double, radius: Double) -> Double {
        let core = radius * 0.45
        if distance <= core { return 1 }
        if distance >= radius { return 0 }
        return 1 - (distance - core) / (radius - core)
    }

    private mutating func deposit(col: Int, row: Int, amount: Double, color: PadRGB) {
        guard col >= 0, row >= 0, col < width, row < height, amount.isFinite else { return }
        let index = row * width + col
        guard index < pixels.count else { return }
        let clamped = min(1, max(0, amount))
        if clamped >= pixels[index].level {
            pixels[index].red = color.r
            pixels[index].green = color.g
            pixels[index].blue = color.b
        }
        pixels[index].level = max(pixels[index].level, clamped)
    }

    private func nearestCol(_ x: Double) -> Int {
        guard x.isFinite else { return 0 }
        return min(width - 1, max(0, Int(min(1, max(0, x)) * Double(width))))
    }

    private func nearestRow(_ y: Double) -> Int {
        guard y.isFinite else { return 0 }
        return min(height - 1, max(0, Int(min(1, max(0, y)) * Double(height))))
    }

    private mutating func spawnBurst(at point: PadPoint) {
        let count = max(0, burstCount)
        guard count > 0 else { return }
        for index in 0..<count {
            let turn = (Double(index) + unitRandom() * 0.35) / Double(count) * 2 * Double.pi
            spawn(at: point, angle: turn, speed: particleSpeed, life: particleLife, radius: radius * 0.4)
        }
    }

    private mutating func launchWave(from point: PadPoint, dx: Double, dy: Double) {
        let length = sqrt(dx * dx + dy * dy)
        guard length > 0.0001 else { return }
        let dirX = dx / length
        let dirY = dy / length
        if let last = waves.indices.last, waves[last].age == 0 {
            waves[last].originX = point.x
            waves[last].originY = point.y
            waves[last].dirX = dirX
            waves[last].dirY = dirY
            waves[last].color = activeColor
            waves[last].width = max(0.02, radius * 0.7)
            return
        }
        if waves.count >= 4 { waves.removeFirst() }
        waves.append(EffectWave(
            originX: point.x,
            originY: point.y,
            dirX: dirX,
            dirY: dirY,
            age: 0,
            speed: waveSpeed,
            width: max(0.02, radius * 0.7),
            color: activeColor
        ))
        for _ in 0..<4 {
            let angle = atan2(dirY, dirX) + (unitRandom() - 0.5) * 0.7
            spawn(at: point, angle: angle, speed: particleSpeed * 0.65, life: particleLife * 0.6, radius: radius * 0.28)
        }
    }

    private mutating func spawn(at point: PadPoint, angle: Double, speed: Double, life: Double, radius: Double) {
        let vx = cos(angle) * speed
        let vy = sin(angle) * speed
        guard vx.isFinite, vy.isFinite, life.isFinite, life > 0, !radius.isNaN else { return }
        if particles.count >= 64 { particles.removeFirst(particles.count - 63) }
        particles.append(EffectParticle(
            x: point.x,
            y: point.y,
            vx: vx,
            vy: vy,
            life: life,
            maxLife: life,
            radius: radius,
            color: activeColor
        ))
    }

    private mutating func paint(_ wave: EffectWave) {
        let front = wave.speed * wave.age
        let reach = max(wave.width, 0.0001)
        guard front.isFinite, reach.isFinite, wave.originX.isFinite, wave.originY.isFinite,
              wave.dirX.isFinite, wave.dirY.isFinite, width > 0, height > 0 else { return }
        for row in 0..<height {
            for col in 0..<width {
                let px = (Double(col) + 0.5) / Double(width)
                let py = (Double(row) + 0.5) / Double(height)
                let dx = px - wave.originX
                let dy = py - wave.originY
                let along = dx * wave.dirX + dy * wave.dirY
                let lateral = abs(dx * -wave.dirY + dy * wave.dirX)
                let band = max(0, 1 - abs(along - front) / reach)
                let across = max(0, 1 - lateral / (reach * 2.2))
                let amount = band * across
                if amount > 0 { deposit(col: col, row: row, amount: amount, color: wave.color) }
            }
        }
    }

    private func waveIsFinished(_ wave: EffectWave) -> Bool {
        let front = wave.speed * wave.age
        if !front.isFinite || !wave.width.isFinite || !wave.originX.isFinite || !wave.originY.isFinite { return true }
        let far = sqrt(
            max(wave.originX, 1 - wave.originX) * max(wave.originX, 1 - wave.originX)
                + max(wave.originY, 1 - wave.originY) * max(wave.originY, 1 - wave.originY)
        )
        return front - wave.width > far + 0.05
    }

    private mutating func unitRandom() -> Double {
        var x = rngState
        x ^= x >> 12
        x ^= x << 25
        x ^= x >> 27
        rngState = x == 0 ? 0x9E3779B97F4A7C15 : x
        let mixed = x &* 0x2545F4914F6CDD1D
        return Double(mixed >> 11) / 9007199254740992.0
    }
}
