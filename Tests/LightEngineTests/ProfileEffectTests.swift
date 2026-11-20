import XCTest
@testable import LightEngine

final class ProfileEffectTests: XCTestCase {
    func testBeamGridAndRearrange() {
        var layout = BeamLayout.grid(columns: 7, rows: 1)
        XCTAssertEqual(layout.cells.count, 7)
        XCTAssertEqual(layout.cells.first?.x, 0)
        XCTAssertEqual(layout.cells.last?.x, 1)
        XCTAssertEqual(layout.cells[0].dimmer, "dimmer-1")
        XCTAssertEqual(layout.cells[6].blue, "blue-7")
        layout.cells[3].x = 0.2
        layout.cells[3].y = 0.8
        XCTAssertEqual(layout.cells[3].x, 0.2)
        XCTAssertEqual(layout.cells[3].y, 0.8)
    }

    func testLibrariesAreOriginalApproximations() {
        XCTAssertGreaterThanOrEqual(GoboLibrary.all.count, 12)
        XCTAssertNotNil(GoboLibrary.named("foliage"))
        XCTAssertGreaterThanOrEqual(GelLibrary.all.count, 24)
        let banned = ["rosco", "lee", "gam", "supergel", "cinegel"]
        for gel in GelLibrary.all {
            let name = gel.name.lowercased()
            XCTAssertFalse(banned.contains { name.contains($0) }, gel.name)
            XCTAssertGreaterThan(gel.cieX + gel.cieY, 0)
            XCTAssertEqual(gel.note, GelLibrary.disclaimer)
        }
        let red = try! XCTUnwrap(GelLibrary.named("red"))
        XCTAssertGreaterThan(red.red, red.blue)
        XCTAssertEqual(CCTLibrary.all.map(\.kelvin), [2700, 3000, 3200, 4000, 4300, 5000, 5600, 6500])
        XCTAssertEqual(CCTLibrary.all.first?.note, CCTLibrary.disclaimer)
        XCTAssertLessThan(CCTLibrary.rgb(kelvin: 2700).2, CCTLibrary.rgb(kelvin: 6500).2)
        XCTAssertEqual(OpticLibrary.prisms.count, 4)
        XCTAssertEqual(OpticLibrary.frost.count, 3)
        XCTAssertNotNil(FixtureTemplates.named("generic-led-bar"))
        XCTAssertEqual(FixtureTemplates.named("generic-led-bar")?.modes.first?.beams?.cells.count, 7)
    }

    func testProfileRoundTripAndGDTFExport() throws {
        var type = FixtureTemplates.named("strobe")!
        type.modes[0].channels[0].highlight = 1
        type.modes[0].channels[0].invert = true
        type.modes[0].channels[1].capabilities[1].goboID = "star"
        let again = try JSONDecoder().decode(FixtureType.self, from: GDTFExport.json(type))
        XCTAssertEqual(again.modes[0].channels[0].invert, true)
        XCTAssertEqual(again.modes[0].channels[0].highlight, 1)
        XCTAssertEqual(again.modes[0].channels[1].capabilities[1].goboID, "star")
        let xml = GDTFExport.descriptionXML(type)
        XCTAssertTrue(xml.contains("DMXMode"))
        XCTAssertTrue(xml.contains("ChannelSet"))
        let imported = try GDTFImport.read(GDTFExport.zip(type))
        XCTAssertEqual(imported.0.modes.first?.channels.first?.attribute, "dimmer")
        let shutter = imported.0.modes.first?.channels.first { $0.attribute == "strobe" }
        XCTAssertEqual(shutter?.capabilities.map(\.name), ["Open", "Strobe speed"])
        XCTAssertEqual(shutter?.capabilities.first?.dmxFrom, 0)
        XCTAssertEqual(shutter?.capabilities.last?.dmxFrom, 16)
    }

    func testInvertFlipsDMX() throws {
        let inverted = try Engine(show: Show(
            name: "Invert",
            fixtureTypes: [FixtureType(id: "t", name: "T", modes: [
                FixtureMode(id: "m", channels: [
                    ChannelDef(attribute: "dimmer", kind: .intensity, invert: true),
                ]),
            ])],
            fixtures: [Fixture(id: "a", typeID: "t", modeID: "m", universe: 1, address: 1)],
            cues: [Cue(id: "on", fadeIn: 0, fixtureValues: ["a": ["dimmer": CueCell(value: 0.25)]])],
            playbacks: [Playback(id: "go", priority: 10, cueIDs: ["on"], moveInBlack: false)]
        ))
        try inverted.go("go")
        XCTAssertEqual(inverted.dmx(universe: 1, address: 1), Int((0.75 * 255).rounded()))
    }

    func testCueEffectModulatesDimmerAndFansColor() throws {
        let engine = try Engine(show: Show(
            name: "FX",
            fixtureTypes: [FixtureType(id: "t", name: "T", modes: [
                FixtureMode(id: "m", channels: [
                    ChannelDef(attribute: "dimmer", kind: .intensity),
                    ChannelDef(attribute: "red", kind: .color),
                    ChannelDef(attribute: "green", kind: .color),
                    ChannelDef(attribute: "blue", kind: .color),
                    ChannelDef(attribute: "pan", kind: .position),
                    ChannelDef(attribute: "tilt", kind: .position),
                    ChannelDef(attribute: "dimmer-1", kind: .intensity),
                    ChannelDef(attribute: "dimmer-2", kind: .intensity),
                ], beams: BeamLayout(columns: 2, rows: 1, cells: [
                    BeamCell(id: "beam-1", column: 0, row: 0, x: 0, y: 0.5, dimmer: "dimmer-1"),
                    BeamCell(id: "beam-2", column: 1, row: 0, x: 1, y: 0.5, dimmer: "dimmer-2"),
                ])),
            ])],
            fixtures: [
                Fixture(id: "a", typeID: "t", modeID: "m", universe: 1, address: 1),
                Fixture(id: "b", typeID: "t", modeID: "m", universe: 1, address: 20),
            ],
            presets: [Preset(id: "pulse", effects: [
                CueEffect(id: "preset-sine", kind: .dimmerSine, speedHz: 1, size: 1),
            ])],
            cues: [Cue(id: "look", fadeIn: 0, presets: ["pulse"], effects: [
                CueEffect(id: "fan", kind: .colorAlternate, fixtureIDs: ["a", "b"], colors: ["ff0000", "0000ff"]),
                CueEffect(id: "cell", kind: .dimmerStrobe, speedHz: 1, size: 1, beamIDs: ["beam-1"]),
                CueEffect(id: "orbit", kind: .moveCircle, speedHz: 1, size: 1),
            ])],
            playbacks: [Playback(id: "go", priority: 10, cueIDs: ["look"], moveInBlack: false)]
        ))
        engine.time = 0
        try engine.go("go")
        let dimmerAtZero = engine.value(fixture: "a", attribute: "dimmer") ?? -1
        let pan = engine.value(fixture: "a", attribute: "pan") ?? 0
        let tilt = engine.value(fixture: "a", attribute: "tilt") ?? 0
        XCTAssertNotEqual(pan, 0.5, accuracy: 0.01)
        XCTAssertEqual(tilt, 0.5, accuracy: 0.02)
        engine.time = 0.25
        engine.tick()
        let dimmerLater = engine.value(fixture: "a", attribute: "dimmer") ?? -1
        XCTAssertNotEqual(dimmerAtZero, dimmerLater, accuracy: 0.05)
        XCTAssertGreaterThan(engine.value(fixture: "a", attribute: "red") ?? 0, 0.9)
        XCTAssertGreaterThan(engine.value(fixture: "b", attribute: "blue") ?? 0, 0.9)
        XCTAssertEqual(engine.value(fixture: "a", attribute: "dimmer-1") ?? -1, 1, accuracy: 0.001)
        XCTAssertEqual(engine.value(fixture: "a", attribute: "dimmer-2") ?? -1, 0, accuracy: 0.001)
        XCTAssertEqual(engine.dmx(universe: 1, address: 10), 0)
    }

    func testFanOffsetsTwoFixtures() {
        let fixtures = [
            Fixture(id: "a", typeID: "t", modeID: "m", universe: 1, address: 1),
            Fixture(id: "b", typeID: "t", modeID: "m", universe: 1, address: 2),
        ]
        let effect = CueEffect(id: "sine", kind: .dimmerSine, speedHz: 1, size: 1, fan: 0.5, fixtureIDs: ["a", "b"])
        let values = EffectSampler.values(effect, fixtures: fixtures, modes: [:], time: 0.25)
        XCTAssertEqual(values[FixtureAttribute(fixture: "a", attribute: "dimmer")] ?? 0, 1, accuracy: 0.02)
        XCTAssertEqual(values[FixtureAttribute(fixture: "b", attribute: "dimmer")] ?? 0, 0, accuracy: 0.02)
    }

    func testSamplerColorMovementAndChase() {
        let fixtures = [
            Fixture(id: "a", typeID: "t", modeID: "m", universe: 1, address: 1),
            Fixture(id: "b", typeID: "t", modeID: "m", universe: 1, address: 2),
        ]
        let rainbow = EffectSampler.values(CueEffect(id: "r", kind: .colorRainbow, speedHz: 1), fixtures: [fixtures[0]], modes: [:], time: 0)
        XCTAssertGreaterThan(rainbow[FixtureAttribute(fixture: "a", attribute: "red")] ?? 0, 0.9)
        XCTAssertEqual(rainbow[FixtureAttribute(fixture: "a", attribute: "green")] ?? 1, 0, accuracy: 0.02)
        let pulse = EffectSampler.values(CueEffect(id: "p", kind: .dimmerPulse, speedHz: 1, size: 1), fixtures: [fixtures[0]], modes: [:], time: 0.25)
        XCTAssertEqual(pulse[FixtureAttribute(fixture: "a", attribute: "dimmer")] ?? 0, 1, accuracy: 0.02)
        let eight = EffectSampler.values(CueEffect(id: "e", kind: .moveFigure8, speedHz: 1, size: 1), fixtures: [fixtures[0]], modes: [:], time: 0.125)
        XCTAssertNotEqual(eight[FixtureAttribute(fixture: "a", attribute: "pan")] ?? 0.5, 0.5, accuracy: 0.02)
        let chase = EffectSampler.values(CueEffect(id: "c", kind: .dimmerChase, speedHz: 1, size: 1), fixtures: fixtures, modes: [:], time: 0)
        XCTAssertEqual(chase[FixtureAttribute(fixture: "a", attribute: "dimmer")] ?? 0, 1, accuracy: 0.001)
        XCTAssertEqual(chase[FixtureAttribute(fixture: "b", attribute: "dimmer")] ?? 0, 0, accuracy: 0.001)
    }
}
