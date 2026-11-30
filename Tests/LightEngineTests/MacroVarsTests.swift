import XCTest
@testable import LightEngine

final class MacroVarsTests: XCTestCase {
    func testExpand() {
        XCTAssertEqual(MacroVars.expand("Go Seq $seq Cue $CUE", vars: ["SEQ": "4", "cue": "2.5"]), "Go Seq 4 Cue 2.5")
        XCTAssertEqual(MacroVars.expand("Fixture $missing At $lvl%", vars: ["lvl": "50"]), "Fixture $missing At 50%")
        XCTAssertEqual(MacroVars.expand("Cost $$5 and $ alone $", vars: [:]), "Cost $5 and $ alone $")
        XCTAssertEqual(MacroVars.expand("$a$b-$a_1", vars: ["a": "X", "b": "Y", "a_1": "Z"]), "XY-Z")
    }

    func testNames() {
        XCTAssertEqual(MacroVars.names(in: "Go $Seq $cue $seq $$x $"), ["Seq", "cue"])
        XCTAssertEqual(MacroVars.names(in: "nothing here"), [])
    }
}
