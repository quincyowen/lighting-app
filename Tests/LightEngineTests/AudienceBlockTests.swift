import XCTest
@testable import LightEngine

final class AudienceBlockTests: XCTestCase {
    func testSeatsWithAisle() {
        let s = AudienceBlock.seats(rows: 2, cols: 3, origin: [0, 10], seatWidth: 0.5, rowDepth: 1, aisleEvery: 2, aisleWidth: 1.5)
        XCTAssertEqual(s, [[0.25, 10.5], [0.75, 10.5], [2.75, 10.5], [0.25, 11.5], [0.75, 11.5], [2.75, 11.5]])
    }

    func testNoAisleAndBadInput() {
        XCTAssertEqual(AudienceBlock.seats(rows: 1, cols: 2, origin: [1, 1], seatWidth: 1, rowDepth: 2, aisleEvery: 0, aisleWidth: 9), [[1.5, 2], [2.5, 2]])
        XCTAssertEqual(AudienceBlock.seats(rows: 0, cols: 2, origin: [0, 0], seatWidth: 1, rowDepth: 1, aisleEvery: 0, aisleWidth: 0), [])
        XCTAssertEqual(AudienceBlock.seats(rows: 1, cols: 1, origin: [0], seatWidth: 1, rowDepth: 1, aisleEvery: 0, aisleWidth: 0), [])
    }

    func testWidth() {
        XCTAssertEqual(AudienceBlock.width(cols: 3, seatWidth: 0.5, aisleEvery: 2, aisleWidth: 1.5), 3)
        XCTAssertEqual(AudienceBlock.width(cols: 4, seatWidth: 0.5, aisleEvery: 2, aisleWidth: 1.5), 3.5)
        XCTAssertEqual(AudienceBlock.width(cols: 4, seatWidth: 0.5, aisleEvery: 0, aisleWidth: 1.5), 2)
        XCTAssertEqual(AudienceBlock.width(cols: 0, seatWidth: 0.5, aisleEvery: 2, aisleWidth: 1.5), 0)
    }
}
