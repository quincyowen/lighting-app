import XCTest
@testable import LightEngine

final class OS2LTests: XCTestCase {
    func testBeat() {
        XCTAssertEqual(OS2L.parse(#"{"evt":"beat","change":false,"pos":123,"bpm":128.0,"strength":0.5}"#),
                       .beat(change: false, pos: 123, bpm: 128, strength: 0.5))
        XCTAssertEqual(OS2L.parse(#"{"evt":"beat","change":true,"pos":4,"bpm":90}"#),
                       .beat(change: true, pos: 4, bpm: 90, strength: 0))
    }

    func testButtonAndCommand() {
        XCTAssertEqual(OS2L.parse(#"{"evt":"btn","name":"Strobe","state":"on"}"#), .button(name: "Strobe", on: true))
        XCTAssertEqual(OS2L.parse(#"{"evt":"btn","name":"Strobe","state":"off"}"#), .button(name: "Strobe", on: false))
        XCTAssertEqual(OS2L.parse(#"{"evt":"cmd","id":5,"param":0.5}"#), .command(id: 5, param: 0.5))
    }

    func testInvalid() {
        XCTAssertNil(OS2L.parse("nope"))
        XCTAssertNil(OS2L.parse(#"{"evt":"other"}"#))
        XCTAssertNil(OS2L.parse(#"{"evt":"btn","state":"on"}"#))
        XCTAssertNil(OS2L.parse(#"{"evt":"cmd"}"#))
        XCTAssertNil(OS2L.parse(#"{"name":"x"}"#))
    }
}
