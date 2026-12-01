import XCTest
@testable import LightEngine

final class RingBufferTests: XCTestCase {
    func testRing() {
        var r = RingBuffer<Int>(capacity: 3)
        XCTAssertNil(r.last)
        r.append(1); r.append(2)
        XCTAssertFalse(r.isFull)
        r.append(3); r.append(4)
        XCTAssertEqual(r.elements, [2, 3, 4])
        XCTAssertTrue(r.isFull)
        XCTAssertEqual(r.last, 4)
        r.removeAll()
        XCTAssertEqual(r.count, 0)
        var one = RingBuffer<String>(capacity: 0)
        one.append("a"); one.append("b")
        XCTAssertEqual(one.capacity, 1)
        XCTAssertEqual(one.elements, ["b"])
    }
}
