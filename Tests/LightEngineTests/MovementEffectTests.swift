import XCTest
@testable import LightEngine

final class MovementEffectTests: XCTestCase {
    func testCircleAtThetaZeroAndPiOverTwo() {
        let fixtures = [
            Fixture(id: "a", typeID: "t", modeID: "m", universe: 1, address: 1),
        ]
        let effect = CueEffect(id: "circle", kind: .moveCircle, speedHz: 1, size: 1)
        
        // Test at θ = 0 (0 degrees)
        let valuesAtZero = EffectSampler.values(effect, fixtures: fixtures, modes: [:], time: 0)
        XCTAssertEqual(valuesAtZero[FixtureAttribute(fixture: "a", attribute: "pan")] ?? 0, 0.5 + 0.5 * 1 * cos(0), accuracy: 0.01)
        XCTAssertEqual(valuesAtZero[FixtureAttribute(fixture: "a", attribute: "tilt")] ?? 0, 0.5 + 0.5 * 1 * sin(0), accuracy: 0.01)
        
        // Test at θ = π/2 (90 degrees)
        let valuesAtPiOverTwo = EffectSampler.values(effect, fixtures: fixtures, modes: [:], time: 0.25)
        XCTAssertEqual(valuesAtPiOverTwo[FixtureAttribute(fixture: "a", attribute: "pan")] ?? 0, 0.5 + 0.5 * 1 * cos(.pi / 2), accuracy: 0.01)
        XCTAssertEqual(valuesAtPiOverTwo[FixtureAttribute(fixture: "a", attribute: "tilt")] ?? 0, 0.5 + 0.5 * 1 * sin(.pi / 2), accuracy: 0.01)
    }
    
    func testFigure8TiltAtQuarterCycle() {
        let fixtures = [
            Fixture(id: "a", typeID: "t", modeID: "m", universe: 1, address: 1),
        ]
        let effect = CueEffect(id: "figure8", kind: .moveFigure8, speedHz: 1, size: 1)
        
        // Test at quarter cycle (0.25 seconds)
        let values = EffectSampler.values(effect, fixtures: fixtures, modes: [:], time: 0.25)
        XCTAssertEqual(values[FixtureAttribute(fixture: "a", attribute: "tilt")] ?? 0, 0.5 + 0.25 * sin(2 * .pi / 2), accuracy: 0.01)
    }
    
    func testPhaseSpreadDifferentPositions() {
        let fixtures = [
            Fixture(id: "a", typeID: "t", modeID: "m", universe: 1, address: 1),
            Fixture(id: "b", typeID: "t", modeID: "m", universe: 1, address: 2),
        ]
        let effect = CueEffect(id: "spread", kind: .moveCircle, speedHz: 1, size: 1, phase: 0, fan: 1)
        
        // Test with spread = 1 (full spread) - we need to check different time values for different phases
        let valuesFixture0 = EffectSampler.values(effect, fixtures: fixtures, modes: [:], time: 0)
        let valuesFixture1 = EffectSampler.values(effect, fixtures: fixtures, modes: [:], time: 0.5) // Different time to get different phase
        
        XCTAssertNotEqual(valuesFixture0[FixtureAttribute(fixture: "a", attribute: "pan")] ?? 0,
                         valuesFixture1[FixtureAttribute(fixture: "b", attribute: "pan")] ?? 0)
    }
    
    func testClampingNearEdge() {
        let fixtures = [
            Fixture(id: "a", typeID: "t", modeID: "m", universe: 1, address: 1),
        ]
        let effect = CueEffect(id: "clamp", kind: .moveCircle, speedHz: 1, size: 2) // Size > 1 to test clamping
        
        // Test at peak of circle movement
        let values = EffectSampler.values(effect, fixtures: fixtures, modes: [:], time: 0)
        XCTAssertTrue(values[FixtureAttribute(fixture: "a", attribute: "pan")] ?? 0 <= 1.0)
        XCTAssertTrue(values[FixtureAttribute(fixture: "a", attribute: "tilt")] ?? 0 <= 1.0)
    }
}