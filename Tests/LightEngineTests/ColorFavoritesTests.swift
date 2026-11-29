import XCTest
@testable import LightEngine

final class ColorFavoritesTests: XCTestCase {
    typealias C = ColorFavorites.RGB
    let red = C(r: 1, g: 0, b: 0), blue = C(r: 0, g: 0, b: 1), amber = C(r: 1, g: 0.5, b: 0)

    func testAddAndTrim() {
        var f = ColorFavorites(capacity: 2)
        f.add(red); f.add(blue)
        XCTAssertEqual(f.colors, [blue, red])
        f.add(C(r: 0.9995, g: 0, b: 0))
        XCTAssertEqual(f.colors, [C(r: 0.9995, g: 0, b: 0), blue])
        f.add(amber)
        XCTAssertEqual(f.colors, [amber, C(r: 0.9995, g: 0, b: 0)])
        XCTAssertEqual(ColorFavorites(capacity: 0).capacity, 1)
    }

    func testRemoveAndSlot() {
        var f = ColorFavorites(capacity: 4)
        f.add(red); f.add(blue); f.add(amber)
        f.remove(at: 1); f.remove(at: 9)
        XCTAssertEqual(f.colors, [amber, red])
        XCTAssertEqual(f.slot(1), red)
        XCTAssertNil(f.slot(2))
        XCTAssertNil(f.slot(-1))
    }
}
