import Foundation

public enum LinkStatus: String, Equatable {
    case offline, connecting, live, stale
}

public struct LinkHealth: Equatable {
    public private(set) var status: LinkStatus
    public private(set) var lastSeen: Double?
    public private(set) var dropCount: Int
    public let staleAfter: Double
    public let offlineAfter: Double
    
    public init(staleAfter: Double, offlineAfter: Double) {
        self.status = .offline
        self.lastSeen = nil
        self.dropCount = 0
        self.staleAfter = max(staleAfter, 0)
        self.offlineAfter = max(offlineAfter, staleAfter)
    }
    
    public mutating func connectStarted() {
        if status == .offline {
            status = .connecting
        }
    }
    
    public mutating func messageReceived(at time: Double) {
        lastSeen = time
        status = .live
    }
    
    public mutating func tick(at time: Double) {
        guard let lastSeen = lastSeen, status == .live || status == .stale else {
            return
        }
        
        let age = time - lastSeen
        
        if age >= offlineAfter {
            status = .offline
            dropCount += 1
        } else if age >= staleAfter {
            status = .stale
        } else {
            status = .live
        }
    }
    
    public mutating func disconnected() {
        if status != .offline {
            dropCount += 1
            status = .offline
        }
    }
}