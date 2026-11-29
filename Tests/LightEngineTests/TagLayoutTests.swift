import XCTest
@testable import LightEngine

final class TagLayoutTests: XCTestCase {
    let tags: [TagLayout.Tag] = [
        .init(x: 0, y: 0, width: 10, height: 4), .init(x: 5, y: 1, width: 10, height: 4),
        .init(x: 30, y: 0, width: 10, height: 4), .init(x: 0, y: 2, width: 4, height: 4)]

    func testPlace() {
        XCTAssertEqual(TagLayout.place(tags), [0, 4, 0, 4])
        XCTAssertEqual(TagLayout.place(tags, gap: 1), [0, 5, 0, 5])
        XCTAssertEqual(TagLayout.place([]), [])
    }

    func testChain() {
        let stack: [TagLayout.Tag] = [.init(x: 0, y: 0, width: 5, height: 2), .init(x: 1, y: 0, width: 5, height: 2), .init(x: 2, y: 1, width: 5, height: 2)]
        XCTAssertEqual(TagLayout.place(stack), [0, 2, 4])
    }
}
