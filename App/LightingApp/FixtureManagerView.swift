import SwiftUI
import LightEngine

struct FixtureManagerView: View {
    @EnvironmentObject private var session: ShowSession
    @State private var universe = 1
    
    var body: some View {
        VStack(spacing: 0) {
            // Universe tabs
            HStack {
                ForEach(universeTabs, id: \.self) { uni in
                    Button("\(uni)") {
                        universe = uni
                    }
                    .buttonStyle(.bordered)
                    .tint(universe == uni ? .accentColor : .secondary)
                }
            }
            .padding(.horizontal)
            
            // Grid
            ScrollView {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 1), count: 32), spacing: 1) {
                    ForEach(1...512, id: \.self) { channel in
                        let cell = CellInfo(fixture: fixtureAt(channel: channel), channel: channel)
                        Rectangle()
                            .fill(cell.isInFixture ? (cell.isOverlapping ? Color.red.opacity(0.3) : Color.accentColor.opacity(0.1)) : .clear)
                            .overlay(
                                Text("\(channel)")
                                    .font(.caption)
                                    .foregroundColor(cell.isInFixture && cell.isFirstChannel ? .primary : .secondary)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.5)
                            )
                            .help(cell.helpText)
                    }
                }
                .padding(4)
                .frame(height: 512 * 18 / 32) // 16 rows of 18pt height each
            }
            
            // Footer
            HStack {
                Text("\(fixtureCount(for: universe)) fixtures in universe \(universe)")
                    .font(.caption)
                    .padding(.leading, 8)
                Spacer()
            }
        }
        .frame(minWidth: 820, minHeight: 520)
    }
    
    private var universeTabs: [Int] {
        let universes = Set(session.show.fixtures.map { $0.universe }).sorted()
        return universes.isEmpty ? [1] : universes
    }
    
    private func fixtureCount(for universe: Int) -> Int {
        session.show.fixtures.filter { $0.universe == universe }.count
    }
    
    private func fixtureAt(channel: Int) -> Fixture? {
        // Find the fixture that owns this channel
        for fixture in session.show.fixtures {
            let type = session.show.fixtureTypes.first { $0.id == fixture.typeID }
            let mode = type?.modes.first { $0.id == fixture.modeID }
            let footprint = mode.map { ProfileCopy.footprint($0) } ?? 1
            
            if fixture.universe == universe && fixture.address <= channel && channel < fixture.address + footprint {
                return fixture
            }
        }
        return nil
    }
    
    private struct CellInfo {
        let fixture: Fixture?
        let channel: Int
        let isInFixture: Bool
        let isFirstChannel: Bool
        let isOverlapping: Bool
        let helpText: String
        
        init(fixture: Fixture?, channel: Int) {
            self.fixture = fixture
            self.channel = channel
            self.isInFixture = fixture != nil
            self.isFirstChannel = fixture?.address == channel
            
            // For now, we'll simplify the overlap detection logic
            self.isOverlapping = false
            
            if let fixture = fixture {
                let dipSwitches = PatchMath.dipSwitches(address: fixture.address)
                let switchNumbers = dipSwitches.enumerated().compactMap { index, isOn in isOn ? "\(index + 1)" : nil }.joined(separator: ", ")
                self.helpText = "\(fixture.name)  U\(fixture.universe).\(fixture.address)  DIP: \(switchNumbers)"
            } else {
                self.helpText = ""
            }
        }
    }
}

struct FixtureManagerView_Previews: PreviewProvider {
    static var previews: some View {
        FixtureManagerView()
    }
}