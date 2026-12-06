import XCTest
@testable import LightEngine

final class OSCArgLogTests: XCTestCase {
    func testArgs() {
        XCTAssertEqual(OSCArgLog.argText(true), "T")
        XCTAssertEqual(OSCArgLog.argText(3), "i:3")
        XCTAssertEqual(OSCArgLog.argText(Float(0.5)), "f:0.500")
        XCTAssertEqual(OSCArgLog.argText(0.25), "d:0.250")
        XCTAssertEqual(OSCArgLog.argText("go"), "s:\"go\"")
        XCTAssertEqual(OSCArgLog.argText("say \"hi\""), "s:\"say \\\"hi\\\"\"")
        XCTAssertEqual(OSCArgLog.argText("a\nb"), "s:\"a\\nb\"")
        XCTAssertEqual(OSCArgLog.argText(String(repeating: "x", count: 40)), "s:\"" + String(repeating: "x", count: 32) + "\u{2026}\"")
        XCTAssertEqual(OSCArgLog.argText([UInt8](repeating: 0, count: 4)), "b:4B")
        XCTAssertEqual(OSCArgLog.argText([1, 2]), "?")
    }

    func testLine() {
        XCTAssertEqual(OSCArgLog.line(address: "/cue/go", args: [1, "a"], maxArgs: 5), "/cue/go i:1 s:\"a\"")
        XCTAssertEqual(OSCArgLog.line(address: "/x", args: [], maxArgs: 3), "/x")
        XCTAssertEqual(OSCArgLog.line(address: "/x", args: [1, 2, 3], maxArgs: 1), "/x i:1 +2")
        XCTAssertEqual(OSCArgLog.line(address: "/x", args: [1], maxArgs: 0), "/x +1")
    }
}
