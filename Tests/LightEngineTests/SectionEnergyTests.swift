import XCTest
@testable import LightEngine

final class SectionEnergyTests: XCTestCase {
    func testKnownSections() {
        XCTAssertEqual(SectionEnergy.guess("Verse 2"), 0.45)
        XCTAssertEqual(SectionEnergy.guess("Pre-Chorus"), 0.65)
        XCTAssertEqual(SectionEnergy.guess("PRE CHORUS"), 0.65)
        XCTAssertEqual(SectionEnergy.guess("Chorus 3"), 0.9)
        XCTAssertEqual(SectionEnergy.guess("Bridge"), 0.75)
        XCTAssertEqual(SectionEnergy.guess("Intro"), 0.3)
        XCTAssertEqual(SectionEnergy.guess("Outro / Tag"), 0.35)
        XCTAssertEqual(SectionEnergy.guess("Instrumental"), 0.55)
        XCTAssertEqual(SectionEnergy.guess("Spoken Prayer"), 0.15)
    }

    func testDefaultsAndOrder() {
        XCTAssertEqual(SectionEnergy.guess("Announcements"), 0.5)
        XCTAssertEqual(SectionEnergy.guess(""), 0.5)
        XCTAssertEqual(SectionEnergy.guess("Intro Verse"), 0.45)
        XCTAssertEqual(SectionEnergy.guess("Hook"), 0.9)
    }

    func testGuessesKeepOrder() {
        XCTAssertEqual(SectionEnergy.guesses(["Intro", "Verse", "Chorus", "Verse", "Bridge", "Chorus", "Outro"]), [0.3, 0.45, 0.9, 0.45, 0.75, 0.9, 0.35])
        XCTAssertEqual(SectionEnergy.guesses([]), [])
    }
}
