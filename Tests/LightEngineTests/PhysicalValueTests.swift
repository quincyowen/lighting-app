import XCTest
@testable import LightEngine

final class PhysicalValueTests: XCTestCase {
    private let strobe = CapabilityRange(name: "Strobe", dmxFrom: 10, dmxTo: 255, physicalFrom: 0.5, physicalTo: 25)
    private let slowing = CapabilityRange(name: "Rotate", dmxFrom: 0, dmxTo: 9, physicalFrom: 10, physicalTo: 1)

    func testToPhysical() {
        XCTAssertEqual(PhysicalValue.physical(strobe, dmx: 10)!, 0.5, accuracy: 1e-9)
        XCTAssertEqual(PhysicalValue.physical(strobe, dmx: 255)!, 25, accuracy: 1e-9)
        XCTAssertEqual(PhysicalValue.physical(strobe, dmx: 132)!, 12.7, accuracy: 1e-9)
        XCTAssertNil(PhysicalValue.physical(strobe, dmx: 9))
        XCTAssertNil(PhysicalValue.physical(CapabilityRange(name: "Open", dmxFrom: 0, dmxTo: 9), dmx: 5))
        XCTAssertEqual(PhysicalValue.physical(CapabilityRange(name: "One", dmxFrom: 7, dmxTo: 7, physicalFrom: 3, physicalTo: 9), dmx: 7), 3)
    }

    func testToDMX() {
        XCTAssertEqual(PhysicalValue.dmx(strobe, physical: 12.7), 132)
        XCTAssertNil(PhysicalValue.dmx(strobe, physical: 30))
        XCTAssertEqual(PhysicalValue.dmx(slowing, physical: 5.5), 5)
        XCTAssertEqual(PhysicalValue.dmx(slowing, physical: 10), 0)
        XCTAssertEqual(PhysicalValue.dmx(CapabilityRange(name: "Flat", dmxFrom: 20, dmxTo: 30, physicalFrom: 2, physicalTo: 2), physical: 2), 20)
        XCTAssertNil(PhysicalValue.dmx(CapabilityRange(name: "Flat", dmxFrom: 20, dmxTo: 30, physicalFrom: 2, physicalTo: 2), physical: 3))
    }

    func testFind() {
        XCTAssertEqual(PhysicalValue.find([slowing, strobe], physical: 20), 205)
        XCTAssertEqual(PhysicalValue.find([slowing, strobe], physical: 1), 9)
        XCTAssertNil(PhysicalValue.find([slowing, strobe], physical: 100))
    }
}
