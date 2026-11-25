import XCTest
@testable import LightEngine

final class ApplyMathTests: XCTestCase {
    
    func testApplyModeAbsolute() {
        // Test absolute mode - should always return the new value
        XCTAssertEqual(ApplyMath.apply(mode: .absolute, newValue: 0.5, previousValue: 0.2, currentValue: 0.3), 0.5)
        XCTAssertEqual(ApplyMath.apply(mode: .absolute, newValue: 0.8, previousValue: nil, currentValue: 0.1), 0.8)
        XCTAssertEqual(ApplyMath.apply(mode: .absolute, newValue: 0.0, previousValue: 0.9, currentValue: 0.7), 0.0)
    }
    
    func testApplyModeRelative() {
        // Test relative mode - should add delta to previous override value
        XCTAssertEqual(ApplyMath.apply(mode: .relative, newValue: 0.5, previousValue: 0.2, currentValue: 0.3), 0.4, accuracy: 0.001) // 0.2 + (0.5 - 0.3) = 0.4
        XCTAssertEqual(ApplyMath.apply(mode: .relative, newValue: 0.8, previousValue: nil, currentValue: 0.1), 0.7, accuracy: 0.001) // 0 + (0.8 - 0.1) = 0.7
        XCTAssertEqual(ApplyMath.apply(mode: .relative, newValue: 0.2, previousValue: 0.9, currentValue: 0.7), 0.4, accuracy: 0.001) // 0.9 + (0.2 - 0.7) = 0.4
        
        // Test clamping behavior
        XCTAssertEqual(ApplyMath.apply(mode: .relative, newValue: 1.5, previousValue: 0.8, currentValue: 0.3), 1.0, accuracy: 0.001) // 0.8 + (1.5 - 0.3) = 2.0, but clamped to 1.0
        XCTAssertEqual(ApplyMath.apply(mode: .relative, newValue: -0.5, previousValue: 0.2, currentValue: 0.7), 0.0, accuracy: 0.001) // 0.2 + (-0.5 - 0.7) = -1.0, but clamped to 0.0
    }
}