import SwiftUI
import LightEngine

struct SequencePaletteSection: View {
    @EnvironmentObject private var session: ShowSession
    
    var body: some View {
        Group {
            if !session.show.sequences.isEmpty {
                Text("Sequences")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 10)
                    .padding(.top, 10)
                
                ForEach(session.show.sequences, id: \.id) { sequence in
                    VStack(alignment: .leading, spacing: 0) {
                        HStack {
                            Text(sequence.name)
                                .font(.caption)
                                .lineLimit(1)
                            
                            Spacer()
                            
                            Text("\(sequence.steps.count) steps")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            
                            Button {
                                session.toggleSequence(sequence.id)
                            } label: {
                                Image(systemName: session.runningSequenceIDs.contains(sequence.id) ? "stop.fill" : "play.fill")
                                    .font(.caption)
                                    .frame(width: 20, height: 20)
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 2)
                        
                        DisclosureGroup {
                            HStack {
                                Text("Repeat")
                                TextField("", value: Binding(get: { sequence.repeatCount }, set: { session.setSequenceRepeat(sequence.id, $0) }), formatter: NumberFormatter())
                                    .textFieldStyle(.roundedBorder)
                                    .frame(width: 60)
                                
                                if let count = sequence.repeatCount {
                                    Text(count == 0 ? "∞" : "\(count)")
                                } else {
                                    Text("∞")
                                }
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 2)
                            
                            ForEach(sequence.steps.indices, id: \.self) { index in
                                let step = sequence.steps[index]
                                HStack {
                                    let presetName = session.show.presets.first { $0.id == step.presetID }?.name ?? step.presetID
                                    Text(presetName)
                                        .font(.caption)
                                        .lineLimit(1)
                                    
                                    Spacer()
                                    
                                    TextField("Hold", value: Binding(get: { step.hold }, set: { session.setSequenceStep(sequence.id, step: index, hold: $0, fade: step.fade) }), formatter: NumberFormatter())
                                        .textFieldStyle(.roundedBorder)
                                        .frame(width: 60)
                                    
                                    TextField("Fade", value: Binding(get: { step.fade }, set: { session.setSequenceStep(sequence.id, step: index, hold: step.hold, fade: $0) }), formatter: NumberFormatter())
                                        .textFieldStyle(.roundedBorder)
                                        .frame(width: 60)
                                }
                                .padding(.horizontal, 10)
                                .padding(.vertical, 2)
                            }
                        } label: {
                            EmptyView()
                        }
                    }
                }
            }
        }
    }
}