import Foundation

public enum ExecutorNumber {
    public struct Address: Equatable {
        public let page: Int
        public let executor: Int
        public init(page: Int, executor: Int) {
            self.page = page
            self.executor = executor
        }
    }
    
    public static func label(_ a: Address) -> String {
        return "\(a.page).\(a.executor)"
    }
    
    /// "2.115" → page 2, executor 115. A single number uses currentPage.
    public static func parse(_ text: String, currentPage: Int) -> Address? {
        let trimmed = text.trimmingCharacters(in: .whitespaces)
        let parts = trimmed.split(separator: ".", omittingEmptySubsequences: false)
        
        guard parts.count == 1 || parts.count == 2 else {
            return nil
        }
        
        let pagePart: Substring
        let executorPart: Substring
        
        if parts.count == 1 {
            pagePart = "\(currentPage)"
            executorPart = parts[0]
        } else {
            pagePart = parts[0]
            executorPart = parts[1]
        }
        
        guard !pagePart.isEmpty && !executorPart.isEmpty else {
            return nil
        }
        
        // Check if all characters are ASCII digits
        guard pagePart.allSatisfy(\.isASCII) && executorPart.allSatisfy(\.isASCII) else {
            return nil
        }
        
        guard let page = Int(pagePart), let executor = Int(executorPart) else {
            return nil
        }
        
        // Both must be >= 1
        guard page >= 1 && executor >= 1 else {
            return nil
        }
        
        return Address(page: page, executor: executor)
    }
    
    /// 0-based bank of size `size` that holds an executor (executor 1...size is bank 0).
    public static func bank(executor: Int, size: Int) -> Int? {
        if executor < 1 || size < 1 {
            return nil
        }
        
        return (executor - 1) / size
    }
}