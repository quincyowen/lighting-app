import Foundation

/// Where a fixture sits on the 2D stage plan, and how a drag is written back into the show.
/// X is 0 at stage left and 1 at stage right. Y is 0 upstage and 1 downstage.
public enum StagePlacement {
    public static func clamp(_ value: Double) -> Double {
        min(1, max(0, value))
    }

    /// Normalized plot point. A fixture with no stored position uses a patch-order grid.
    public static func point(of fixture: Fixture, index: Int, count: Int, room: StageRoom) -> (x: Double, y: Double) {
        if fixture.stageX != nil || fixture.stageY != nil || fixture.xMM != nil || fixture.yMM != nil {
            let pose = VenueMath.millimeters(fixture, room: room, index: index, count: max(count, 1))
            let x = room.widthMM > 0 ? pose.xMM / room.widthMM : 0
            let y = room.depthMM > 0 ? pose.yMM / room.depthMM : 0
            return (clamp(x), clamp(y))
        }
        let column = index % 6
        let row = index / 6
        return (clamp(0.12 + Double(column) * 0.15), clamp(0.18 + Double(row) * 0.22))
    }

    /// Store a drag. `x` and `y` are normalized stage coordinates. The millimetre pose and the plot coordinates stay in step.
    public static func place(_ fixture: inout Fixture, x: Double, y: Double, room: StageRoom, index: Int = 0, count: Int = 1) {
        var pose = VenueMath.millimeters(fixture, room: room, index: index, count: max(count, 1))
        pose.xMM = clamp(x) * room.widthMM
        pose.yMM = clamp(y) * room.depthMM
        VenueMath.write(pose, to: &fixture, room: room)
    }
}
