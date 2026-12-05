import Foundation

/// In-memory stand-in for an NDI receiver and sender.
///
/// A real receiver would be some other `PixelFrameSource`. A real sender would
/// be some other `PixelFrameSink`. This type keeps the last picture only, so
/// tests and the app can loop the canvas without linking an NDI SDK.
public final class NDILoopback: PixelFrameSource, PixelFrameSink {
    public let name: String
    public private(set) var frame: PixelFrame?

    public init(name: String) {
        self.name = name
    }

    public func latestFrame() -> PixelFrame? { frame }

    public func publish(_ frame: PixelFrame) {
        self.frame = frame
    }
}

/// Moves pictures between an effect-pad canvas and the NDI frame interfaces.
///
/// Input replaces canvas pixels with the picture (level is the brightest channel).
/// Output publishes the canvas, trails included, through `PadNDIOut`. No SDK calls.
public enum NDICanvas {
    public static func apply(_ source: PixelFrameSource, to pad: inout EffectPad, gain: Double = 1) {
        guard let frame = source.latestFrame() else { return }
        pad.ingest(frame, gain: gain)
    }

    public static func frame(_ pad: EffectPad) -> PixelFrame {
        PadNDIOut.frame(colors: pad.displayColors(), cols: pad.width, rows: pad.height, scale: 1)
    }

    public static func publish(_ pad: EffectPad, to sink: PixelFrameSink) {
        sink.publish(frame(pad))
    }
}
