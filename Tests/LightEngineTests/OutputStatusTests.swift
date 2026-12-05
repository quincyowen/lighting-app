import XCTest
@testable import LightEngine

final class OutputStatusTests: XCTestCase {
    private final class FailingNode: DMXOutput, ReportsOutputError {
        var lastError: String? = "host unreachable"
        func send(universes: [Int: [UInt8]], at time: Double) {}
        func close() {}
    }

    private func settings(_ proto: OutputProtocol, host: String, simulate: Bool = false) -> ShowSettings {
        var s = ShowSettings()
        s.outputProtocol = proto
        s.outputHost = host
        s.sacnMulticast = false
        s.simulateOutput = simulate
        return s
    }

    func testNoWarningWhenOutputIsAsConfigured() {
        XCTAssertNil(OutputStatus.warning(settings: settings(.loopback, host: ""), output: nil))
        XCTAssertNil(OutputStatus.warning(settings: settings(.artnet, host: "", simulate: true), output: nil))
        XCTAssertNil(OutputStatus.warning(settings: settings(.artnet, host: "10.0.0.5"), output: nil))
        XCTAssertNil(OutputStatus.warning(settings: settings(.artnet, host: "10.0.0.5"), output: LoopbackOutput()))
    }

    func testMissingHostWarns() {
        XCTAssertEqual(OutputStatus.warning(settings: settings(.artnet, host: "  "), output: nil),
                       "No Art-Net target — simulated output. Check the output host in Design > Output.")
        XCTAssertEqual(OutputStatus.warning(settings: settings(.sacn, host: "not a host"), output: nil),
                       "No sACN target — simulated output. Check the output host in Design > Output.")
    }

    func testSocketAndSendFailuresWarn() {
        let s = settings(.artnet, host: "10.0.0.5")
        XCTAssertEqual(OutputStatus.warning(settings: s, output: SimulatedOutput(note: "Art-Net socket unavailable — simulated output")),
                       "Art-Net socket unavailable — simulated output. Showing simulated output only.")
        let guarded = GuardedOutput(network: FailingNode(), note: "Art-Net 10.0.0.5")
        XCTAssertNil(OutputStatus.warning(settings: s, output: guarded))
        guarded.send(universes: [1: [0]], at: 0)
        guarded.close()
        XCTAssertEqual(OutputStatus.warning(settings: s, output: guarded),
                       "Art-Net 10.0.0.5 is not answering (host unreachable). Showing simulated output only.")
    }
}
