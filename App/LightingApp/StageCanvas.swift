import SwiftUI
import LightEngine

struct StageCanvas: View {
    @EnvironmentObject private var session: ShowSession
    var interactive = true
    @State private var dragOrigin: [String: CGPoint] = [:]

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .topLeading) {
                stageFloor
                VStack(alignment: .leading, spacing: 6) {
                    Text("Stage")
                        .font(.headline)
                    legend
                    Spacer()
                    Text("Audience")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(ConsoleTheme.secondary)
                        .frame(maxWidth: .infinity)
                        .padding(.bottom, 8)
                }
                .padding(12)
                .allowsHitTesting(false)

                ForEach(session.show.scene?.references ?? []) { reference in
                    referenceMark(reference, in: geo.size)
                }
                ForEach(Array(session.show.fixtures.enumerated()).filter { !$0.element.isParked }, id: \.element.id) { index, fixture in
                    fixtureGlyph(fixture, index: index, in: geo.size)
                }
            }
        }
        .background(ConsoleTheme.background)
        .accessibilityIdentifier(AX.stage)
    }

    private var stageFloor: some View {
        LinearGradient(
            colors: [
                Color(red: 0.16, green: 0.17, blue: 0.22),
                Color(red: 0.07, green: 0.08, blue: 0.10),
            ],
            startPoint: .top,
            endPoint: .bottom
        )
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(Color.white.opacity(0.18))
                .frame(height: 2)
                .padding(.bottom, 28)
        }
    }

    private var legend: some View {
        HStack(spacing: 10) {
            ForEach(session.show.playbacks, id: \.id) { playback in
                HStack(spacing: 4) {
                    Circle()
                        .strokeBorder(ConsoleTheme.playback(playback.id, order: session.playbackOrder), lineWidth: 2)
                        .frame(width: 10, height: 10)
                    Text(playback.name)
                        .font(.caption2)
                        .foregroundStyle(ConsoleTheme.secondary)
                }
            }
        }
    }

    private func referenceMark(_ reference: StageReference, in size: CGSize) -> some View {
        let x = min(1, max(0, reference.x / 10_000))
        let y = min(1, max(0, reference.y / 10_000))
        return RoundedRectangle(cornerRadius: 2)
            .stroke(Color.white.opacity(0.45), lineWidth: 1)
            .frame(width: reference.kind == "truss" ? 28 : 14, height: 8)
            .position(x: x * size.width, y: y * size.height)
            .allowsHitTesting(false)
    }

    private func fixtureGlyph(_ fixture: Fixture, index: Int, in size: CGSize) -> some View {
        let spot = FixtureMath.position(of: fixture, index: index)
        let look = session.looks[fixture.id] ?? FixtureLook(red: 0, green: 0, blue: 0, dimmer: 0, pan: 0.5, tilt: 0.5, outline: nil)
        let selected = session.selectedFixtureIDs.contains(fixture.id)
        let cells = beamCells(fixture)
        return VStack(spacing: 4) {
            ZStack {
                ForEach(cells) { cell in
                    beamMark(fixture: fixture, cell: cell, look: look, selected: selected, count: cells.count)
                }
            }
            .frame(width: cells.count > 1 ? 72 : 36, height: cells.count > 1 ? 28 : 36)
            .rotationEffect(.degrees(fixture.rotation ?? 0))
            Text(fixture.name)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(ConsoleTheme.text)
                .lineLimit(1)
        }
        .frame(width: 96)
        .position(x: spot.x * size.width, y: spot.y * size.height)
        .gesture(drag(fixture, index: index, size: size, enabled: interactive))
        .onTapGesture {
            guard interactive else { return }
            session.toggleFixture(fixture.id, exclusive: true)
        }
    }

    private func beamCells(_ fixture: Fixture) -> [BeamCell] {
        guard let type = session.show.fixtureTypes.first(where: { $0.id == fixture.typeID }),
              let mode = type.modes.first(where: { $0.id == fixture.modeID }),
              let beams = mode.beams, beams.cells.count > 1 else {
            return [BeamCell(id: "fixture", column: 0, row: 0, x: 0.5, y: 0.5)]
        }
        return beams.cells
    }

    private func beamMark(fixture: Fixture, cell: BeamCell, look: FixtureLook, selected: Bool, count: Int) -> some View {
        let color = beamColor(fixture: fixture, cell: cell, fallback: look)
        return Circle()
            .fill(color)
            .overlay(Circle().stroke(session.outlineColor(look.outline), lineWidth: selected ? 2 : 1.5))
            .frame(width: count > 1 ? 10 : 36, height: count > 1 ? 10 : 36)
            .rotationEffect(.degrees(cell.rotation))
            .offset(x: count > 1 ? (cell.x - 0.5) * 64 : 0, y: count > 1 ? (cell.y - 0.5) * 18 : 0)
    }

    private func beamColor(fixture: Fixture, cell: BeamCell, fallback: FixtureLook) -> Color {
        guard cell.dimmer != nil || cell.red != nil else { return fallback.display }
        let dimmer = session.level(fixture: fixture.id, attribute: cell.dimmer ?? "dimmer") ?? fallback.dimmer
        let red = session.level(fixture: fixture.id, attribute: cell.red ?? "red") ?? fallback.red
        let green = session.level(fixture: fixture.id, attribute: cell.green ?? "green") ?? fallback.green
        let blue = session.level(fixture: fixture.id, attribute: cell.blue ?? "blue") ?? fallback.blue
        return Color(red: red * dimmer, green: green * dimmer, blue: blue * dimmer)
    }

    private func drag(_ fixture: Fixture, index: Int, size: CGSize, enabled: Bool) -> some Gesture {
        DragGesture(minimumDistance: 4)
            .onChanged { value in
                guard enabled else { return }
                if dragOrigin[fixture.id] == nil {
                    dragOrigin[fixture.id] = FixtureMath.position(of: fixture, index: index)
                    session.toggleFixture(fixture.id, exclusive: true)
                }
                let origin = dragOrigin[fixture.id] ?? .zero
                session.moveFixture(
                    fixture.id,
                    x: origin.x + value.translation.width / max(size.width, 1),
                    y: origin.y + value.translation.height / max(size.height, 1)
                )
            }
            .onEnded { _ in
                dragOrigin[fixture.id] = nil
            }
    }
}
