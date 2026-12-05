import AppKit
import SwiftUI
import LightEngine

/// Top-down stage. Each patched fixture sits on the plan, shows the rendered color and intensity,
/// and a mover draws its beam. Dragging a fixture stores the new position in the show.
struct StageVisualizerView: View {
    @EnvironmentObject private var session: ShowSession
    @State private var dragOrigin: [String: CGPoint] = [:]

    var body: some View {
        GeometryReader { geo in
            let size = geo.size
            let room = PlotMath.room(session.show)
            ZStack(alignment: .topLeading) {
                floor(in: size)
                if let preview = session.effectPadPreview {
                    effectPaint(preview, in: size)
                }
                ForEach(Array(session.show.fixtures.enumerated()).filter { !$0.element.isParked }, id: \.element.id) { index, fixture in
                    let spot = StagePlacement.point(of: fixture, index: index, count: session.show.fixtures.count, room: room)
                    let live = session.rendered.fixtures.first { $0.id == fixture.id }
                    beam(fixture: fixture, live: live, spot: spot, in: size)
                }
                ForEach(Array(session.show.fixtures.enumerated()).filter { !$0.element.isParked }, id: \.element.id) { index, fixture in
                    fixtureMark(fixture, index: index, room: room, in: size)
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text("Stage")
                        .font(.headline)
                    Text("Drag a fixture to place it. It snaps to a grid; hold Option to place it freely. The position is saved in the show.")
                        .font(.caption)
                        .foregroundStyle(ConsoleTheme.secondary)
                    Spacer()
                    Text("Audience")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(ConsoleTheme.secondary)
                        .frame(maxWidth: .infinity)
                }
                .padding(12)
                .allowsHitTesting(false)
            }
        }
        .accessibilityIdentifier(AX.stageVisualizer)
    }

    private func floor(in size: CGSize) -> some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.16, green: 0.18, blue: 0.24),
                    Color(red: 0.07, green: 0.08, blue: 0.11),
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.white.opacity(0.18), lineWidth: 1)
                .padding(.horizontal, size.width * 0.08)
                .padding(.vertical, size.height * 0.08)
            Rectangle()
                .fill(Color.white.opacity(0.2))
                .frame(height: 2)
                .padding(.horizontal, size.width * 0.12)
                .padding(.bottom, 36)
                .frame(maxHeight: .infinity, alignment: .bottom)
        }
    }

    private func effectPaint(_ preview: EffectPadPreview, in size: CGSize) -> some View {
        Canvas { context, _ in
            guard preview.cols > 0, preview.rows > 0 else { return }
            let cw = size.width / CGFloat(preview.cols)
            let ch = size.height / CGFloat(preview.rows)
            for row in 0..<preview.rows {
                for col in 0..<preview.cols {
                    let index = row * preview.cols + col
                    let rgb = index < preview.colors.count ? preview.colors[index] : PadRGB(0, 0, 0)
                    let peak = max(rgb.r, max(rgb.g, rgb.b))
                    if peak < 0.04 { continue }
                    let rect = CGRect(x: CGFloat(col) * cw, y: CGFloat(row) * ch, width: cw + 0.5, height: ch + 0.5)
                    context.fill(Path(rect), with: .color(Color(red: rgb.r, green: rgb.g, blue: rgb.b)))
                }
            }
        }
        .frame(width: size.width, height: size.height)
        .allowsHitTesting(false)
    }

    private func beam(fixture: Fixture, live: FixtureRender?, spot: (x: Double, y: Double), in size: CGSize) -> some View {
        let aim = live?.beam ?? BeamAim(dx: 0, dy: 0.12)
        let dimmer = live?.dimmer ?? 0
        let mover = live?.mover ?? false
        let origin = CGPoint(x: spot.x * size.width, y: spot.y * size.height)
        let end = CGPoint(x: origin.x + aim.dx * size.width, y: origin.y + aim.dy * size.height)
        let color = lampColor(live).opacity(mover ? max(0.18, dimmer) : dimmer)
        return Path { path in
            path.move(to: origin)
            path.addLine(to: end)
        }
        .stroke(color, style: StrokeStyle(lineWidth: mover ? 7 : 4, lineCap: .round))
        .frame(width: size.width, height: size.height, alignment: .topLeading)
        .allowsHitTesting(false)
    }

    private func fixtureMark(_ fixture: Fixture, index: Int, room: StageRoom, in size: CGSize) -> some View {
        let spot = StagePlacement.point(of: fixture, index: index, count: session.show.fixtures.count, room: room)
        let live = session.rendered.fixtures.first { $0.id == fixture.id }
        let selected = session.selectedFixtureIDs.contains(fixture.id)
        let dimmer = live?.dimmer ?? 0
        return VStack(spacing: 3) {
            Circle()
                .fill(lampColor(live))
                .overlay(Circle().stroke(session.outlineColor(live?.owner), lineWidth: selected ? 3 : 1.5))
                .frame(width: 28, height: 28)
                .shadow(color: lampColor(live).opacity(dimmer), radius: 10)
            Text(fixture.name)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(ConsoleTheme.text)
                .lineLimit(1)
            Text(intensityText(dimmer))
                .font(.caption2)
                .foregroundStyle(ConsoleTheme.secondary)
        }
        .frame(width: 88)
        .position(x: spot.x * size.width, y: spot.y * size.height)
        .gesture(drag(fixture, index: index, room: room, size: size))
        .onTapGesture {
            guard !session.locked else { return }
            session.toggleFixture(fixture.id, exclusive: true)
        }
    }

    private func lampColor(_ live: FixtureRender?) -> Color {
        guard let live else { return Color.white.opacity(0.08) }
        let gain = max(0, min(1, live.dimmer))
        return Color(red: live.red * gain, green: live.green * gain, blue: live.blue * gain)
    }

    private func intensityText(_ dimmer: Double) -> String {
        "\(Int((max(0, min(1, dimmer)) * 100).rounded()))%"
    }

    private func drag(_ fixture: Fixture, index: Int, room: StageRoom, size: CGSize) -> some Gesture {
        DragGesture(minimumDistance: 4)
            .onChanged { value in
                guard !session.locked, size.width > 1, size.height > 1 else { return }
                if dragOrigin[fixture.id] == nil {
                    let spot = StagePlacement.point(of: fixture, index: index, count: session.show.fixtures.count, room: room)
                    dragOrigin[fixture.id] = CGPoint(x: spot.x, y: spot.y)
                    session.toggleFixture(fixture.id, exclusive: true)
                }
                let origin = dragOrigin[fixture.id] ?? .zero
                 session.dragFixtureOnStage(
                    fixture.id,
                    x: origin.x + value.translation.width / size.width,
                    y: origin.y + value.translation.height / size.height,
                    snap: NSEvent.modifierFlags.contains(.option) ? 0 : 40
                )
            }
            .onEnded { _ in
                dragOrigin[fixture.id] = nil
            }
    }
}
