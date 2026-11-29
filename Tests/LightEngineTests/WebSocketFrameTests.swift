import XCTest
@testable import LightEngine

final class WebSocketFrameTests: XCTestCase {
    func testEncode() {
        XCTAssertEqual(WebSocketFrame.encode(opcode: WebSocketFrame.text, payload: Array("Hello".utf8)), [0x81, 0x05, 0x48, 0x65, 0x6c, 0x6c, 0x6f])
        XCTAssertEqual(WebSocketFrame.encode(opcode: WebSocketFrame.ping, payload: [], fin: false), [0x09, 0x00])
        let mid = WebSocketFrame.encode(opcode: WebSocketFrame.binary, payload: [UInt8](repeating: 7, count: 256))
        XCTAssertEqual(Array(mid[0..<4]), [0x82, 126, 1, 0])
        XCTAssertEqual(mid.count, 260)
        let big = WebSocketFrame.encode(opcode: WebSocketFrame.binary, payload: [UInt8](repeating: 1, count: 65536))
        XCTAssertEqual(Array(big[0..<10]), [0x82, 127, 0, 0, 0, 0, 0, 1, 0, 0])
    }

    func testDecodeMaskedClientFrame() {
        let bytes: [UInt8] = [0x81, 0x85, 0x37, 0xfa, 0x21, 0x3d, 0x7f, 0x9f, 0x4d, 0x51, 0x58, 0xFF]
        let d = WebSocketFrame.decode(bytes)
        XCTAssertEqual(d?.frame, .init(fin: true, opcode: 1, payload: Array("Hello".utf8)))
        XCTAssertEqual(d?.consumed, 11)
        XCTAssertNil(WebSocketFrame.decode(Array(bytes.prefix(10))))
        XCTAssertNil(WebSocketFrame.decode([0x81]))
        let mid = WebSocketFrame.encode(opcode: 2, payload: [UInt8](repeating: 3, count: 300))
        XCTAssertEqual(WebSocketFrame.decode(mid)?.frame.payload.count, 300)
        XCTAssertNil(WebSocketFrame.decode(Array(mid.prefix(3))))
    }
}
