import Foundation

/// A point in either venue space or the 3D stage.
/// Venue axes: +X stage right, +Y downstage, +Z up.
/// World axes, used by the SceneKit view: +X stage right, +Y up, +Z downstage. The origin is the centre of the deck.
public struct StageVec3: Equatable {
    public var x: Double
    public var y: Double
    public var z: Double

    public init(x: Double, y: Double, z: Double) {
        self.x = x
        self.y = y
        self.z = z
    }

    public var length: Double {
        sqrt(x * x + y * y + z * z)
    }

    public func normalized(or fallback: StageVec3 = StageVec3(x: 0, y: 0, z: -1)) -> StageVec3 {
        let length = self.length
        guard length > 1e-9 else { return fallback }
        return StageVec3(x: x / length, y: y / length, z: z / length)
    }

    public static func + (lhs: StageVec3, rhs: StageVec3) -> StageVec3 {
        StageVec3(x: lhs.x + rhs.x, y: lhs.y + rhs.y, z: lhs.z + rhs.z)
    }

    public static func - (lhs: StageVec3, rhs: StageVec3) -> StageVec3 {
        StageVec3(x: lhs.x - rhs.x, y: lhs.y - rhs.y, z: lhs.z - rhs.z)
    }

    public static func * (lhs: StageVec3, rhs: Double) -> StageVec3 {
        StageVec3(x: lhs.x * rhs, y: lhs.y * rhs, z: lhs.z * rhs)
    }
}

/// Stage plot and height, in metres, for the 3D view.
public enum StageWorld {
    public static func meters(xMM: Double, yMM: Double, zMM: Double, room: StageRoom) -> StageVec3 {
        StageVec3(
            x: (xMM - room.widthMM / 2) / 1000,
            y: zMM / 1000,
            z: (yMM - room.depthMM / 2) / 1000
        )
    }

    public static func meters(stageX: Double, stageY: Double, heightMM: Double, room: StageRoom) -> StageVec3 {
        meters(xMM: stageX * room.widthMM, yMM: stageY * room.depthMM, zMM: heightMM, room: room)
    }

    /// Venue direction (+Y downstage, +Z up) to world direction (+Y up, +Z downstage).
    public static func worldDirection(_ venue: StageVec3) -> StageVec3 {
        StageVec3(x: venue.x, y: venue.z, z: venue.y)
    }
}

/// Pan, tilt, and beam angles taken from a fixture profile.
public struct VisualizerProfile: Equatable {
    public var panRange: Double
    public var tiltRange: Double
    public var panInverted: Bool
    public var tiltInverted: Bool
    public var narrowDegrees: Double
    public var wideDegrees: Double
    public var hanging: Bool
    public var usesZoom: Bool
    public var usesGobo: Bool
    public var mover: Bool

    public init(
        panRange: Double,
        tiltRange: Double,
        panInverted: Bool,
        tiltInverted: Bool,
        narrowDegrees: Double,
        wideDegrees: Double,
        hanging: Bool,
        usesZoom: Bool,
        usesGobo: Bool,
        mover: Bool
    ) {
        self.panRange = panRange
        self.tiltRange = tiltRange
        self.panInverted = panInverted
        self.tiltInverted = tiltInverted
        self.narrowDegrees = narrowDegrees
        self.wideDegrees = wideDegrees
        self.hanging = hanging
        self.usesZoom = usesZoom
        self.usesGobo = usesGobo
        self.mover = mover
    }

    /// Channel physical travel wins, then the mode, then the type. A mover with no published range uses 540° pan and 270° tilt.
    public static func resolve(fixture: Fixture, type: FixtureType?) -> VisualizerProfile {
        let mode = type?.modes.first { $0.id == fixture.modeID }
        let channels = mode?.channels.filter { !$0.gap } ?? []
        let pan = channel(channels, ["pan"])
        let tilt = channel(channels, ["tilt"])
        let zoom = channel(channels, ["zoom"])
        let gobo = channel(channels, ["gobo"])
        let mover = pan != nil && tilt != nil
        let physical = mode?.physical ?? type?.physical
        let panRange = travel(pan, fallback: physical?.panMax) ?? (mover ? 540 : 0)
        let tiltRange = travel(tilt, fallback: physical?.tiltMax) ?? (mover ? 270 : 0)
        let angles = beamAngles(physical: physical, zoom: zoom)
        let narrow = angles?.0 ?? (mover ? 7 : 28)
        let wide = angles?.1 ?? (mover ? 42 : narrow)
        return VisualizerProfile(
            panRange: panRange,
            tiltRange: tiltRange,
            panInverted: pan?.invert ?? false,
            tiltInverted: tilt?.invert ?? false,
            narrowDegrees: min(narrow, wide),
            wideDegrees: max(narrow, wide),
            hanging: !fixture.floorMount,
            usesZoom: zoom != nil,
            usesGobo: gobo != nil,
            mover: mover
        )
    }

    private static func channel(_ channels: [ChannelDef], _ names: [String]) -> ChannelDef? {
        for name in names {
            if let found = channels.first(where: { $0.attribute.compare(name, options: .caseInsensitive) == .orderedSame }) {
                return found
            }
        }
        for name in names {
            if let found = channels.first(where: { $0.attribute.lowercased().contains(name.lowercased()) }) {
                return found
            }
        }
        return nil
    }

    private static func travel(_ channel: ChannelDef?, fallback: Double?) -> Double? {
        if let channel, let from = channel.physicalFrom, let to = channel.physicalTo {
            let span = abs(to - from)
            if span > 0.5 { return span }
        }
        if let fallback, fallback > 0.5 { return fallback }
        return nil
    }

    private static func beamAngles(physical: PhysicalData?, zoom: ChannelDef?) -> (Double, Double)? {
        if let minAngle = physical?.beamAngleMin, let maxAngle = physical?.beamAngleMax, max(minAngle, maxAngle) > 0 {
            return (min(minAngle, maxAngle), max(minAngle, maxAngle))
        }
        if let only = physical?.beamAngleMin ?? physical?.beamAngleMax, only > 0 {
            return (only, only)
        }
        if let zoom, let from = zoom.physicalFrom, let to = zoom.physicalTo {
            let low = min(from, to)
            let high = max(from, to)
            if high > 0 { return (max(0.4, low), high) }
        }
        return nil
    }
}

/// Full beam angle, the bright core, and how soft the edge is. A gobo narrows the cone and hardens the edge.
public struct VisualizerCone: Equatable {
    public var angleDegrees: Double
    public var coreAngleDegrees: Double
    public var softness: Double

    public init(angleDegrees: Double, coreAngleDegrees: Double, softness: Double) {
        self.angleDegrees = angleDegrees
        self.coreAngleDegrees = coreAngleDegrees
        self.softness = softness
    }

    public static func make(zoom: Double, gobo: Double, profile: VisualizerProfile) -> VisualizerCone {
        let zoom = min(1, max(0, zoom))
        let gobo = min(1, max(0, gobo))
        let open: Double
        if profile.usesZoom {
            open = ZoomAngle.angle(value: zoom, minAngle: profile.narrowDegrees, maxAngle: profile.wideDegrees)
        } else if abs(profile.wideDegrees - profile.narrowDegrees) < 0.01 {
            open = profile.narrowDegrees
        } else {
            open = (profile.narrowDegrees + profile.wideDegrees) * 0.5
        }
        let widthScale = profile.usesGobo ? (1 - 0.62 * gobo) : 1
        let angle = clampAngle(open * widthScale)
        let softness = profile.usesGobo ? (1 - 0.75 * gobo) : 1
        let core = clampAngle(angle * (0.42 + 0.2 * softness))
        return VisualizerCone(angleDegrees: angle, coreAngleDegrees: core, softness: softness)
    }

    private static func clampAngle(_ degrees: Double) -> Double {
        min(140, max(0.5, degrees))
    }
}

/// How much of a beam reads in the haze. Clear air keeps only a faint trace. Blackout and a closed dimmer hide it.
public enum HazeBeam {
    public static func opacity(dimmer: Double, haze: Double, blackout: Bool = false) -> Double {
        if blackout { return 0 }
        let dimmer = min(1, max(0, dimmer))
        if dimmer <= 0 { return 0 }
        let haze = min(1, max(0, haze))
        let visibility = 0.045 + 0.875 * pow(haze, 0.72)
        return min(0.95, dimmer * visibility)
    }
}

/// Pan and tilt, in the fixture's own frame, before the hang rotation is applied.
public enum BeamDirectionMath {
    /// A static fixture is aimed this far off straight down (or up, when it stands on the floor) so hang direction can point it.
    public static let staticAimDegrees = 32.0

    /// Unit vector in venue space. Pan 0.5 and tilt 0.5 is the middle of the profile range: straight down for a hung mover, straight up for a floor mount.
    /// Positive pan turns toward stage right. Tilt 0° is the home axis. Hang yaw, pitch, and roll then use the same matrix as an MVR export.
    public static func venue(
        pan: Double,
        tilt: Double,
        profile: VisualizerProfile,
        hangYaw: Double,
        pitch: Double,
        roll: Double
    ) -> StageVec3 {
        let panDegrees = profile.mover ? degrees(unit: pan, range: profile.panRange, inverted: profile.panInverted) : 0
        let tiltDegrees = profile.mover ? degrees(unit: tilt, range: profile.tiltRange, inverted: profile.tiltInverted) : staticAimDegrees
        return local(panDegrees: panDegrees, tiltDegrees: tiltDegrees, hanging: profile.hanging, hangYaw: hangYaw, pitch: pitch, roll: roll)
    }

    public static func degrees(unit: Double, range: Double, inverted: Bool) -> Double {
        let unit = min(1, max(0, unit))
        guard range > 0 else { return 0 }
        let signed = (unit - 0.5) * range
        return inverted ? -signed : signed
    }

    static func local(panDegrees: Double, tiltDegrees: Double, hanging: Bool, hangYaw: Double, pitch: Double, roll: Double) -> StageVec3 {
        let panRad = panDegrees * .pi / 180
        let tiltRad = tiltDegrees * .pi / 180
        let horizontal = sin(tiltRad)
        let vertical = hanging ? -cos(tiltRad) : cos(tiltRad)
        let pose = VenuePose(xMM: 0, yMM: 0, zMM: 0, yaw: hangYaw, pitch: pitch, roll: roll)
        let rotated = VenueMath.rotate(
            x: sin(panRad) * horizontal,
            y: cos(panRad) * horizontal,
            z: vertical,
            by: pose
        )
        return StageVec3(x: rotated.x, y: rotated.y, z: rotated.z).normalized()
    }
}

/// How far a beam travels before it meets the floor or the ceiling, and how wide it is there.
public enum BeamTravel {
    public static func millimeters(originZMM: Double, direction: StageVec3, room: StageRoom) -> Double {
        let direction = direction.normalized()
        let maxThrow = max(1_000, hypot(room.widthMM, room.depthMM))
        let minimum = 250.0
        if direction.z < -1e-4 {
            if originZMM <= 1 { return minimum }
            return min(maxThrow, max(minimum, originZMM / -direction.z))
        }
        if direction.z > 1e-4 {
            let rise = room.heightMM - originZMM
            if rise <= 1 { return minimum }
            return min(maxThrow, max(minimum, rise / direction.z))
        }
        return maxThrow
    }

    public static func radiusMM(lengthMM: Double, angleDegrees: Double) -> Double {
        BeamFootprint.diameter(throwDistance: lengthMM, beamAngle: angleDegrees) / 2
    }
}

/// The stage box, the truss over it, and the audience floor, in world metres.
public struct StageSet: Equatable {
    public var deckCenter: StageVec3
    public var deckSize: StageVec3
    public var trussCenter: StageVec3
    public var trussLength: Double
    public var trussThickness: Double
    public var audienceCenter: StageVec3
    public var audienceSize: StageVec3

    public init(
        deckCenter: StageVec3,
        deckSize: StageVec3,
        trussCenter: StageVec3,
        trussLength: Double,
        trussThickness: Double,
        audienceCenter: StageVec3,
        audienceSize: StageVec3
    ) {
        self.deckCenter = deckCenter
        self.deckSize = deckSize
        self.trussCenter = trussCenter
        self.trussLength = trussLength
        self.trussThickness = trussThickness
        self.audienceCenter = audienceCenter
        self.audienceSize = audienceSize
    }
}

public enum StageSetLayout {
    public static func make(_ room: StageRoom) -> StageSet {
        let width = max(room.widthMM, 1) / 1000
        let depth = max(room.depthMM, 1) / 1000
        let height = max(room.heightMM, 1) / 1000
        let deckWidth = width * 0.78
        let deckDepth = depth * 0.46
        let deckHeight = min(0.72, max(0.2, height * 0.12))
        let upstage = -depth / 2
        let deckCenterZ = upstage + 0.35 + deckDepth / 2
        let trussY = max(deckHeight + 1.2, height * 0.9)
        let trussZ = deckCenterZ - deckDepth / 2 + 0.35
        let audienceDepth = max(2.4, depth * 0.42)
        let audienceCenterZ = deckCenterZ + deckDepth / 2 + 0.4 + audienceDepth / 2
        return StageSet(
            deckCenter: StageVec3(x: 0, y: deckHeight / 2, z: deckCenterZ),
            deckSize: StageVec3(x: deckWidth, y: deckHeight, z: deckDepth),
            trussCenter: StageVec3(x: 0, y: trussY, z: trussZ),
            trussLength: deckWidth,
            trussThickness: 0.1,
            audienceCenter: StageVec3(x: 0, y: 0.02, z: audienceCenterZ),
            audienceSize: StageVec3(x: width * 1.05, y: 0.04, z: audienceDepth)
        )
    }
}

public enum StageCameraPreset: String, Equatable {
    case front
    case top
    case foh
}

public struct StageCameraPose: Equatable {
    public var eye: StageVec3
    public var target: StageVec3
    public var up: StageVec3

    public init(eye: StageVec3, target: StageVec3, up: StageVec3) {
        self.eye = eye
        self.target = target
        self.up = up
    }
}

public enum StageCameras {
    public static func pose(_ preset: StageCameraPreset, room: StageRoom) -> StageCameraPose {
        let set = StageSetLayout.make(room)
        let look = StageVec3(x: set.deckCenter.x, y: set.deckSize.y + 1.1, z: set.deckCenter.z)
        switch preset {
        case .front:
            let eye = StageVec3(x: 0, y: 1.8, z: set.deckCenter.z + set.deckSize.z / 2 + 3.2)
            return StageCameraPose(eye: eye, target: look, up: StageVec3(x: 0, y: 1, z: 0))
        case .top:
            let eye = StageVec3(x: 0, y: max(room.heightMM / 1000 + 3, 8), z: set.deckCenter.z + 0.01)
            let floor = StageVec3(x: set.deckCenter.x, y: 0, z: set.deckCenter.z)
            return StageCameraPose(eye: eye, target: floor, up: StageVec3(x: 0, y: 0, z: -1))
        case .foh:
            let eye = StageVec3(x: 0, y: 1.45, z: set.audienceCenter.z + set.audienceSize.z / 2 + 1.2)
            return StageCameraPose(eye: eye, target: look, up: StageVec3(x: 0, y: 1, z: 0))
        }
    }
}

/// Orbit, pan, and zoom around a stage camera. Positive yaw moves the camera toward stage right. Positive pitch raises it.
public enum StageCameraRig {
    public static func orbit(_ pose: StageCameraPose, yawDegrees: Double, pitchDegrees: Double) -> StageCameraPose {
        var offset = pose.eye - pose.target
        offset = rotateYaw(offset, degrees: yawDegrees)
        let distance = max(0.6, offset.length)
        let heading = atan2(offset.x, offset.z)
        var elevation = atan2(offset.y, max(hypot(offset.x, offset.z), 1e-9))
        let limit = 89 * Double.pi / 180
        elevation = min(limit, max(-8 * Double.pi / 180, elevation + pitchDegrees * .pi / 180))
        let flat = distance * cos(elevation)
        offset = StageVec3(x: sin(heading) * flat, y: distance * sin(elevation), z: cos(heading) * flat)
        return StageCameraPose(eye: pose.target + offset, target: pose.target, up: StageVec3(x: 0, y: 1, z: 0))
    }

    public static func pan(_ pose: StageCameraPose, rightMeters: Double, upMeters: Double) -> StageCameraPose {
        let forward = (pose.target - pose.eye).normalized(or: StageVec3(x: 0, y: 0, z: -1))
        let worldUp = StageVec3(x: 0, y: 1, z: 0)
        var right = cross(forward, worldUp)
        if right.length < 1e-5 {
            right = StageVec3(x: 1, y: 0, z: 0)
        } else {
            right = right.normalized()
        }
        let shift = right * rightMeters + worldUp * upMeters
        return StageCameraPose(eye: pose.eye + shift, target: pose.target + shift, up: pose.up)
    }

    /// Factor below 1 moves the eye toward the target.
    public static func zoom(_ pose: StageCameraPose, factor: Double) -> StageCameraPose {
        let factor = min(4, max(0.25, factor))
        let offset = pose.eye - pose.target
        let distance = min(80, max(0.6, offset.length * factor))
        let stepped = offset.normalized(or: StageVec3(x: 0, y: 0.2, z: 1)) * distance
        return StageCameraPose(eye: pose.target + stepped, target: pose.target, up: pose.up)
    }

    /// Rebuild a pose from a live camera. The target is where the look direction meets `planeY`, so a mouse orbit and a button orbit share a pivot.
    public static func lookingPose(eye: StageVec3, forward: StageVec3, planeY: Double) -> StageCameraPose {
        let forward = forward.normalized(or: StageVec3(x: 0, y: -0.2, z: -1))
        let target: StageVec3
        if abs(forward.y) < 1e-3 {
            target = eye + forward * 8
        } else {
            let t = (planeY - eye.y) / forward.y
            if t < 0.4 {
                target = eye + forward * 6
            } else {
                target = eye + forward * min(t, 80)
            }
        }
        return StageCameraPose(eye: eye, target: target, up: StageVec3(x: 0, y: 1, z: 0))
    }

    private static func rotateYaw(_ v: StageVec3, degrees: Double) -> StageVec3 {
        let t = degrees * .pi / 180
        let c = cos(t)
        let s = sin(t)
        return StageVec3(x: v.x * c + v.z * s, y: v.y, z: -v.x * s + v.z * c)
    }

    private static func cross(_ a: StageVec3, _ b: StageVec3) -> StageVec3 {
        StageVec3(x: a.y * b.z - a.z * b.y, y: a.z * b.x - a.x * b.z, z: a.x * b.y - a.y * b.x)
    }
}

/// One fixture as the 3D stage should draw it.
public struct VisualizerBeam: Equatable, Identifiable {
    public var id: String
    public var name: String
    public var origin: StageVec3
    public var direction: StageVec3
    public var venueDirection: StageVec3
    public var angleDegrees: Double
    public var coreAngleDegrees: Double
    public var softness: Double
    public var lengthMeters: Double
    public var radiusMeters: Double
    public var opacity: Double
    public var red: Double
    public var green: Double
    public var blue: Double
    public var dimmer: Double
    public var panDegrees: Double
    public var tiltDegrees: Double
    public var hangYawDegrees: Double
    public var hanging: Bool
    public var mover: Bool

    public init(
        id: String,
        name: String,
        origin: StageVec3,
        direction: StageVec3,
        venueDirection: StageVec3,
        angleDegrees: Double,
        coreAngleDegrees: Double,
        softness: Double,
        lengthMeters: Double,
        radiusMeters: Double,
        opacity: Double,
        red: Double,
        green: Double,
        blue: Double,
        dimmer: Double,
        panDegrees: Double,
        tiltDegrees: Double,
        hangYawDegrees: Double,
        hanging: Bool,
        mover: Bool
    ) {
        self.id = id
        self.name = name
        self.origin = origin
        self.direction = direction
        self.venueDirection = venueDirection
        self.angleDegrees = angleDegrees
        self.coreAngleDegrees = coreAngleDegrees
        self.softness = softness
        self.lengthMeters = lengthMeters
        self.radiusMeters = radiusMeters
        self.opacity = opacity
        self.red = red
        self.green = green
        self.blue = blue
        self.dimmer = dimmer
        self.panDegrees = panDegrees
        self.tiltDegrees = tiltDegrees
        self.hangYawDegrees = hangYawDegrees
        self.hanging = hanging
        self.mover = mover
    }
}

public enum StageVisualizerMath {
    public static func beams(show: Show, frame: RenderedFrame, haze: Double) -> [VisualizerBeam] {
        let room = PlotMath.room(show)
        let count = show.fixtures.count
        var drawn: [VisualizerBeam] = []
        for (index, fixture) in show.fixtures.enumerated() where !fixture.isParked {
            let type = show.fixtureTypes.first { $0.id == fixture.typeID }
            if isHazer(fixture, type: type) { continue }
            let profile = VisualizerProfile.resolve(fixture: fixture, type: type)
            let live = frame.fixtures.first { $0.id == fixture.id }
            let pose = VenueMath.millimeters(fixture, room: room, index: index, count: max(count, 1))
            let pan = live?.pan ?? 0.5
            let tilt = live?.tilt ?? 0.5
            let venue = BeamDirectionMath.venue(
                pan: pan,
                tilt: tilt,
                profile: profile,
                hangYaw: pose.yaw,
                pitch: pose.pitch,
                roll: pose.roll
            )
            let cone = VisualizerCone.make(zoom: live?.zoom ?? 0, gobo: live?.gobo ?? 0, profile: profile)
            let lengthMM = BeamTravel.millimeters(originZMM: pose.zMM, direction: venue, room: room)
            let radiusMM = BeamTravel.radiusMM(lengthMM: lengthMM, angleDegrees: cone.angleDegrees)
            let dimmer = live?.dimmer ?? 0
            drawn.append(VisualizerBeam(
                id: fixture.id,
                name: fixture.name,
                origin: StageWorld.meters(xMM: pose.xMM, yMM: pose.yMM, zMM: pose.zMM, room: room),
                direction: StageWorld.worldDirection(venue),
                venueDirection: venue,
                angleDegrees: cone.angleDegrees,
                coreAngleDegrees: cone.coreAngleDegrees,
                softness: cone.softness,
                lengthMeters: lengthMM / 1000,
                radiusMeters: radiusMM / 1000,
                opacity: HazeBeam.opacity(dimmer: dimmer, haze: haze, blackout: frame.blackout),
                red: live?.red ?? 1,
                green: live?.green ?? 1,
                blue: live?.blue ?? 1,
                dimmer: dimmer,
                panDegrees: profile.mover ? BeamDirectionMath.degrees(unit: pan, range: profile.panRange, inverted: profile.panInverted) : 0,
                tiltDegrees: profile.mover ? BeamDirectionMath.degrees(unit: tilt, range: profile.tiltRange, inverted: profile.tiltInverted) : BeamDirectionMath.staticAimDegrees,
                hangYawDegrees: StageVisualizerMath.wrapYaw(pose.yaw),
                hanging: profile.hanging,
                mover: profile.mover
            ))
        }
        return drawn
    }

    public static func isHazer(_ fixture: Fixture, type: FixtureType?) -> Bool {
        let purpose = fixture.purpose?.lowercased() ?? ""
        if purpose.contains("haze") || purpose.contains("fog") { return true }
        let name = (type?.name ?? "").lowercased()
        if name.contains("haze") || name.contains("fog") { return true }
        let id = fixture.typeID.lowercased()
        return id.contains("haze") || id.contains("fog")
    }

    /// Nil when the rig has no hazer. Otherwise the brightest hazer dimmer, 0...1.
    public static func rigHaze(show: Show, frame: RenderedFrame) -> Double? {
        let hazers = show.fixtures.filter { fixture in
            let type = show.fixtureTypes.first { $0.id == fixture.typeID }
            return isHazer(fixture, type: type)
        }
        guard !hazers.isEmpty else { return nil }
        return hazers.map { fixture in frame.fixtures.first { $0.id == fixture.id }?.dimmer ?? 0 }.max() ?? 0
    }

    /// Hang direction into -180...180. 180 and -180 are both upstage, stored as 180.
    public static func wrapYaw(_ degrees: Double) -> Double {
        guard degrees.isFinite else { return 0 }
        var wrapped = degrees.truncatingRemainder(dividingBy: 360)
        if wrapped <= -180 { wrapped += 360 }
        if wrapped > 180 { wrapped -= 360 }
        return wrapped
    }

    public static func hangLabel(yawDegrees: Double) -> String {
        let wrapped = wrapYaw(yawDegrees)
        let cards: [(Double, String)] = [(0, "Downstage"), (90, "Stage left"), (180, "Upstage"), (-90, "Stage right")]
        for (angle, name) in cards where abs(wrapYaw(wrapped - angle)) <= 12 {
            return name
        }
        let facing: String
        if abs(wrapped) < 45 {
            facing = "downstage"
        } else if wrapped >= 45 && wrapped < 135 {
            facing = "stage left"
        } else if wrapped <= -45 && wrapped > -135 {
            facing = "stage right"
        } else {
            facing = "upstage"
        }
        return "\(Int(wrapped.rounded()))° toward \(facing)"
    }
}
