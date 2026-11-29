import XCTest
@testable import LightEngine

final class AspectFitTests: XCTestCase {
    private func close(_ a: [Double], _ b: [Double], file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(a.count, 4, file: file, line: line)
        for (p, q) in zip(a, b) { XCTAssertEqual(p, q, accuracy: 1e-9, file: file, line: line) }
    }

    func testWideVideoOnLongWall() {
        let w: Double = (16.0 / 9.0) / 4
        close(AspectFit.sourceRect(sourceWidth: 1920, sourceHeight: 1080, destWidth: 16, destHeight: 4, mode: .fill), [0, (1 - 4.0 / 9.0) / 2, 1, 4.0 / 9.0])
        close(AspectFit.destRect(sourceWidth: 1920, sourceHeight: 1080, destWidth: 16, destHeight: 4, mode: .fill), [0, 0, 1, 1])
        close(AspectFit.destRect(sourceWidth: 1920, sourceHeight: 1080, destWidth: 16, destHeight: 4, mode: .fit), [(1 - w) / 2, 0, w, 1])
        close(AspectFit.sourceRect(sourceWidth: 1920, sourceHeight: 1080, destWidth: 16, destHeight: 4, mode: .fit), [0, 0, 1, 1])
    }

    func testTallVideoOnSquareAndEdges() {
        close(AspectFit.sourceRect(sourceWidth: 200, sourceHeight: 100, destWidth: 10, destHeight: 10, mode: .fill), [0.25, 0, 0.5, 1])
        close(AspectFit.destRect(sourceWidth: 200, sourceHeight: 100, destWidth: 10, destHeight: 10, mode: .fit), [0, 0.25, 1, 0.5])
        close(AspectFit.destRect(sourceWidth: 200, sourceHeight: 100, destWidth: 10, destHeight: 10, mode: .stretch), [0, 0, 1, 1])
        close(AspectFit.sourceRect(sourceWidth: 0, sourceHeight: 100, destWidth: 10, destHeight: 10, mode: .fill), [0, 0, 1, 1])
    }
}
