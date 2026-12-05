import SwiftUI

/// A tall Lightkey-style fader. Drag the slot, double-click to reset, or type a percent.
struct ConsoleFader: View {
    var title: String
    @Binding var value: Double
    var resetValue: Double = 1
    var height: CGFloat = 240
    var onCommit: ((Double) -> Void)?
    @State private var typing = false
    @State private var draft = ""

    var body: some View {
        VStack(spacing: 6) {
            Text(title)
                .font(.caption.weight(.semibold))
                .lineLimit(2)
                .multilineTextAlignment(.center)
                .frame(width: 72)
            ZStack(alignment: .bottom) {
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color.white.opacity(0.14))
                    .frame(width: 10)
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.white.opacity(0.55))
                    .frame(width: 6, height: max(8, (height - 22) * value))
                    .padding(.bottom, 8)
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.white)
                    .frame(width: 28, height: 16)
                    .shadow(color: .black.opacity(0.35), radius: 2, y: 1)
                    .offset(y: -((height - 22) * value))
                    .padding(.bottom, 4)
            }
            .frame(width: 46, height: height)
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 0).onChanged { drag in
                let next = min(1, max(0, 1 - (drag.location.y / height)))
                value = next
            }.onEnded { _ in
                onCommit?(value)
            })
            .onTapGesture(count: 2) {
                value = resetValue
                onCommit?(resetValue)
            }
            if typing {
                TextField("%", text: $draft)
                    .frame(width: 56)
                    .textFieldStyle(.roundedBorder)
                    .onSubmit { commitDraft() }
            } else {
                Text(percent)
                    .font(.caption.weight(.bold).monospacedDigit())
                    .frame(width: 64)
                    .onTapGesture {
                        draft = percent.filter(\.isNumber)
                        typing = true
                    }
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(title)
        .accessibilityValue(percent)
    }

    private var percent: String {
        "\(Int((value * 100).rounded()))%"
    }

    private func commitDraft() {
        let number = Double(draft.filter(\.isNumber)) ?? value * 100
        let next = min(1, max(0, number / 100))
        value = next
        onCommit?(next)
        typing = false
    }
}

/// A fader that fills the button it is placed in, so a board fader stays usable at full height.
struct BoardFader: View {
    var title: String
    @Binding var value: Double
    var tint: Color = .white
    var onCommit: ((Double) -> Void)?
    @State private var dragging = false
    @State private var shown = 1.0

    var body: some View {
        GeometryReader { geo in
            let label: CGFloat = 16
            let readout: CGFloat = 16
            let track = max(48, geo.size.height - label - readout - 8)
            VStack(spacing: 2) {
                Text(title)
                    .font(.caption2.weight(.semibold))
                    .lineLimit(1)
                    .frame(maxWidth: .infinity)
                    .frame(height: label)
                trackView(height: track)
                    .frame(height: track)
                Text("\(Int((shown * 100).rounded()))%")
                    .font(.caption2.weight(.bold).monospacedDigit())
                    .frame(height: readout)
            }
        }
        .onAppear { shown = value }
        .onChange(of: value) { _, newValue in
            if !dragging { shown = newValue }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(title)
        .accessibilityValue("\(Int((shown * 100).rounded())) percent")
    }

    private func trackView(height: CGFloat) -> some View {
        ZStack(alignment: .bottom) {
            RoundedRectangle(cornerRadius: 6)
                .fill(Color.white.opacity(0.14))
                .frame(width: 12)
            RoundedRectangle(cornerRadius: 4)
                .fill(tint.opacity(0.9))
                .frame(width: 8, height: max(8, (height - 10) * shown))
            RoundedRectangle(cornerRadius: 3)
                .fill(Color.white)
                .frame(width: 30, height: 18)
                .shadow(color: .black.opacity(0.35), radius: 2, y: 1)
                .offset(y: -((height - 20) * shown))
        }
        .frame(maxWidth: .infinity)
        .contentShape(Rectangle())
        .gesture(DragGesture(minimumDistance: 0).onChanged { drag in
            dragging = true
            let next = min(1, max(0, 1 - (drag.location.y / max(height, 1))))
            shown = next
            value = next
        }.onEnded { _ in
            dragging = false
            onCommit?(shown)
        })
        .onTapGesture(count: 2) {
            shown = 1
            value = 1
            onCommit?(1)
        }
    }
}
