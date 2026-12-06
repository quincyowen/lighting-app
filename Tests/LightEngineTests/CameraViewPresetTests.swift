import XCTest
@testable import LightEngine

final class CameraViewPresetTests: XCTestCase {
    func testPresets() {
        XCTAssertEqual(CameraViewPreset.names, ["front", "back", "left", "right", "top", "iso"])
        let b = CameraViewPreset.angles(" Back ")
        XCTAssertEqual(b?.azimuth, 180)
        XCTAssertEqual(b?.elevation, 15)
        XCTAssertEqual(CameraViewPreset.angles("TOP")?.elevation, 89)
        XCTAssertEqual(CameraViewPreset.angles("iso")?.azimuth, 45)
        XCTAssertEqual(CameraViewPreset.angles("left")?.azimuth, 270)
    }

    func testEveryNameResolvesAndUnknownIsNil() {
        for n in CameraViewPreset.names { XCTAssertNotNil(CameraViewPreset.angles(n), n) }
        XCTAssertNil(CameraViewPreset.angles("bottom"))
        XCTAssertNil(CameraViewPreset.angles(""))
    }
}
