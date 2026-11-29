import XCTest
@testable import LightEngine

final class OSCBundleEncoderTests: XCTestCase {
    func testHeader() {
        let b = [UInt8](OSCBundleEncoder.encode([], timeTag: 0x0102030405060708))
        XCTAssertEqual(b.count, 16)
        XCTAssertEqual(String(bytes: b[0..<7], encoding: .ascii), "#bundle")
        XCTAssertEqual(Array(b[7...15]), [0, 1, 2, 3, 4, 5, 6, 7, 8])
        XCTAssertEqual(Array([UInt8](OSCBundleEncoder.encode([]))[8...15]), [0, 0, 0, 0, 0, 0, 0, 1])
    }

    func testRoundTripThroughDecoder() {
        let go = OSCMessage(address: "/cue/go", arguments: [.int(3)])
        let level = OSCMessage(address: "/master", arguments: [.float(0.5), .string("hi")])
        let data = OSCBundleEncoder.encode([go, level])
        let b = [UInt8](data)
        let first = OSC.encode(go).count
        XCTAssertEqual(Array(b[16...19]), [0, 0, 0, UInt8(first)])
        XCTAssertEqual(b.count, 16 + 4 + first + 4 + OSC.encode(level).count)
        XCTAssertEqual(OSC.decode(data), [go, level])
    }
}
