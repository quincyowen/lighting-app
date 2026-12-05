import XCTest
@testable import LightEngine

final class MCPColorTemperatureTests: XCTestCase {
    func testKelvinToRGB() {
        XCTAssertEqual(ColorTemperatureRGB.rgb(kelvin: 1800), [255, 126, 0])
        XCTAssertEqual(ColorTemperatureRGB.rgb(kelvin: 2700), [255, 167, 87])
        XCTAssertEqual(ColorTemperatureRGB.rgb(kelvin: 3200), [255, 184, 123])
        XCTAssertEqual(ColorTemperatureRGB.rgb(kelvin: 6500), [255, 254, 250])
        XCTAssertEqual(ColorTemperatureRGB.rgb(kelvin: 10000), [202, 218, 255])
        XCTAssertEqual(ColorTemperatureRGB.rgb(kelvin: 12000), [191, 211, 255])
        XCTAssertEqual(ColorTemperatureRGB.rgb(kelvin: 500), ColorTemperatureRGB.rgb(kelvin: 1000))
    }

    func testToolSetsProgrammerColor() throws {
        let e = try MCPRig.engine()
        XCTAssertEqual(MCPSetColorTemperatureTool.call(e, ["targets": ["washes"], "kelvin": 3200]), .ok("Set 3200 K (#FFB87B) on 2 fixture(s): w1, w2"))
        XCTAssertEqual(try XCTUnwrap(MCPRig.level(e, "w1", "red")), 1, accuracy: 0.001)
        XCTAssertEqual(try XCTUnwrap(MCPRig.level(e, "w1", "green")), 184.0 / 255, accuracy: 0.001)
        XCTAssertEqual(try XCTUnwrap(MCPRig.level(e, "w2", "blue")), 123.0 / 255, accuracy: 0.001)
        XCTAssertEqual(try XCTUnwrap(MCPRig.level(e, "w1", "white")), 0, accuracy: 0.001)
    }

    func testToolErrors() throws {
        let e = try MCPRig.engine()
        XCTAssertEqual(MCPSetColorTemperatureTool.call(e, ["targets": ["hz"], "kelvin": 3200]), .fail("No color channels on: hz"))
        XCTAssertTrue(MCPSetColorTemperatureTool.call(e, ["targets": ["w1"], "kelvin": 500]).isError)
        XCTAssertTrue(MCPSetColorTemperatureTool.call(e, ["targets": ["w1"], "kelvin": 20000]).isError)
        XCTAssertTrue(MCPSetColorTemperatureTool.call(e, ["targets": ["w1"]]).isError)
    }
}
