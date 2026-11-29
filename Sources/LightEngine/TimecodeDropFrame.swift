import Foundation

public enum TimecodeDropFrame {
    public static let framesPerDay = 2_589_408
    
    public static func frameNumber(hours: Int, minutes: Int, seconds: Int, frames: Int) -> Int? {
        // Validate input ranges
        guard hours >= 0 && hours <= 23 &&
              minutes >= 0 && minutes <= 59 &&
              seconds >= 0 && seconds <= 59 &&
              frames >= 0 && frames <= 29 else {
            return nil
        }
        
        // Check for dropped frames: seconds == 0 && minutes % 10 != 0 && frames < 2
        if seconds == 0 && minutes % 10 != 0 && frames < 2 {
            return nil
        }
        
        let totalMinutes = 60 * hours + minutes
        let result = 108000 * hours + 1800 * minutes + 30 * seconds + frames - 2 * (totalMinutes - totalMinutes / 10)
        return result
    }
    
    public static func timecode(frameNumber: Int) -> (hours: Int, minutes: Int, seconds: Int, frames: Int) {
        // Normalize frame number to be within one day
        let n = ((frameNumber % framesPerDay) + framesPerDay) % framesPerDay
        
        // Apply drop-frame correction
        let d = n / 17982
        let m = n % 17982
        
        var correctedN = n
        if m > 1 {
            correctedN += 18 * d + 2 * ((m - 2) / 1798)
        } else {
            correctedN += 18 * d
        }
        
        let frames = correctedN % 30
        let seconds = (correctedN / 30) % 60
        let minutes = (correctedN / 1800) % 60
        let hours = (correctedN / 108000) % 24
        
        return (hours, minutes, seconds, frames)
    }
    
    public static func format(frameNumber: Int) -> String {
        let tc = timecode(frameNumber: frameNumber)
        return String(format: "%02d:%02d:%02d;%02d", tc.hours, tc.minutes, tc.seconds, tc.frames)
    }
    
    public static func seconds(frameNumber: Int) -> Double {
        return Double(frameNumber) * 1001 / 30000
    }
}