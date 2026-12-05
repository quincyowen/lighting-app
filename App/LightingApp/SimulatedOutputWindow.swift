import SwiftUI
import LightEngine

/// Stage picture and DMX monitor for a show with no rig connected.
struct SimulatedOutputWindow: View {
    @EnvironmentObject private var session: ShowSession

    var body: some View {
        VStack(spacing: 0) {
            header
            HStack(spacing: 0) {
                StageVisualizerView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                DMXMonitorView()
                    .frame(width: 440)
            }
        }
        .frame(minWidth: 980, minHeight: 640)
        .background(ConsoleTheme.background)
        .foregroundStyle(ConsoleTheme.text)
        .preferredColorScheme(.dark)
    }

    private var header: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 2) {
                Text(session.show.name)
                    .font(.headline)
                Text("Simulated output shows the rendered frame when no Art-Net or sACN node answers.")
                    .font(.caption)
                    .foregroundStyle(ConsoleTheme.secondary)
            }
            Spacer()
            Toggle("Simulated output", isOn: simulated)
                .toggleStyle(.switch)
                .disabled(session.locked)
            if session.rendered.blackout {
                Text("BLACKOUT")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(ConsoleTheme.blackout)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(ConsoleTheme.panel)
    }

    private var simulated: Binding<Bool> {
        Binding(
            get: { session.show.settings.simulateOutput },
            set: { on in
                session.edit { $0.settings.simulateOutput = on }
            }
        )
    }
}
