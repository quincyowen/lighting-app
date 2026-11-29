import Foundation

public enum PixelUniverseSplit {
    public struct Span: Equatable {
        public var universe: Int
        public var address: Int
        public var firstPixel: Int
        public var pixelCount: Int
        public init(universe: Int, address: Int, firstPixel: Int, pixelCount: Int) {
            self.universe = universe
            self.address = address
            self.firstPixel = firstPixel
            self.pixelCount = pixelCount
        }
    }
    
    public static func pixelsPerUniverse(channelsPerPixel: Int) -> Int {
        guard channelsPerPixel > 0 else {
            return 0
        }
        return 512 / channelsPerPixel
    }
    
    public static func spans(pixels: Int, channelsPerPixel: Int, startUniverse: Int, startAddress: Int) -> [Span] {
        guard pixels > 0,
              channelsPerPixel > 0,
              channelsPerPixel <= 512,
              startAddress >= 1,
              startAddress <= 512 else {
            return []
        }
        
        var result: [Span] = []
        var remainingPixels = pixels
        var currentUniverse = startUniverse
        var currentAddress = startAddress
        var firstPixel = 0
        
        while remainingPixels > 0 {
            let pixelsPerUniverse = PixelUniverseSplit.pixelsPerUniverse(channelsPerPixel: channelsPerPixel)
            
            // Calculate how many pixels we can fit in the current universe
            let availableChannels = 512 - (currentAddress - 1)
            let pixelsInCurrentUniverse = availableChannels / channelsPerPixel
            
            // If we can't fit any pixels in this universe, skip to next one
            if pixelsInCurrentUniverse <= 0 {
                currentUniverse += 1
                currentAddress = 1
                continue
            }
            
            // Calculate how many pixels we'll actually place in this universe
            let pixelsToPlace = min(pixelsInCurrentUniverse, remainingPixels)
            
            result.append(Span(
                universe: currentUniverse,
                address: currentAddress,
                firstPixel: firstPixel,
                pixelCount: pixelsToPlace
            ))
            
            // Update counters for next iteration
            remainingPixels -= pixelsToPlace
            firstPixel += pixelsToPlace
            
            // Move to next universe, starting at address 1
            currentUniverse += 1
            currentAddress = 1
        }
        
        return result
    }
    
    public static func location(pixel: Int, channelsPerPixel: Int, startUniverse: Int, startAddress: Int) -> (universe: Int, address: Int)? {
        guard pixel >= 0 else {
            return nil
        }
        
        let spans = PixelUniverseSplit.spans(pixels: pixel + 1, channelsPerPixel: channelsPerPixel, startUniverse: startUniverse, startAddress: startAddress)
        
        // If spans is empty, return nil
        guard !spans.isEmpty else {
            return nil
        }
        
        // Find the span that contains this pixel
        var cumulativePixels = 0
        for span in spans {
            let endPixel = cumulativePixels + span.pixelCount
            if pixel < endPixel {
                // Calculate the address of this pixel's first channel
                let pixelOffset = pixel - cumulativePixels
                let channelOffset = pixelOffset * channelsPerPixel
                let address = span.address + channelOffset
                return (universe: span.universe, address: address)
            }
            cumulativePixels = endPixel
        }
        
        return nil
    }
}