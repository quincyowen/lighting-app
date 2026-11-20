import Foundation
#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif

/// Samples cue and preset effects onto fixture attributes. Values stay 0...1.
public enum EffectSampler {
    public static func values(
        _ effect: CueEffect,
        fixtures: [Fixture],
        modes: [String: FixtureMode],
        groups: [Group] = [],
        room: StageRoom = .default,
        time: Double
    ) -> [FixtureAttribute: Double] {
        let byID = Dictionary(uniqueKeysWithValues: groups.map { ($0.id, $0) })
        let chosen = selection(effect, fixtures: fixtures, groups: byID)
        if effect.kind.usesVenue {
            return spatialValues(effect, fixtures: chosen, modes: modes, room: room, time: time)
        }
        let targets = targets(chosen, modes: modes, beamIDs: effect.beamIDs)
        guard !targets.isEmpty else { return [:] }
        let hz = max(0, effect.hertz)
        let phases = GroupMath.phaseOffsets(
            count: targets.count,
            phase: effect.phase,
            spread: effect.fan,
            direction: effect.direction,
            wings: effect.wings,
            blocks: effect.blocks,
            groupsOf: effect.grouping
        )
        var result: [FixtureAttribute: Double] = [:]
        for (index, target) in targets.enumerated() {
            let phase = phases[index]
            let cycle = cycle(time: time, hz: hz, phase: phase)
            switch effect.kind {
            case .dimmerSine, .dimmerPulse:
                let wave = sin(2 * Double.pi * cycle)
                let shaped = effect.kind == .dimmerPulse ? max(0, wave) : 0.5 + 0.5 * wave
                write(target, .dimmer, clamp01(shaped * effect.size), into: &result)
            case .dimmerStrobe:
                write(target, .dimmer, cycle < 0.5 ? effect.size : 0, into: &result)
            case .dimmerRandom:
                let step = Int(floor(time * hz + phase))
                write(target, .dimmer, hashUnit(target.fixture.id, step) * effect.size, into: &result)
            case .dimmerChase:
                let active = Int(floor(cycle * Double(targets.count))) % targets.count
                write(target, .dimmer, index == active ? effect.size : 0, into: &result)
            case .colorRainbow:
                let rgb = hsv(hue: cycle, saturation: effect.size, value: 1)
                writeColor(target, rgb, into: &result)
            case .colorChase, .colorAlternate, .colorFade:
                let rgb = colorSample(effect, index: index, count: targets.count, cycle: cycle)
                writeColor(target, rgb, into: &result)
            case .moveCircle:
                let angle = cycle * 2 * Double.pi
                write(target, .pan, 0.5 + effect.size * 0.5 * cos(angle), into: &result)
                write(target, .tilt, 0.5 + effect.size * 0.5 * sin(angle), into: &result)
            case .moveFigure8:
                let angle = cycle * 2 * Double.pi
                write(target, .pan, 0.5 + effect.size * 0.5 * sin(angle), into: &result)
                write(target, .tilt, 0.5 + effect.size * 0.25 * sin(2 * angle), into: &result)
            case .movePanSweep:
                write(target, .pan, clamp01(cycle * effect.size), into: &result)
            case .moveTiltSweep:
                write(target, .tilt, clamp01(cycle * effect.size), into: &result)
            case .moveBallyhoo:
                let angle = cycle * 2 * Double.pi
                write(target, .pan, 0.5 + effect.size * 0.5 * sin(angle), into: &result)
                write(target, .tilt, 0.5 + effect.size * 0.5 * sin(angle * 0.7 + 1), into: &result)
            case .linearSweep, .radialRipple, .gradientMap, .imageMap, .sphericalRipple, .clockSweep, .spiralSweep:
                break
            }
        }
        return result
    }

    private static func spatialValues(
        _ effect: CueEffect,
        fixtures: [Fixture],
        modes: [String: FixtureMode],
        room: StageRoom,
        time: Double
    ) -> [FixtureAttribute: Double] {
        let located = spatialTargets(fixtures, modes: modes, beamIDs: effect.beamIDs, room: room)
        guard !located.isEmpty else { return [:] }
        let points = located.map(\.point)
        let cycle = cycle(time: time, hz: max(0, effect.hertz), phase: effect.phase)
        let origin = SpatialMath.Point(
            x: effect.originXMM ?? SpatialMath.centroid(points).x,
            y: effect.originYMM ?? SpatialMath.centroid(points).y,
            z: effect.originZMM ?? SpatialMath.centroid(points).z
        )
        let axisElevation = (effect.kind == .clockSweep || effect.kind == .spiralSweep) && effect.elevation == 0
            ? 90
            : effect.elevation
        let coordinates: [Double]
        switch effect.kind {
        case .radialRipple:
            coordinates = SpatialMath.radial(points, origin: origin)
        case .sphericalRipple:
            coordinates = SpatialMath.spherical(points, origin: origin)
        case .clockSweep:
            coordinates = SpatialMath.clock(points, origin: origin, angleDegrees: effect.angle, elevationDegrees: axisElevation)
        case .spiralSweep:
            coordinates = SpatialMath.spiral(points, origin: origin, angleDegrees: effect.angle, elevationDegrees: axisElevation)
        default:
            coordinates = SpatialMath.linear(points, angleDegrees: effect.angle, elevationDegrees: effect.elevation)
        }
        let palette = effect.colors.map(parseHex)
        let target = effect.spatialTarget ?? (effect.kind == .gradientMap || effect.kind == .imageMap ? .color : .dimmer)
        var result: [FixtureAttribute: Double] = [:]
        for (index, item) in located.enumerated() {
            let level = SpatialMath.band(
                coordinate: coordinates[index],
                cycle: cycle,
                width: effect.width,
                direction: effect.direction
            ) * effect.size
            switch target {
            case .dimmer:
                write(item.target, .dimmer, level, into: &result)
            case .color:
                let rgb: (Double, Double, Double)
                if effect.kind == .imageMap && !palette.isEmpty {
                    rgb = SpatialMath.imageSample(
                        item.point,
                        points: points,
                        columns: max(1, effect.imageColumns),
                        pixels: palette,
                        cycle: cycle,
                        width: effect.width,
                        direction: effect.direction
                    )
                } else if palette.isEmpty {
                    rgb = hsv(hue: coordinates[index] + cycle, saturation: 1, value: 1)
                } else {
                    rgb = SpatialMath.gradient(
                        coordinate: coordinates[index],
                        cycle: cycle,
                        colors: palette,
                        width: effect.width,
                        direction: effect.direction
                    )
                }
                writeColor(item.target, scale(rgb, effect.size), into: &result)
                write(item.target, .dimmer, level, into: &result)
            case .position:
                write(item.target, .pan, 0.5 + (coordinates[index] - 0.5) * effect.size, into: &result)
                write(item.target, .tilt, 0.5 + (level - 0.5) * effect.size, into: &result)
            }
        }
        return result
    }

    private static func scale(_ rgb: (Double, Double, Double), _ size: Double) -> (Double, Double, Double) {
        (rgb.0 * size, rgb.1 * size, rgb.2 * size)
    }

    private struct Located {
        var target: Target
        var point: SpatialMath.Point
    }

    private static func spatialTargets(
        _ fixtures: [Fixture],
        modes: [String: FixtureMode],
        beamIDs: [String],
        room: StageRoom
    ) -> [Located] {
        var list: [Located] = []
        for fixture in fixtures {
            let cells = modes[fixture.id]?.beams?.cells ?? []
            let chosen = beamIDs.isEmpty ? cells : cells.filter { beamIDs.contains($0.id) }
            if chosen.isEmpty {
                let pose = VenueMath.millimeters(fixture, room: room)
                list.append(Located(target: Target(fixture: fixture, beam: nil), point: SpatialMath.Point(pose)))
                continue
            }
            let symbol = modes[fixture.id]?.physical?.widthMM ?? 400
            for pose in VenueMath.cellPoses(fixture, cells: chosen, room: room, symbolWidthMM: symbol) {
                let cell = chosen.first { $0.id == pose.id }
                list.append(Located(target: Target(fixture: fixture, beam: cell), point: SpatialMath.Point(pose.pose)))
            }
        }
        return list
    }

    private struct Target {
        var fixture: Fixture
        var beam: BeamCell?
    }

    private enum Role {
        case dimmer, red, green, blue, pan, tilt
    }

    private static func selection(_ effect: CueEffect, fixtures: [Fixture], groups: [String: Group]) -> [Fixture] {
        let lookup = Dictionary(uniqueKeysWithValues: fixtures.map { ($0.id, $0) })
        if !effect.groupIDs.isEmpty {
            let ids = GroupMath.orderedMembers(effect.groupIDs, groups: groups)
            let extra = effect.fixtureIDs.filter { !ids.contains($0) }
            return (ids + extra).compactMap { lookup[$0] }
        }
        if effect.fixtureIDs.isEmpty { return fixtures }
        return effect.fixtureIDs.compactMap { lookup[$0] }
    }

    private static func targets(_ fixtures: [Fixture], modes: [String: FixtureMode], beamIDs: [String]) -> [Target] {
        var list: [Target] = []
        for fixture in fixtures {
            let cells = modes[fixture.id]?.beams?.cells ?? []
            if beamIDs.isEmpty {
                list.append(Target(fixture: fixture, beam: nil))
                continue
            }
            for cell in cells where beamIDs.contains(cell.id) {
                list.append(Target(fixture: fixture, beam: cell))
            }
        }
        return list
    }

    private static func write(_ target: Target, _ role: Role, _ value: Double, into result: inout [FixtureAttribute: Double]) {
        guard let name = attribute(target, role) else { return }
        result[FixtureAttribute(fixture: target.fixture.id, attribute: name)] = clamp01(value)
    }

    private static func writeColor(_ target: Target, _ rgb: (Double, Double, Double), into result: inout [FixtureAttribute: Double]) {
        write(target, .red, rgb.0, into: &result)
        write(target, .green, rgb.1, into: &result)
        write(target, .blue, rgb.2, into: &result)
    }

    private static func attribute(_ target: Target, _ role: Role) -> String? {
        switch role {
        case .dimmer: return target.beam?.dimmer ?? "dimmer"
        case .red: return target.beam?.red ?? "red"
        case .green: return target.beam?.green ?? "green"
        case .blue: return target.beam?.blue ?? "blue"
        case .pan: return target.beam?.pan ?? "pan"
        case .tilt: return target.beam?.tilt ?? "tilt"
        }
    }

    private static func cycle(time: Double, hz: Double, phase: Double) -> Double {
        var cycle = (time * hz + phase).truncatingRemainder(dividingBy: 1)
        if cycle < 0 { cycle += 1 }
        return cycle
    }

    private static func colorSample(_ effect: CueEffect, index: Int, count: Int, cycle: Double) -> (Double, Double, Double) {
        let palette = effect.colors.isEmpty ? ["ff0000", "0000ff"] : effect.colors
        switch effect.kind {
        case .colorAlternate:
            return parseHex(palette[index % palette.count])
        case .colorChase:
            let active = Int(floor(cycle * Double(max(count, 1)))) % max(count, 1)
            return index == active ? parseHex(palette[active % palette.count]) : (0, 0, 0)
        case .colorFade:
            let scaled = cycle * Double(palette.count)
            let slot = Int(floor(scaled)) % palette.count
            let next = (slot + 1) % palette.count
            let mix = scaled - floor(scaled)
            let a = parseHex(palette[slot])
            let b = parseHex(palette[next])
            return (a.0 + (b.0 - a.0) * mix, a.1 + (b.1 - a.1) * mix, a.2 + (b.2 - a.2) * mix)
        default:
            return parseHex(palette[0])
        }
    }

    static func parseHex(_ text: String) -> (Double, Double, Double) {
        let hex = text.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        guard hex.count == 6, let value = Int(hex, radix: 16) else { return (1, 1, 1) }
        return (
            Double((value >> 16) & 0xff) / 255,
            Double((value >> 8) & 0xff) / 255,
            Double(value & 0xff) / 255
        )
    }

    static func hsv(hue: Double, saturation: Double, value: Double) -> (Double, Double, Double) {
        let hue = hue - floor(hue)
        let sector = hue * 6
        let index = Int(sector)
        let fraction = sector - Double(index)
        let p = value * (1 - saturation)
        let q = value * (1 - fraction * saturation)
        let t = value * (1 - (1 - fraction) * saturation)
        switch index % 6 {
        case 0: return (value, t, p)
        case 1: return (q, value, p)
        case 2: return (p, value, t)
        case 3: return (p, q, value)
        case 4: return (t, p, value)
        default: return (value, p, q)
        }
    }

    static func hashUnit(_ text: String, _ step: Int) -> Double {
        var hash: UInt64 = UInt64(bitPattern: Int64(step)) &* 0x9E3779B185EBCA87
        for byte in text.utf8 {
            hash = (hash ^ UInt64(byte)) &* 0x100000001B3
        }
        return Double(hash % 10_000) / 10_000
    }
}
