import XCTest
@testable import LightEngine

final class SequenceFadeEngineTests: XCTestCase {
    func testFadeLoopsForever() throws {
        let engine = try Engine(show: Show(
            name: "Seq",
            fixtureTypes: [FixtureType(id: "t", name: "T", modes: [
                FixtureMode(id: "m", channels: [ChannelDef(attribute: "dimmer", kind: .intensity)]),
            ])],
            fixtures: [Fixture(id: "a", typeID: "t", modeID: "m", universe: 1, address: 1)],
            presets: [
                Preset(id: "one", fixtureValues: ["a": ["dimmer": CueCell(value: 1)]]),
                Preset(id: "two", fixtureValues: ["a": ["dimmer": CueCell(value: 0.25)]]),
            ],
            cues: [Cue(id: "idle", fadeIn: 0)],
            playbacks: [Playback(id: "go", priority: 10, cueIDs: ["idle"], moveInBlack: false)],
            sequences: [Sequence(id: "fade", steps: [SequenceStep(presetID: "one", hold: 1, fade: 0), SequenceStep(presetID: "two", hold: 1, fade: 2)], timing: .seconds, repeatCount: nil)]
        ))
        
        engine.time = 0
        try engine.startSequence("fade")
        
        // Test at different time points
        for (time, expected) in [(0.5, 1.0), (2.0, 0.625), (3.5, 0.25), (4.5, 1.0)] {
            engine.time = time
            engine.tick()
            XCTAssertEqual(engine.value(fixture: "a", attribute: "dimmer") ?? -1, expected, accuracy: 0.02)
        }
    }
    
    func testFinishesAfterRepeatCount() throws {
        let engine = try Engine(show: Show(
            name: "Seq",
            fixtureTypes: [FixtureType(id: "t", name: "T", modes: [
                FixtureMode(id: "m", channels: [ChannelDef(attribute: "dimmer", kind: .intensity)]),
            ])],
            fixtures: [Fixture(id: "a", typeID: "t", modeID: "m", universe: 1, address: 1)],
            presets: [
                Preset(id: "one", fixtureValues: ["a": ["dimmer": CueCell(value: 1)]]),
                Preset(id: "two", fixtureValues: ["a": ["dimmer": CueCell(value: 0.25)]]),
            ],
            cues: [Cue(id: "idle", fadeIn: 0)],
            playbacks: [Playback(id: "go", priority: 10, cueIDs: ["idle"], moveInBlack: false)],
            sequences: [Sequence(id: "fade", steps: [SequenceStep(presetID: "one", hold: 1, fade: 0), SequenceStep(presetID: "two", hold: 1, fade: 2)], timing: .seconds, repeatCount: 1)]
        ))
        
        engine.time = 0
        try engine.startSequence("fade")
        
        // Time 2.0 tick → 0.625 (halfway through the fade)
        engine.time = 2.0
        engine.tick()
        XCTAssertEqual(engine.value(fixture: "a", attribute: "dimmer") ?? -1, 0.625, accuracy: 0.02)
        
        // Time 4.5 tick → 0.25 (end of fade)
        engine.time = 4.5
        engine.tick()
        XCTAssertEqual(engine.value(fixture: "a", attribute: "dimmer") ?? -1, 0.25, accuracy: 0.02)
        
        // Time 5.5 tick → 0.25 (finished, last step stays)
        engine.time = 5.5
        engine.tick()
        XCTAssertEqual(engine.value(fixture: "a", attribute: "dimmer") ?? -1, 0.25, accuracy: 0.02)
    }
    
    func testStopSequence() throws {
        let engine = try Engine(show: Show(
            name: "Seq",
            fixtureTypes: [FixtureType(id: "t", name: "T", modes: [
                FixtureMode(id: "m", channels: [ChannelDef(attribute: "dimmer", kind: .intensity)]),
            ])],
            fixtures: [Fixture(id: "a", typeID: "t", modeID: "m", universe: 1, address: 1)],
            presets: [
                Preset(id: "one", fixtureValues: ["a": ["dimmer": CueCell(value: 1)]]),
                Preset(id: "two", fixtureValues: ["a": ["dimmer": CueCell(value: 0.25)]]),
            ],
            cues: [Cue(id: "idle", fadeIn: 0)],
            playbacks: [Playback(id: "go", priority: 10, cueIDs: ["idle"], moveInBlack: false)],
            sequences: [Sequence(id: "fade", steps: [SequenceStep(presetID: "one", hold: 1, fade: 0), SequenceStep(presetID: "two", hold: 1, fade: 2)], timing: .seconds, repeatCount: nil)]
        ))
        
        engine.time = 0
        try engine.startSequence("fade")
        
        // Time 0.5 tick → 1.0 (before fade starts)
        engine.time = 0.5
        engine.tick()
        XCTAssertEqual(engine.value(fixture: "a", attribute: "dimmer") ?? -1, 1.0, accuracy: 0.02)
        
        // Stop the sequence
        engine.stopSequence("fade")
        
        // Time 2.0 tick → still 1.0 (sequence stopped)
        engine.time = 2.0
        engine.tick()
        XCTAssertEqual(engine.value(fixture: "a", attribute: "dimmer") ?? -1, 1.0, accuracy: 0.02)
    }
}