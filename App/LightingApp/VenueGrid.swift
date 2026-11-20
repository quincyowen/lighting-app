import SwiftUI
import LightEngine

/// A metre grid for placing fixtures when the show has no plot yet.
struct VenueGrid: View {
    @EnvironmentObject private var session: ShowSession

    private var room: StageRoom { PlotMath.room(session.show) }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Button("Place fixtures without a position") { session.placeFixturesWithoutAPosition() }
                Button("Store beam positions") { session.storeBeamPositions() }
            }
            .buttonStyle(ConsoleChipStyle(selected: false))
            Text("One square is one metre. Click a fixture to select it, or click an empty square to move the selection there.")
                .font(.caption)
                .foregroundStyle(ConsoleTheme.secondary)
            grid
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            HStack {
                Stepper("Height \(Int(selectedZ / 1000)) m", value: heightBinding, in: 0...room.heightMM, step: 500)
                Stepper("Yaw \(Int(selectedYaw))°", value: yawBinding, in: -180...180, step: 15)
            }
        }
        .padding(12)
        .background(ConsoleTheme.panel)
    }

    private var grid: some View {
        GeometryReader { geo in
            Canvas { context, size in
                let rect = CGRect(origin: .zero, size: size).insetBy(dx: 12, dy: 12)
                context.stroke(Path(rect), with: .color(.white.opacity(0.4)), lineWidth: 1)
                let columns = max(1, Int(room.widthMM / 1_000))
                let rows = max(1, Int(room.depthMM / 1_000))
                for column in 1..<columns {
                    let x = rect.minX + rect.width * Double(column) / Double(columns)
                    var path = Path()
                    path.move(to: CGPoint(x: x, y: rect.minY))
                    path.addLine(to: CGPoint(x: x, y: rect.maxY))
                    context.stroke(path, with: .color(.white.opacity(0.12)), lineWidth: 1)
                }
                for row in 1..<rows {
                    let y = rect.minY + rect.height * Double(row) / Double(rows)
                    var path = Path()
                    path.move(to: CGPoint(x: rect.minX, y: y))
                    path.addLine(to: CGPoint(x: rect.maxX, y: y))
                    context.stroke(path, with: .color(.white.opacity(0.12)), lineWidth: 1)
                }
                for (index, fixture) in session.show.fixtures.enumerated() {
                    let pose = VenueMath.millimeters(fixture, room: room, index: index, count: session.show.fixtures.count)
                    let point = plotPoint(pose, in: rect)
                    let selected = session.selectedFixtureIDs.contains(fixture.id)
                    let mark = Path(ellipseIn: CGRect(x: point.x - 7, y: point.y - 7, width: 14, height: 14))
                    context.stroke(mark, with: .color(selected ? .yellow : .white), lineWidth: selected ? 2 : 1)
                    context.draw(Text(fixture.name).font(.system(size: 9)), at: CGPoint(x: point.x, y: point.y + 14))
                    if let type = session.show.fixtureTypes.first(where: { $0.id == fixture.typeID }),
                       let mode = type.modes.first(where: { $0.id == fixture.modeID }),
                       let cells = mode.beams?.cells, cells.count > 1 {
                        for cell in VenueMath.cellPoses(fixture, cells: cells, room: room, symbolWidthMM: type.physical?.widthMM ?? 400) {
                            let beam = plotPoint(cell.pose, in: rect)
                            let dot = Path(ellipseIn: CGRect(x: beam.x - 2, y: beam.y - 2, width: 4, height: 4))
                            context.fill(dot, with: .color(.cyan))
                        }
                    }
                }
            }
            .gesture(
                SpatialTapGesture()
                    .onEnded { value in
                        place(at: value.location, size: geo.size)
                    }
            )
        }
        .background(Color.black.opacity(0.25))
    }

    private func place(at location: CGPoint, size: CGSize) {
        let rect = CGRect(origin: .zero, size: size).insetBy(dx: 12, dy: 12)
        guard rect.width > 1, rect.height > 1 else { return }
        if let hit = fixture(at: location, in: rect) {
            session.toggleFixture(hit, exclusive: true)
            return
        }
        let columns = max(1, room.widthMM / 1_000)
        let rows = max(1, room.depthMM / 1_000)
        let across = min(0.999, max(0, (location.x - rect.minX) / rect.width))
        let depth = min(0.999, max(0, (location.y - rect.minY) / rect.height))
        let column = floor(across * columns)
        let row = floor(depth * rows)
        if session.selectedFixtureIDs.isEmpty, let first = session.show.fixtures.first(where: { $0.xMM == nil && $0.stageX == nil }) {
            session.toggleFixture(first.id, exclusive: true)
        }
        session.placeSelection(xMM: (column + 0.5) * 1_000, yMM: (row + 0.5) * 1_000)
    }

    private func plotPoint(_ pose: VenuePose, in rect: CGRect) -> CGPoint {
        CGPoint(
            x: rect.minX + rect.width * pose.xMM / max(room.widthMM, 1),
            y: rect.minY + rect.height * pose.yMM / max(room.depthMM, 1)
        )
    }

    private func fixture(at location: CGPoint, in rect: CGRect) -> String? {
        for (index, fixture) in session.show.fixtures.enumerated() {
            let pose = VenueMath.millimeters(fixture, room: room, index: index, count: session.show.fixtures.count)
            let mark = plotPoint(pose, in: rect)
            if hypot(mark.x - location.x, mark.y - location.y) < 16 { return fixture.id }
        }
        return nil
    }

    private var selectedZ: Double {
        guard let id = session.selectedFixtureIDs.first,
              let fixture = session.show.fixtures.first(where: { $0.id == id }) else { return room.heightMM * 0.75 }
        return VenueMath.millimeters(fixture, room: room).zMM
    }

    private var selectedYaw: Double {
        guard let id = session.selectedFixtureIDs.first,
              let fixture = session.show.fixtures.first(where: { $0.id == id }) else { return 0 }
        return VenueMath.millimeters(fixture, room: room).yaw
    }

    private var heightBinding: Binding<Double> {
        Binding(get: { selectedZ }, set: { session.setSelectionPose(zMM: $0) })
    }

    private var yawBinding: Binding<Double> {
        Binding(get: { selectedYaw }, set: { session.setSelectionPose(yaw: $0) })
    }
}
