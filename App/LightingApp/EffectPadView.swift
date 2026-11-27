import SwiftUI
import LightEngine

/// Finger-paint effect pad (stub). Draws a cols x rows grid of colored cells and reports drags as 0...1 points.
struct EffectPadView: View {
    let cols: Int
    let rows: Int
    let colors: [PadRGB]   // cols * rows, row-major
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
                        let rect = CGRect(x: CGFloat(c) * cw + 1, y: CGFloat(r) * ch + 1, width: max(0, cw - 2), height: max(0, ch - 2))
                        context.fill(Path(roundedRect: rect, cornerRadius: 3), with: .color(Color(red: rgb.r, green: rgb.g, blue: rgb.b)))
                    }
                }
            }
            .background(Color.black)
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