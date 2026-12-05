import Foundation

/// A point and orientation in the venue, in millimetres and degrees.
/// X runs stage left to right, Y runs upstage to downstage, and Z is height.
public struct VenuePose: Codable, Equatable {
    public var xMM: Double
    public var yMM: Double
    public var zMM: Double
    public var yaw: Double
    public var pitch: Double
    public var roll: Double

    public init(xMM: Double, yMM: Double, zMM: Double, yaw: Double = 0, pitch: Double = 0, roll: Double = 0) {
        self.xMM = xMM
        self.yMM = yMM
        self.zMM = zMM
        self.yaw = yaw
        self.pitch = pitch
        self.roll = roll
    }
}

/// Where one beam or cell sits in the same venue space as its fixture.
public struct BeamPose: Codable, Equatable, Identifiable {
    public var id: String
    public var xMM: Double
    public var yMM: Double
    public var zMM: Double
    public var yaw: Double
    public var pitch: Double
    public var roll: Double

    public init(id: String, xMM: Double, yMM: Double, zMM: Double, yaw: Double = 0, pitch: Double = 0, roll: Double = 0) {
        self.id = id
        self.xMM = xMM
        self.yMM = yMM
        self.zMM = zMM
        self.yaw = yaw
        self.pitch = pitch
        self.roll = roll
    }

    public var pose: VenuePose {
        VenuePose(xMM: xMM, yMM: yMM, zMM: zMM, yaw: yaw, pitch: pitch, roll: roll)
    }
}

/// One position for the plot, the 3D stage, MVR, and spatial effects.
public enum VenueMath {
    public static func millimeters(_ fixture: Fixture, room: StageRoom, index: Int = 0, count: Int = 1) -> VenuePose {
        let fallbackX = fixture.stageX ?? (Double(index) + 1) / Double(max(count, 1) + 1)
        let fallbackY = fixture.stageY ?? 0.25
        return VenuePose(
            xMM: fixture.xMM ?? fallbackX * room.widthMM,
            yMM: fixture.yMM ?? fallbackY * room.depthMM,
            zMM: fixture.zMM ?? fixture.heightMM ?? room.heightMM * 0.75,
            yaw: fixture.rotation ?? 0,
            pitch: fixture.pitch ?? 0,
            roll: fixture.roll ?? 0
        )
    }

    /// Write the pose back onto the fixture and keep the normalized plot coordinates in step.
    /// Stored beam poses move by the same delta so a bar stays together.
    public static func write(_ pose: VenuePose, to fixture: inout Fixture, room: StageRoom) {
        let hadPosition = fixture.xMM != nil || fixture.stageX != nil || fixture.zMM != nil || fixture.heightMM != nil
        let before = millimeters(fixture, room: room)
        fixture.xMM = pose.xMM
        fixture.yMM = pose.yMM
        fixture.zMM = pose.zMM
        fixture.heightMM = pose.zMM
        fixture.stageX = room.widthMM > 0 ? pose.xMM / room.widthMM : 0
        fixture.stageY = room.depthMM > 0 ? pose.yMM / room.depthMM : 0
        fixture.rotation = pose.yaw
        fixture.pitch = pose.pitch
        fixture.roll = pose.roll
        guard hadPosition else { return }
        let dx = pose.xMM - before.xMM
        let dy = pose.yMM - before.yMM
        let dz = pose.zMM - before.zMM
        let dyaw = pose.yaw - before.yaw
        for index in fixture.beams.indices {
            fixture.beams[index].xMM += dx
            fixture.beams[index].yMM += dy
            fixture.beams[index].zMM += dz
            fixture.beams[index].yaw += dyaw
        }
    }

    /// Venue position of each cell. A stored beam pose wins. Otherwise the cell sits on the fixture body.
    public static func cellPoses(
        _ fixture: Fixture,
        cells: [BeamCell],
        room: StageRoom,
        symbolWidthMM: Double = 400
    ) -> [BeamPose] {
        let pose = millimeters(fixture, room: room)
        let yaw = pose.yaw * .pi / 180
        return cells.map { cell in
            if let stored = fixture.beams.first(where: { $0.id == cell.id }) {
                return stored
            }
            let localX = (cell.x - 0.5) * symbolWidthMM
            let localY = (cell.y - 0.5) * symbolWidthMM
            return BeamPose(
                id: cell.id,
                xMM: pose.xMM + localX * cos(yaw) - localY * sin(yaw),
                yMM: pose.yMM + localX * sin(yaw) + localY * cos(yaw),
                zMM: pose.zMM,
                yaw: pose.yaw + cell.rotation,
                pitch: pose.pitch,
                roll: pose.roll
            )
        }
    }

    public static func storeCells(
        _ fixture: inout Fixture,
        cells: [BeamCell],
        room: StageRoom,
        symbolWidthMM: Double = 400
    ) {
        let poses = cellPoses(fixture, cells: cells, room: room, symbolWidthMM: symbolWidthMM)
        fixture.beams = poses
    }

    /// Rotate a venue vector by the fixture rigging. +X is stage right, +Y is downstage, +Z is up.
    /// The matrix is the same one `matrixText` writes.
    public static func rotate(x: Double, y: Double, z: Double, by pose: VenuePose) -> (x: Double, y: Double, z: Double) {
        let r = orientation(pose)
        return (
            r.r00 * x + r.r01 * y + r.r02 * z,
            r.r10 * x + r.r11 * y + r.r12 * z,
            r.r20 * x + r.r21 * y + r.r22 * z
        )
    }

    /// MVR matrix, row-major 3×3 then translation. Yaw, pitch, and roll are degrees.
    public static func matrixText(_ pose: VenuePose) -> String {
        let r = orientation(pose)
        return "{\(n(r.r00)),\(n(r.r01)),\(n(r.r02))}{\(n(r.r10)),\(n(r.r11)),\(n(r.r12))}{\(n(r.r20)),\(n(r.r21)),\(n(r.r22))}{\(n(pose.xMM)),\(n(pose.yMM)),\(n(pose.zMM))}"
    }

    private static func orientation(_ pose: VenuePose) -> (r00: Double, r01: Double, r02: Double, r10: Double, r11: Double, r12: Double, r20: Double, r21: Double, r22: Double) {
        let yaw = pose.yaw * .pi / 180
        let pitch = pose.pitch * .pi / 180
        let roll = pose.roll * .pi / 180
        let cy = cos(yaw), sy = sin(yaw)
        let cp = cos(pitch), sp = sin(pitch)
        let cr = cos(roll), sr = sin(roll)
        return (
            cy * cp,
            cy * sp * sr - sy * cr,
            cy * sp * cr + sy * sr,
            sy * cp,
            sy * sp * sr + cy * cr,
            sy * sp * cr - cy * sr,
            -sp,
            cp * sr,
            cp * cr
        )
    }

    public static func pose(fromMatrix text: String) -> VenuePose? {
        var groups: [[Double]] = []
        var current = ""
        var inside = false
        for character in text {
            if character == "{" {
                inside = true
                current = ""
            } else if character == "}" {
                inside = false
                groups.append(current.split(separator: ",").compactMap { Double($0.trimmingCharacters(in: .whitespaces)) })
            } else if inside {
                current.append(character)
            }
        }
        guard groups.count >= 4, groups[0].count >= 3, groups[1].count >= 3, groups[2].count >= 3, groups[3].count >= 3 else {
            return nil
        }
        let r00 = groups[0][0], r10 = groups[1][0], r20 = groups[2][0]
        let r21 = groups[2][1], r22 = groups[2][2]
        let yaw = atan2(r10, r00) * 180 / .pi
        let pitch = atan2(-r20, hypot(r00, r10)) * 180 / .pi
        let roll = atan2(r21, r22) * 180 / .pi
        return VenuePose(xMM: groups[3][0], yMM: groups[3][1], zMM: groups[3][2], yaw: yaw, pitch: pitch, roll: roll)
    }

    private static func n(_ value: Double) -> String {
        String(format: "%.4f", value)
    }
}
