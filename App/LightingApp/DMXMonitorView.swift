import SwiftUI
import LightEngine

/// 512 DMX slots for one universe, filled from the frame that would be transmitted.
struct DMXMonitorView: View {
    @EnvironmentObject private var session: ShowSession
    @State private var universe = 1

    private var universes: [Int] {
        let transmitted = session.dmxUniverses.keys.sorted()
        if !transmitted.isEmpty { return transmitted }
        let rendered = session.rendered.universes.keys.sorted()
        if !rendered.isEmpty { return rendered }
        let patched = Set(session.show.fixtures.map(\.universe)).sorted()
        return patched.isEmpty ? [1] : patched
    }

    private var slots: [UInt8] {
        if let sent = session.dmxUniverses[universe] {
            return RenderedFrame.normalize(sent)
        }
        return RenderedFrame.normalize(session.rendered.universes[universe] ?? [])
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("DMX output")
                .font(.headline)
            Text(DeskOutput.plan(session.show.settings).note)
                .font(.caption)
                .foregroundStyle(ConsoleTheme.secondary)
                .fixedSize(horizontal: false, vertical: true)
            if let warning = OutputStatus.warning(settings: session.show.settings, output: nil) {
                Label(warning, systemImage: "exclamationmark.triangle.fill")
                    .font(.caption)
                    .foregroundStyle(Color.orange)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("output-warning")
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(universes, id: \.self) { id in
                        Button("Universe \(id)") { universe = id }
                            .buttonStyle(ConsoleChipStyle(selected: universe == id))
                    }
                }
            }
            Text("\(liveCount) of 512 above zero")
                .font(.caption2)
                .foregroundStyle(ConsoleTheme.secondary)
            VStack(spacing: 0) {
                Grid(horizontalSpacing: 2, verticalSpacing: 2) {
                    ForEach(0..<16, id: \.self) { row in
                        GridRow {
                            ForEach(1...32, id: \.self) { column in
                                cell(row * 32 + column)
                            }
                        }
                    }
                }
                .padding(2)
            }
        }
        .padding(10)
        .background(ConsoleTheme.panel)
        .accessibilityIdentifier(AX.dmxMonitor)
        .onChange(of: universes) { _, ids in
            if !ids.contains(universe) { universe = ids.first ?? 1 }
        }
        .onAppear {
            if !universes.contains(universe) { universe = universes.first ?? 1 }
        }
    }

    private var liveCount: Int {
        slots.reduce(0) { $1 > 0 ? $0 + 1 : $0 }
    }

    private func cell(_ address: Int) -> some View {
        let value = Int(slots[address - 1])
        let gain = Double(value) / 255
        return RoundedRectangle(cornerRadius: 2)
            .fill(value == 0 ? Color.white.opacity(0.05) : Color(red: 0.95, green: 0.62, blue: 0.22).opacity(0.28 + 0.72 * gain))
            .frame(height: 18)
            .overlay {
                if value > 0 {
                    Text("\(value)")
                        .font(.system(size: 7, weight: .semibold))
                        .foregroundStyle(Color.black.opacity(0.85))
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                }
            }
            .help("\(universe).\(address) = \(value)")
            .accessibilityLabel("Universe \(universe) address \(address) value \(value)")
    }
}
