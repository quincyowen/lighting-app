import Foundation

public struct VolunteerFilter: Equatable {
    public var enabled: Bool
    public var pages: Set<Int>
    public var frames: Set<String>
    public var fixtures: Set<String>
    public init(enabled: Bool, pages: Set<Int> = [], frames: Set<String> = [], fixtures: Set<String> = []) {
        self.enabled = enabled; self.pages = pages; self.frames = frames; self.fixtures = fixtures
    }
    public func canUsePage(_ page: Int) -> Bool {
        if !enabled { return true }
        if pages.isEmpty { return true }
        return pages.contains(page)
    }
    public func canUseButton(page: Int, frame: String?) -> Bool {
        if !canUsePage(page) { return false }
        if !enabled { return true }
        if frames.isEmpty { return true }
        if frame == nil { return false }
        return frames.contains(frame!)
    }
    public func canTouchFixture(_ id: String) -> Bool {
        if !enabled { return true }
        if fixtures.isEmpty { return true }
        return fixtures.contains(id)
    }
    public func visiblePages(_ all: [Int]) -> [Int] {
        return all.filter { canUsePage($0) }
    }
}