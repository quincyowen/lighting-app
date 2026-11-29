import XCTest
@testable import LightEngine

final class ArgSchemaTests: XCTestCase {
    let fields = [
        ArgSchema.Field(name: "cue", kind: .integer, required: true, minimum: 1),
        ArgSchema.Field(name: "level", kind: .number, minimum: 0, maximum: 1),
        ArgSchema.Field(name: "mode", kind: .string, allowed: ["go", "back"]),
        ArgSchema.Field(name: "ids", kind: .array),
        ArgSchema.Field(name: "solo", kind: .boolean),
    ]

    func testValid() {
        XCTAssertEqual(ArgSchema.validate(["cue": 3, "level": 0.5, "mode": "go", "ids": ["a"], "solo": true], fields: fields), [])
        XCTAssertEqual(ArgSchema.validate(["cue": 1, "level": 1], fields: fields), [])
    }

    func testErrors() {
        XCTAssertEqual(ArgSchema.validate([:], fields: fields), ["missing cue"])
        XCTAssertEqual(ArgSchema.validate(["cue": "3", "level": 1.5, "mode": "stop", "ids": "a", "solo": 1, "zz": 1, "aa": 2], fields: fields),
                       ["cue must be integer", "level must be <= 1", "mode must be one of go, back", "ids must be array", "solo must be boolean", "unknown aa", "unknown zz"])
        XCTAssertEqual(ArgSchema.validate(["cue": 0, "level": -0.25], fields: fields), ["cue must be >= 1", "level must be >= 0"])
        XCTAssertEqual(ArgSchema.validate(["cue": 2, "extra": 1], fields: fields, allowExtra: true), [])
    }
}
