import XCTest
@testable import LightEngine

final class AgendaTests: XCTestCase {
    let walkIn = AgendaRule(weekday: 1, hour: 9, minute: 45, cueID: "walkin")
    let late = AgendaRule(weekday: 7, hour: 23, minute: 59, cueID: "late")

    func testMinuteOfWeek() {
        XCTAssertEqual(Agenda.minuteOfWeek(weekday: 1, hour: 9, minute: 45), 585)
        XCTAssertEqual(Agenda.minuteOfWeek(weekday: 7, hour: 23, minute: 59), 10079)
    }

    func testMinutesUntil() {
        XCTAssertEqual(Agenda.minutesUntil(walkIn, now: 585), 0)
        XCTAssertEqual(Agenda.minutesUntil(walkIn, now: 500), 85)
        XCTAssertEqual(Agenda.minutesUntil(walkIn, now: 600), 10065)
        XCTAssertEqual(Agenda.minutesUntil(walkIn, now: 10079), 586)
    }

    func testDue() {
        XCTAssertEqual(Agenda.due([walkIn, late], previous: 580, now: 585), ["walkin"])
        XCTAssertEqual(Agenda.due([walkIn, late], previous: 585, now: 590), [])
        XCTAssertEqual(Agenda.due([walkIn, late], previous: 10070, now: 590), ["walkin", "late"])
        XCTAssertEqual(Agenda.due([walkIn, late], previous: 300, now: 300), [])
    }
}
