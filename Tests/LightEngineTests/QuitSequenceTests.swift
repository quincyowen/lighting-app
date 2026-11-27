import XCTest
@testable import LightEngine

final class QuitSequenceTests: XCTestCase {
    func testPlan() {
        XCTAssertEqual(QuitSequence.plan(activateBeforeQuit: ["house"], zeroDimmers: true, lampOff: false, zeroAll: true),
                       [.activate(["house"]), .wait(0.5), .zeroDimmers, .zeroAll])
        XCTAssertEqual(QuitSequence.plan(activateBeforeQuit: [], zeroDimmers: false, lampOff: true, zeroAll: false), [.lampOff])
        XCTAssertEqual(QuitSequence.plan(activateBeforeQuit: [], zeroDimmers: false, lampOff: false, zeroAll: false), [])
    }

    func testStartup() {
        let all = ["walkin", "house", "haze"]
        XCTAssertEqual(QuitSequence.startupActive(playbacks: all, activateAtStartup: ["haze", "walkin"], restore: false, saved: ["house"]), ["walkin", "haze"])
        XCTAssertEqual(QuitSequence.startupActive(playbacks: all, activateAtStartup: ["haze"], restore: true, saved: ["house"]), ["house"])
        XCTAssertEqual(QuitSequence.startupActive(playbacks: all, activateAtStartup: ["haze"], restore: true, saved: []), ["haze"])
    }
}
