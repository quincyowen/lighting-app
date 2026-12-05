import SwiftUI
import LightEngine

/// The paint the stage visualizer draws while the effect pad is sending to the rig.
struct EffectPadPreview: Equatable {
    var cols: Int
    var rows: Int
    var colors: [PadRGB]
}

/// Finger-paint effect pad. Strokes, swipes, and particle bursts decay on a canvas,
/// then the engine samples that canvas at each fixture's stage position.
struct EffectPadPanel: View {
    @EnvironmentObject private var session: ShowSession
    @State private var sendToLights = false
    @State private var pad = EffectPad(width: 32, height: 18, trailSeconds: 0.7, master: 1)
    @State private var painting = false
    @State private var lastTick = Date()

    private var markers: [PadPoint] {
        let room = PlotMath.room(session.show)
        let count = session.show.fixtures.count
        return session.show.fixtures.enumerated().map { index, fixture in
            let spot = StagePlacement.point(of: fixture, index: index, count: count, room: room)
            return PadPoint(x: spot.x, y: spot.y)
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Effect Pad").font(.headline)
                Spacer()
                Toggle("Send to lights", isOn: $sendToLights)
                    .toggleStyle(.switch)
                    .onChange(of: sendToLights) { _, on in
                        if on {
                            push()
                        } else {
                            session.setEffectPad(pad, enabled: false)
                            session.effectPadPreview = nil
                        }
                    }
                Button("Clear") {
                    pad.clear()
                    if sendToLights { push() } else { session.effectPadPreview = nil }
                }
            }
            HStack(spacing: 12) {
                Picker("Brush", selection: $pad.brush) {
                    Text("Dot").tag(EffectPad.Brush.dot)
                    Text("Swipe").tag(EffectPad.Brush.swipe)
                    Text("Burst").tag(EffectPad.Brush.burst)
                }
                .pickerStyle(.segmented)
                .frame(maxWidth: 280)
                Text(brushHelp)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            HStack(spacing: 16) {
                labeledSlider("Trail", value: $pad.trailSeconds, range: 0.05...3, readout: String(format: "%.1f s", pad.trailSeconds))
                labeledSlider("Master", value: $pad.master, range: 0...1, readout: "\(Int((min(1, max(0, pad.master)) * 100).rounded()))%")
            }
            HStack(spacing: 6) {
                Text("Palette").font(.caption).foregroundStyle(.secondary)
                ForEach(Array(pad.palette.enumerated()), id: \.offset) { index, color in
                    Circle()
                        .fill(Color(red: color.r, green: color.g, blue: color.b))
                        .frame(width: 18, height: 18)
                        .overlay(Circle().stroke(index == pad.colorIndex ? Color.white : Color.white.opacity(0.25), lineWidth: index == pad.colorIndex ? 2 : 1))
                        .onTapGesture { pad.colorIndex = index }
                }
            }
            Text("Intensity is highest-takes-precedence with playbacks. Color blends back as the trail fades. Park and blackout still win.")
                .font(.caption2)
                .foregroundStyle(.secondary)
            TimelineView(.animation) { timeline in
                EffectPadView(
                    cols: pad.width,
                    rows: pad.height,
                    colors: pad.displayColors(),
                    markers: markers,
                    onStroke: { x, y in
                        if painting {
                            pad.continueStroke(x: x, y: y)
                        } else {
                            pad.adoptPalette(session.effectPalette())
                            pad.beginStroke(x: x, y: y)
                            painting = true
                        }
                    },
                    onEnd: {
                        pad.endStroke()
                        painting = false
                        if sendToLights { push() }
                    }
                )
                .onChange(of: timeline.date) { _, now in
                    let dt = min(0.1, max(0, now.timeIntervalSince(lastTick)))
                    lastTick = now
                    pad.adoptPalette(session.effectPalette())
                    pad.tick(dt: dt)
                    if sendToLights { push() }
                }
            }
            .frame(minWidth: 420, minHeight: 220)
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
        .padding()
        .onAppear {
            pad.adoptPalette(session.effectPalette())
            lastTick = Date()
        }
        .onDisappear {
            if sendToLights { session.setEffectPad(pad, enabled: false) }
            session.effectPadPreview = nil
        }
    }

    private var brushHelp: String {
        switch pad.brush {
        case .dot: return "Dot stamps a soft disk."
        case .swipe: return "Swipe sends a wave along the flick."
        case .burst: return "Burst throws particles that paint as they fly."
        }
    }

    private func labeledSlider(_ title: String, value: Binding<Double>, range: ClosedRange<Double>, readout: String) -> some View {
        HStack(spacing: 6) {
            Text(title).font(.caption).frame(width: 44, alignment: .leading)
            Slider(value: value, in: range)
            Text(readout).font(.caption.monospacedDigit()).frame(width: 44, alignment: .trailing)
        }
    }

    private func push() {
        session.effectPadPreview = EffectPadPreview(cols: pad.width, rows: pad.height, colors: pad.displayColors())
        session.setEffectPad(pad, enabled: true)
    }
}
