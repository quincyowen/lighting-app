import SwiftUI
import LightEngine

/// Effect pad panel: finger painting with fading trails, plus quick swipes that fire outward chases.
/// Colors come from a fixed palette for now.
struct EffectPadPanel: View {
    @EnvironmentObject private var session: ShowSession
    @State private var sendToLights = false
    @State private var pad = PadState(cols: 16, rows: 8, halfLife: 0.6)
    @State private var hits = PadHits(cols: 16, rows: 8, speed: 24, width: 2)
    @State private var lastTick = Date()
    @State private var strokeStart: (x: Double, y: Double, time: Double)?
    @State private var strokeEnd: (x: Double, y: Double)?
    let palette = PadPalette(high: PadRGB(1, 1, 1), mid: PadRGB(0.2, 0.4, 1), low: PadRGB(0.5, 0, 1))

    private static func now() -> Double { Date().timeIntervalSinceReferenceDate }

    private func colors(at time: Double) -> [PadRGB] {
        PadCompose.levels(state: pad, hits: hits, at: time).map { palette.color(level: $0).scaled($0) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Effect Pad").font(.headline)
                Spacer()
                Text("Drag to paint · quick swipe for a hit").font(.caption).foregroundStyle(.secondary)
                Toggle("Send to lights", isOn: $sendToLights)
                    .toggleStyle(.switch)
                    .onChange(of: sendToLights) { _, on in
                        if !on { session.setPadOutput(levels: [], colors: [], cols: pad.cols, rows: pad.rows, enabled: false) }
                    }
                Button("Clear") { pad.clear(); hits.active = [] }
            }
            TimelineView(.animation) { timeline in
                EffectPadView(
                    cols: pad.cols,
                    rows: pad.rows,
                    colors: colors(at: timeline.date.timeIntervalSinceReferenceDate),
                    onStroke: { x, y in
                        if strokeStart == nil { strokeStart = (x, y, Self.now()) }
                        strokeEnd = (x, y)
                        pad.paint(PadGrid.brush(x: x, y: y, radius: 0.12, cols: pad.cols, rows: pad.rows))
                    },
                    onEnd: {
                        let t = Self.now()
                        if let s = strokeStart, let e = strokeEnd {
                            _ = PadCompose.handleRelease(startX: s.x, startY: s.y, endX: e.x, endY: e.y, duration: t - s.time, at: t, hits: &hits)
                        }
                        strokeStart = nil
                        strokeEnd = nil
                    }
                )
                .onChange(of: timeline.date) { _, now in
                    let dt = now.timeIntervalSince(lastTick)
                    lastTick = now
                    pad.tick(dt: min(0.1, max(0, dt)))
                    hits.prune(at: now.timeIntervalSinceReferenceDate)
                    if sendToLights {
                        let levels = PadCompose.levels(state: pad, hits: hits, at: now.timeIntervalSinceReferenceDate)
                        session.setPadOutput(levels: levels, colors: levels.map { palette.color(level: $0) }, cols: pad.cols, rows: pad.rows, enabled: true)
                    }
                }
            }
            .frame(minWidth: 320, minHeight: 160)
        }
        .padding()
        .onDisappear {
            if sendToLights { session.setPadOutput(levels: [], colors: [], cols: pad.cols, rows: pad.rows, enabled: false) }
        }
    }
}
