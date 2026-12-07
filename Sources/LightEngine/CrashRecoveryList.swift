import Foundation

public struct AutosaveFile: Equatable {
    public var path: String
    public var modified: Double
    public var bytes: Int
    public init(path: String, modified: Double, bytes: Int) {
        self.path = path
        self.modified = modified
        self.bytes = bytes
    }
}

public enum CrashRecoveryList {
    public static func offers(autosaves: [AutosaveFile], savedShowModified: Double?, cleanExit: Bool, now: Double, maxAgeDays: Double) -> [AutosaveFile] {
        if cleanExit {
            return []
        }

        let maxAgeSeconds = maxAgeDays * 86400
        var valid = autosaves.filter { file in
            file.bytes > 0 && now - file.modified <= maxAgeSeconds && (savedShowModified == nil || file.modified > savedShowModified! + 1)
        }
        
        valid.sort { file1, file2 in
            if file1.modified != file2.modified {
                return file1.modified > file2.modified // newest first
            } else {
                return file1.path < file2.path // path ascending
            }
        }
        
        return Array(valid.prefix(5))
    }
}