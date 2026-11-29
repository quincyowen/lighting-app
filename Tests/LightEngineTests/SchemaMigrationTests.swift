import XCTest
@testable import LightEngine

final class SchemaMigrationTests: XCTestCase {
    struct Boom: Error, Equatable {}

    let chain = SchemaMigration(current: 3, steps: [
        1: { d in var o = d; o["pages"] = o["pages"] ?? [String](); return o },
        2: { d in var o = d; o["title"] = (o["name"] as? String ?? "Untitled"); o["name"] = nil; return o },
    ])

    func testMigrates() throws {
        let out = try chain.migrate(["name": "Easter"])
        XCTAssertEqual(out["schemaVersion"] as? Int, 3)
        XCTAssertEqual(out["title"] as? String, "Easter")
        XCTAssertNil(out["name"])
        XCTAssertEqual((out["pages"] as? [String])?.count, 0)
        let same = try chain.migrate(["schemaVersion": 3, "title": "x"])
        XCTAssertEqual(same["title"] as? String, "x")
        XCTAssertEqual(chain.version(of: ["schemaVersion": "2"]), 1)
    }

    func testFailures() {
        XCTAssertThrowsError(try chain.migrate(["schemaVersion": 4])) { XCTAssertEqual($0 as? SchemaMigration.Failure, .tooNew(4)) }
        let gap = SchemaMigration(current: 3, steps: [1: { $0 }])
        XCTAssertThrowsError(try gap.migrate([:])) { XCTAssertEqual($0 as? SchemaMigration.Failure, .missingStep(2)) }
        let bad = SchemaMigration(current: 2, steps: [1: { _ in throw Boom() }])
        XCTAssertThrowsError(try bad.migrate([:])) { XCTAssertEqual($0 as? Boom, Boom()) }
    }
}
