import XCTest
@testable import LightEngine

final class AmberSplitTests: XCTestCase {
    private func same(_ a: [Double], _ b: [Double], file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(a.count, b.count, file: file, line: line)
        for (x, y) in zip(a, b) { XCTAssertEqual(x, y, accuracy: 1e-9, file: file, line: line) }
    }

    func testSplit() {
        same(AmberSplit.split(red: 1, green: 0.5, blue: 0), [0, 0, 0, 1])
        same(AmberSplit.split(red: 1, green: 1, blue: 0), [0, 0.5, 0, 1])
        same(AmberSplit.split(red: 0.6, green: 0.2, blue: 0.3), [0.2, 0, 0.3, 0.4])
        same(AmberSplit.split(red: 0, green: 1, blue: 1), [0, 1, 1, 0])
        same(AmberSplit.split(red: 2, green: -1, blue: 5), [1, 0, 1, 0])
    }

    func testMerge() {
        same(AmberSplit.merge(red: 0.2, green: 0, blue: 0.3, amber: 0.4), [0.6, 0.2, 0.3])
        same(AmberSplit.merge(red: 0.8, green: 0.9, blue: 0, amber: 1), [1, 1, 0])
        let parts = AmberSplit.split(red: 0.7, green: 0.6, blue: 0.1)
        same(AmberSplit.merge(red: parts[0], green: parts[1], blue: parts[2], amber: parts[3]), [0.7, 0.6, 0.1])
    }
}
