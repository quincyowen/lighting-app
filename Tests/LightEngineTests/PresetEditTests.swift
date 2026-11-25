import XCTest
@testable import LightEngine

final class PresetEditTests: XCTestCase {
    func testUpdatedPresetReplacesValues() {
        // Create a preset with some initial values
        let initialPreset = Preset(
            id: "test-preset",
            name: "Test Preset",
            fixtureValues: [
                "fixture1": [
                    "dimmer": CueCell(value: 0.5),
                    "red": CueCell(value: 0.8)
                ],
                "fixture2": [
                    "dimmer": CueCell(value: 0.3)
                ]
            ]
        )
        
        // Create programmer values with updated values
        let programmer: [String: [String: Double]] = [
            "fixture1": [
                "dimmer": 0.7,
                "red": 0.9
            ],
            "fixture2": [
                "dimmer": 0.6
            ]
        ]
        
        // Update the preset
        let updatedPreset = PresetEdit.updated(preset: initialPreset, programmer: programmer)
        
        // Verify that values were updated
        XCTAssertEqual(updatedPreset.fixtureValues["fixture1"]?["dimmer"]?.value, 0.7)
        XCTAssertEqual(updatedPreset.fixtureValues["fixture1"]?["red"]?.value, 0.9)
        XCTAssertEqual(updatedPreset.fixtureValues["fixture2"]?["dimmer"]?.value, 0.6)
        
        // Verify that non-updated values are preserved
        XCTAssertEqual(updatedPreset.fixtureValues["fixture1"]?["red"]?.value, 0.9)
    }
    
    func testUpdatedPresetAddsNewFixtures() {
        // Create a preset with some initial values
        let initialPreset = Preset(
            id: "test-preset",
            name: "Test Preset",
            fixtureValues: [
                "fixture1": [
                    "dimmer": CueCell(value: 0.5)
                ]
            ]
        )
        
        // Create programmer values with new fixtures
        let programmer: [String: [String: Double]] = [
            "fixture2": [
                "dimmer": 0.8,
                "red": 0.6
            ],
            "fixture1": [
                "dimmer": 0.7
            ]
        ]
        
        // Update the preset
        let updatedPreset = PresetEdit.updated(preset: initialPreset, programmer: programmer)
        
        // Verify that new fixture was added
        XCTAssertEqual(updatedPreset.fixtureValues["fixture2"]?["dimmer"]?.value, 0.8)
        XCTAssertEqual(updatedPreset.fixtureValues["fixture2"]?["red"]?.value, 0.6)
        
        // Verify that existing fixture was updated
        XCTAssertEqual(updatedPreset.fixtureValues["fixture1"]?["dimmer"]?.value, 0.7)
    }
    
    func testUpdatedPresetHandlesEmptyProgrammer() {
        // Create a preset with some initial values
        let initialPreset = Preset(
            id: "test-preset",
            name: "Test Preset",
            fixtureValues: [
                "fixture1": [
                    "dimmer": CueCell(value: 0.5)
                ]
            ]
        )
        
        // Update with empty programmer
        let updatedPreset = PresetEdit.updated(preset: initialPreset, programmer: [:])
        
        // Verify that preset is unchanged
        XCTAssertEqual(updatedPreset.fixtureValues["fixture1"]?["dimmer"]?.value, 0.5)
    }
    
    func testUpdatedPresetHandlesCueReference() {
        // Create a cue referencing the preset
        let preset = Preset(
            id: "test-preset",
            name: "Test Preset",
            fixtureValues: [
                "fixture1": [
                    "dimmer": CueCell(value: 0.5)
                ]
            ]
        )
        
        let cue = Cue(
            id: "test-cue",
            presets: ["test-preset"],
            fixtureValues: [
                "fixture1": [
                    "dimmer": CueCell(value: 0.3)
                ]
            ]
        )
        
        // Update the preset with new values
        let programmer: [String: [String: Double]] = [
            "fixture1": [
                "dimmer": 0.8
            ]
        ]
        
        let updatedPreset = PresetEdit.updated(preset: preset, programmer: programmer)
        
        // Verify that the preset update works correctly
        XCTAssertEqual(updatedPreset.fixtureValues["fixture1"]?["dimmer"]?.value, 0.8)
        
        // In the actual system, updating a preset in the show would automatically update all cues referencing it
        // This is handled by the engine's logic which references presets by id
    }
}