import SwiftUI
import LightEngine

/// Finger-paint canvas. Cells are the effect-pad buffer. Markers are fixture stage positions.
/// Drags report 0...1 points for a mouse or a finger.
struct EffectPadView: View {
    let cols: Int
    let rows: Int
    let colors: [PadRGB]   // cols * rows, row-major, already scaled by the trail
    var markers: [PadPoint] = []
    var onStroke: (Double, Double) -> Void = { _, _ in }
    var onEnd: () -> Void = {}

    var body: some View {
        GeometryReader { geo in
            Canvas { context, size in
                guard cols > 0, rows > 0 else { return }
                let cw = size.width / CGFloat(cols)
                let ch = size.height / CGFloat(rows)
                for r in 0..<rows {
                    for c in 0..<cols {
                        let i = r * cols + c
                        let rgb = i < colors.count ? colors[i] : PadRGB(0, 0, 0)
                        let rect = CGRect(x: CGFloat(c) * cw, y: CGFloat(r) * ch, width: cw + 0.5, height: ch + 0.5)
                        let peak = max(rgb.r, max(rgb.g, rgb.b))
                        if peak < 0.015 { continue }
                        context.fill(Path(rect), with: .color(Color(red: rgb.r, green: rgb.g, blue: rgb.b)))
                    }
                }
                for marker in markers {
                    let center = CGPoint(x: CGFloat(marker.x) * size.width, y: CGFloat(marker.y) * size.height)
                    let dot = CGRect(x: center.x - 3, y: center.y - 3, width: 6, height: 6)
                    context.stroke(Path(ellipseIn: dot), with: .color(.white.opacity(0.85)), lineWidth: 1)
                }
            }
            .background(Color.black)
            .accessibilityIdentifier(AX.effectPad)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        let w = max(1, geo.size.width)
                        let h = max(1, geo.size.height)
                        onStroke(min(1, max(0, Double(value.location.x / w))), min(1, max(0, Double(value.location.y / h))))
                    }
                    .onEnded { _ in onEnd() }
            )
        }
    }
}