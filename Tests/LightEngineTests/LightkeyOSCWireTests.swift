import XCTest
@testable import LightEngine

final class LightkeyOSCWireTests: XCTestCase {
    func testLightkeyOSCCommands() throws {
        let router = TriggerRouter()
        
        // "/live/Sunday/cue/Walk_In/activate" no args → [.cueNamed("Walk In")]
        XCTAssertEqual(
            router.commands(for: OSCMessage(address: "/live/Sunday/cue/Walk_In/activate", arguments: [])),
            [.cueNamed("Walk In")]
        )
        
        // "/live/Sunday/cue/Walk_In/deactivate" → []
        XCTAssertEqual(
            router.commands(for: OSCMessage(address: "/live/Sunday/cue/Walk_In/deactivate", arguments: [])),
            []
        )
        
        // "/output/master" [.float(0.4)] → [.grandMaster(0.4)]
        XCTAssertEqual(
            router.commands(for: OSCMessage(address: "/output/master", arguments: [.float(0.4)])),
            [.grandMaster(0.4)]
        )
        
        // "/palette/Colors/Deep_Blue/toggle" → [.preset("Deep_Blue")]
        XCTAssertEqual(
            router.commands(for: OSCMessage(address: "/palette/Colors/Deep_Blue/toggle", arguments: [])),
            [.preset("Deep_Blue")]
        )
        
        // "/live/3/select" → [.page(3)]
        XCTAssertEqual(
            router.commands(for: OSCMessage(address: "/live/3/select", arguments: [])),
            [.page(3)]
        )
        
        // "/beat/tap" → []
        XCTAssertEqual(
            router.commands(for: OSCMessage(address: "/beat/tap", arguments: [])),
            []
        )
        
        // an existing "/light/master" [.float(1)] message still gives [.grandMaster(1)]
        XCTAssertEqual(
            router.commands(for: OSCMessage(address: "/light/master", arguments: [.float(1.0)])),
            [.grandMaster(1.0)]
        )
    }
}