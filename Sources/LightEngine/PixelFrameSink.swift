import Foundation

public protocol PixelFrameSink: AnyObject {
    var name: String { get }
    func publish(_ frame: PixelFrame)
}

public final class RecordingFrameSink: PixelFrameSink {
    public let name: String
    public let keep: Int
    public private(set) var frames: [PixelFrame] = []
    public init(name: String, keep: Int) { self.name = name; self.keep = keep }
    public func publish(_ frame: PixelFrame) {
        frames.append(frame)
        while frames.count > max(1, keep) {
            frames.removeFirst()
        }
    }
}

public enum PadNDIOut {
    public static func frame(colors: [PadRGB], cols: Int, rows: Int, scale: Int) -> PixelFrame {
        let s = PadFrameRender.size(cols: cols, rows: rows, scale: scale)
        return PixelFrame(width: s[0], height: s[1], rgba: PadFrameRender.rgba(colors: colors, cols: cols, rows: rows, scale: scale))
    }
    
    public static func publish(colors: [PadRGB], cols: Int, rows: Int, scale: Int, to sink: PixelFrameSink) {
        sink.publish(frame(colors: colors, cols: cols, rows: rows, scale: scale))
    }
}