import XCTest
@testable import LightEngine

final class MCPFoundationTests: XCTestCase {
    func testTargetsChannelsAndTrySet() throws {
        let e = try MCPRig.engine()
        XCTAssertEqual(e.resolveTargets(["stage", "w1", "nope", "hz"]), ["w1", "w2", "m1", "m2", "hz"])
        XCTAssertEqual(e.resolveTargets(["movers"]), ["m1", "m2"])
        XCTAssertEqual(e.channels(of: "hz").map { $0.attribute }, ["dimmer", "fan"])
        XCTAssertEqual(e.channels(of: "nope").count, 0)
        XCTAssertTrue(e.trySetProgrammer(fixture: "w1", attribute: "red", value: 2))
        XCTAssertFalse(e.trySetProgrammer(fixture: "w1", attribute: "pan", value: 0.5))
        XCTAssertEqual(MCPRig.level(e, "w1", "red"), 1)
    }

    func testSpecSchemaValidationAndArgs() {
        let spec = MCPToolSpec(name: "demo", description: "Demo", fields: [
            ArgSchema.Field(name: "targets", kind: .array, required: true),
            ArgSchema.Field(name: "level", kind: .number, minimum: 0, maximum: 1),
            ArgSchema.Field(name: "mode", kind: .string, allowed: ["a", "b"]),
        ])
        let schema = spec.inputSchema()
        XCTAssertEqual(schema["required"] as? [String], ["targets"])
        let props = schema["properties"] as? [String: Any] ?? [:]
        XCTAssertEqual((props["level"] as? [String: Any])?["maximum"] as? Double, 1)
        XCTAssertEqual(((props["targets"] as? [String: Any])?["items"] as? [String: Any])?["type"] as? String, "string")
        XCTAssertNil(spec.validate(["targets": ["w1"], "level": 1]))
        XCTAssertEqual(spec.validate(["level": 2]), "missing targets; level must be <= 1")
        let args: [String: Any] = ["n": 3, "d": 0.5, "s": ["a", 1, "b"], "e": [1, 0.5, "x"]]
        XCTAssertEqual(MCPArgs.number(args, "n"), 3)
        XCTAssertEqual(MCPArgs.number(args, "d"), 0.5)
        XCTAssertEqual(MCPArgs.strings(args, "s"), ["a", "b"])
        XCTAssertEqual(MCPArgs.numbers(args, "e"), [1, 0.5])
        XCTAssertEqual(MCPArgs.json(["b": 1, "a": "x/y"]), "{\"a\":\"x/y\",\"b\":1}")
    }
}
