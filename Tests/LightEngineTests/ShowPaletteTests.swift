import XCTest
@testable import LightEngine

final class ShowPaletteTests: XCTestCase {
    func testFavoritesThenActivePresetSkippingJunk() {
        let wash = Preset(
            id: "wash",
            fixtureValues: ["fw": ["red": CueCell(value: 0), "green": CueCell(value: 0), "blue": CueCell(value: 1)]]
        )
        let dim = Preset(id: "dim", fixtureValues: ["fw": ["dimmer": CueCell(value: 0.4)]])
        let idle = Preset(id: "idle", fixtureValues: ["fw": ["red": CueCell(value: 1)]])
        let colors = ShowPalette.colors(
            favorites: ["ff0000", "nope", "#00FF00"],
            presets: [wash, dim, idle],
            activePresetIDs: ["wash", "dim"]
        )
        XCTAssertEqual(colors, [PadRGB(1, 0, 0), PadRGB(0, 1, 0), PadRGB(0, 0, 1)])
    }

    func testEmptyPaletteUsesStageDefaults() {
        XCTAssertEqual(ShowPalette.colors(favorites: [], presets: [], activePresetIDs: []), ShowPalette.stageDefaults)
    }

    func testEffectColorOnAnActivePreset() {
        let preset = Preset(id: "fx", effects: [CueEffect(id: "chase", kind: .colorChase, colors: ["#112233"])])
        let colors = ShowPalette.colors(favorites: [], presets: [preset], activePresetIDs: ["fx"])
        XCTAssertEqual(colors.count, 1)
        XCTAssertEqual(colors[0].r, 17.0 / 255, accuracy: 0.001)
        XCTAssertEqual(colors[0].g, 34.0 / 255, accuracy: 0.001)
        XCTAssertEqual(colors[0].b, 51.0 / 255, accuracy: 0.001)
    }

    func testEngineReadsFavoritesAndTheLivePreset() throws {
        var settings = ShowSettings()
        settings.colorFavorites = ["ff8800"]
        let preset = Preset(
            id: "blue",
            fixtureValues: ["fw": ["blue": CueCell(value: 1)]],
            live: true
        )
        let show = Show(
            name: "Palette",
            settings: settings,
            fixtureTypes: [genericType()],
            fixtures: [Fixture(id: "fw", typeID: "gen", modeID: "std", universe: 1, address: 1)],
            presets: [preset],
            cues: [],
            playbacks: []
        )
        let engine = try Engine(show: show)
        XCTAssertEqual(engine.activeShowPalette(), [PadRGB(1, 136.0 / 255, 0)])
        try engine.activatePalette("blue")
        XCTAssertEqual(engine.activePaletteIDs(), ["blue"])
        XCTAssertEqual(engine.activeShowPalette().last, PadRGB(0, 0, 1))
    }
}
