import SwiftUI
import LightEngine

struct FanButton: View {
    @EnvironmentObject private var session: ShowSession
    let attribute: String
    @State private var showing = false
    @State private var start = 0.0
    @State private var end = 1.0
    @State private var shape: FanShape = .linear
    @State private var order: FanOrder = .leftToRight
    
    var body: some View {
        Button("Fan…") {
            showing = true
        }
        .font(.caption2)
        .disabled(session.selectedFixtureIDs.count < 3)
        .popover(isPresented: $showing) {
            VStack(spacing: 8) {
                Text("Fanning — \(attribute.capitalized)")
                    .font(.headline)
                
                HStack {
                    Text("Start")
                    Slider(value: $start, in: 0...1)
                    Text("\(Int(start * 100))%")
                        .frame(width: 40)
                }
                
                HStack {
                    Text("End")
                    Slider(value: $end, in: 0...1)
                    Text("\(Int(end * 100))%")
                        .frame(width: 40)
                }
                
                Picker("Shape", selection: $shape) {
                    Text("Linear").tag(FanShape.linear)
                    Text("From center").tag(FanShape.fromCenter)
                    Text("To center").tag(FanShape.toCenter)
                }
                .pickerStyle(.menu)
                
                Picker("Fixture order", selection: $order) {
                    Text("Left → Right").tag(FanOrder.leftToRight)
                    Text("Right → Left").tag(FanOrder.rightToLeft)
                    Text("Top → Bottom").tag(FanOrder.topToBottom)
                    Text("Bottom → Top").tag(FanOrder.bottomToTop)
                    Text("By name (A–Z)").tag(FanOrder.nameAscending)
                    Text("By name (Z–A)").tag(FanOrder.nameDescending)
                    Text("By address").tag(FanOrder.byAddress)
                }
                .pickerStyle(.menu)
                
                Button("Apply") {
                    session.fan(attribute, start: start, end: end, shape: shape, order: order)
                    showing = false
                }
            }
            .padding(12)
            .frame(width: 260)
        }
    }
}