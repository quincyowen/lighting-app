import SwiftUI
import LightEngine

struct AssignControlCard: View {
    @EnvironmentObject private var session: ShowSession
    @State private var mode: HotkeyMode = .press
    @State private var replace = true

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Assign Control").font(.headline)
            Text(session.hotkeyLearnText ?? "Listening")
                .font(.caption)
                .foregroundStyle(ConsoleTheme.secondary)
            Picker("Mode", selection: $mode) {
                Text("Press").tag(HotkeyMode.press)
                Text("Hold").tag(HotkeyMode.hold)
                Text("Toggle").tag(HotkeyMode.toggle)
            }
            .pickerStyle(.segmented)
            .onChange(of: mode) { _, _ in rearm() }
            Toggle("Replace bindings on this item", isOn: $replace)
                .toggleStyle(.checkbox)
                .onChange(of: replace) { _, _ in rearm() }
            if let request = session.assignRequest, !session.bindings(for: request).isEmpty {
                Text(session.bindings(for: request).map(\.inputLabel).joined(separator: "  "))
                    .font(.caption.monospaced())
            }
            HStack {
                Button("Clear") { session.clearAssignedControls() }
                Button("Cancel") { session.cancelAssign() }
                Spacer()
            }
            .buttonStyle(ConsoleChipStyle(selected: false))
        }
        .padding(14)
        .frame(width: 320)
        .background(RoundedRectangle(cornerRadius: 12).fill(ConsoleTheme.panel))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(ConsoleTheme.line, lineWidth: 1))
        .onAppear {
            if let request = session.assignRequest { mode = request.mode }
        }
    }

    private func rearm() {
        guard var request = session.assignRequest else { return }
        request.mode = mode
        request.replace = replace
        session.beginAssign(request)
    }
}

extension View {
    func assignControl(_ request: HotkeyLearn) -> some View {
        modifier(AssignControlModifier(request: request))
    }
}

private struct AssignControlModifier: ViewModifier {
    @EnvironmentObject private var session: ShowSession
    var request: HotkeyLearn

    func body(content: Content) -> some View {
        content
            .contextMenu {
                Button("Assign Control…") { session.beginAssign(request) }
            }
            .overlay(alignment: .topTrailing) {
                let badges = session.bindings(for: request)
                if !badges.isEmpty {
                    Text(badges.map(\.inputLabel).joined(separator: " "))
                        .font(.caption2.monospaced().weight(.semibold))
                        .lineLimit(1)
                        .padding(.horizontal, 4)
                        .padding(.vertical, 1)
                        .background(Capsule().fill(Color.black.opacity(0.55)))
                        .foregroundStyle(.white)
                        .padding(4)
                        .allowsHitTesting(false)
                }
            }
    }
}
