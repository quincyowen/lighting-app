import XCTest
@testable import LightEngine

final class RDMSensorTypeNameTests: XCTestCase {
    func testName() {
        XCTAssertEqual(RDMSensorTypeName.name(0), "Temperature")
        XCTAssertEqual(RDMSensorTypeName.name(1), "Voltage")
        XCTAssertEqual(RDMSensorTypeName.name(0x0A), "Density")
        XCTAssertEqual(RDMSensorTypeName.name(15), "Power")
        XCTAssertEqual(RDMSensorTypeName.name(0x7F), "Other")
        XCTAssertEqual(RDMSensorTypeName.name(0x10), "Sensor type 0x10")
        XCTAssertEqual(RDMSensorTypeName.name(0xFE), "Sensor type 0xFE")
        XCTAssertEqual(RDMSensorTypeName.name(256), "Invalid")
        XCTAssertEqual(RDMSensorTypeName.name(-1), "Invalid")
    }
}
