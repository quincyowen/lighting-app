import Foundation
#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif

public struct Effect: Equatable {
    public enum Waveform: String, Equatable {
        case sine
        case square
        case ramp
    }

    public var id: String
    public var attributes: [FixtureAttribute]
    public var waveform: Waveform
    public var speedHz: Double
    public var size: Double
    /// 0...1 cycle offset. 0.25 puts a sine at its positive peak when time is 0.
    public var phase: Double

    public init(
        id: String,
        attributes: [FixtureAttribute],
        waveform: Waveform = .sine,
        speedHz: Double = 1,
        size: Double = 0.1,
        phase: Double = 0
    ) {
        self.id = id
        self.attributes = attributes
        self.waveform = waveform
        self.speedHz = speedHz
        self.size = size
        self.phase = phase
    }

    func sample(at time: Double) -> Double {
        var cycle = (time * speedHz + phase).truncatingRemainder(dividingBy: 1)
        if cycle < 0 { cycle += 1 }
        switch waveform {
        case .sine:
            return Double(sin(2 * Double.pi * cycle))
        case .square:
            return cycle < 0.5 ? 1 : -1
        case .ramp:
            return cycle * 2 - 1
        }
    }
}
