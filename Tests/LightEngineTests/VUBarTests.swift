import XCTest
@testable import LightEngine

final class VUBarTests: XCTestCase {
    private func same(_ a: [Double], _ b: [Double], file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(a.count, b.count, file: file, line: line)
        for (x, y) in zip(a, b) { XCTAssertEqual(x, y, accuracy: 1e-9, file: file, line: line) }
    }

    func testSoftTopPixel() {
        same(VUBar.levels(value: 0.45, count: 4, peak: nil), [1, 0.8, 0, 0])
        same(VUBar.levels(value: 2, count: 3, peak: nil), [1, 1, 1])
        same(VUBar.levels(value: 0, count: 2, peak: 0), [0, 0])
        XCTAssertEqual(VUBar.levels(value: 1, count: 0, peak: 1), [])
    }

    func testPeakHold() {
        same(VUBar.levels(value: 0.25, count: 8, peak: 0.7), [1, 1, 0, 0, 0, 1, 0, 0])
        same(VUBar.levels(value: 0, count: 4, peak: 1), [0, 0, 0, 1])
    }

    func testZones() {
        XCTAssertEqual((0..<10).map { VUBar.zone(index: $0, count: 10) },
                       ["green", "green", "green", "green", "green", "green", "yellow", "yellow", "red", "red"])
    }
}
