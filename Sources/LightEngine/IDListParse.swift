import Foundation

public enum IDListParse {
    public static func parse(_ text: String, limit: Int) -> [Int]? {
        let pieces = text.components(separatedBy: ",").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        var ids = Set<Int>()
        
        for piece in pieces {
            if piece.contains("-") {
                let parts = piece.components(separatedBy: "-")
                guard parts.count == 2 else { return nil }
                
                let startStr = parts[0].trimmingCharacters(in: .whitespaces)
                let endStr = parts[1].trimmingCharacters(in: .whitespaces)
                
                guard let start = Int(startStr), start >= 1, let end = Int(endStr), end >= 1 else { return nil }
                
                let rangeStart = min(start, end)
                let rangeEnd = max(start, end)
                
                for id in rangeStart...rangeEnd {
                    ids.insert(id)
                }
            } else {
                guard let id = Int(piece), id >= 1 else { return nil }
                ids.insert(id)
            }
        }
        
        let sortedIds = Array(ids).sorted()
        return sortedIds.count <= limit ? sortedIds : nil
    }
}
