import SwiftUI
import LightEngine

/// Effect pad panel (stub): finger painting with fading trails, colors from a fixed palette for now.
struct EffectPadPanel: View {
    @State private var pad = PadState(cols: 16, rows: 8, halfLife: 0.6)
    @State private var lastTick = Date()
    let palette = PadPalette(high: PadRGB(1, 1, 1), mid: PadRGB(0.2, 0.4, 1), low: PadRGB(0.5, 0, 1))

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Effect Pad").font(.headline)
                Spacer()
                Button("Clear") { pad.clear() }
            }
            TimelineView(.animation) { timeline in
                EffectPadView(cols: pad.cols, rows: pad.rows, colors: pad.colors(palette), onStroke: { x, y in
                    pad.paint(PadGrid.brush(x: x, y: y, radius: 0.12, cols: pad.cols, rows: pad.rows))
                })
                .onChange(of: timeline.date) { _, now in
                    let dt = now.timeIntervalSince(lastTick)
                    lastTick = now
                    pad.tick(dt: min(0.1, max(0, dt)))
                }
            }
            .frame(minWidth: 320, minHeight: 160)
        }
        .padding()
    }
}