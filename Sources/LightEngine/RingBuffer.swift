import Foundation

public struct RingBuffer<Element> {
    private var buffer: [Element]
    public let capacity: Int

    public init(capacity: Int) {
        self.capacity = max(1, capacity)
        self.buffer = []
    }

    public var elements: [Element] {
        return buffer
    }

    public var count: Int {
        return buffer.count
    }

    public var isFull: Bool {
        return count == capacity
    }

    public var last: Element? {
        return buffer.last
    }

    public mutating func append(_ element: Element) {
        if isFull {
            buffer.removeFirst()
        }
        buffer.append(element)
    }

    public mutating func removeAll() {
        buffer.removeAll()
    }
}
