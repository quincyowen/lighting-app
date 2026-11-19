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

                ForEach(Array(session.show.fixtures.enumerated()), id: \.element.id) { index, fixture in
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

    private func fixtureGlyph(_ fixture: Fixture, index: Int, in size: CGSize) -> some View {
        let spot = FixtureMath.position(of: fixture, index: index)
        let look = session.looks[fixture.id] ?? FixtureLook(red: 0, green: 0, blue: 0, dimmer: 0, outline: nil)
        let selected = session.selectedFixtureIDs.contains(fixture.id)
        return VStack(spacing: 4) {
            Circle()
                .fill(look.display)
                .overlay(Circle().stroke(Color.black.opacity(0.45), lineWidth: 4))
                .overlay(Circle().stroke(session.outlineColor(look.outline), lineWidth: selected ? 4 : 3))
                .overlay {
                    if selected {
                        Circle().stroke(Color.white, lineWidth: 1).padding(2)
                    }
                }
                .frame(width: 36, height: 36)
                .shadow(color: look.display.opacity(0.8), radius: look.dimmer > 0.05 ? 12 : 0)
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
