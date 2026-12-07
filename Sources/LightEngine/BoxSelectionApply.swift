import Foundation

public enum SelectionMode: Equatable {
    case replace
    case add
    case toggle
    case subtract
}

public enum BoxSelectionApply {
    public static func apply(ids: [String], screen: [ScreenPos?], x0: Double, y0: Double, x1: Double, y1: Double, current: [String], mode: SelectionMode) -> [String] {
        let indices = BoxSelect3D.select(screen: screen, x0: x0, y0: y0, x1: x1, y1: y1)
        var hits: [String] = []
        var seen = Set<String>()
        
        for index in indices {
            if index >= ids.count { continue }
            let id = ids[index]
            if seen.contains(id) { continue }
            seen.insert(id)
            hits.append(id)
        }
        
        switch mode {
        case .replace:
            return hits
        case .add:
            var result = current
            for hit in hits {
                if !result.contains(hit) {
                    result.append(hit)
                }
            }
            return result
        case .subtract:
            return current.filter { !hits.contains($0) }
        case .toggle:
            var result = current.filter { !hits.contains($0) }
            for hit in hits {
                if !current.contains(hit) {
                    result.append(hit)
                }
            }
            return result
        }
    }
}