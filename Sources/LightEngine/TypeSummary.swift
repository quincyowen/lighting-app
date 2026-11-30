import Foundation

public enum TypeSummary {
    public static func summary(_ types: [String]) -> String {
        if types.isEmpty {
            return "No fixtures"
        }
        
        let typeCounts = Dictionary(types.map { ($0, 1) }, uniquingKeysWith: +)
            .sorted { (a, b) -> Bool in
                if a.value == b.value {
                    return a.key < b.key
                }
                return a.value > b.value
            }
        
        let summary = typeCounts.map { "\(String($0.value)) × \($0.key)" }.joined(separator: ", ")
        
        return summary
    }
}
