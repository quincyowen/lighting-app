import Foundation

public struct NRPNParser {
    public enum Event: Equatable {
        case nrpn(channel: Int, parameter: Int, value: Int)
        case rpn(channel: Int, parameter: Int, value: Int)
    }
    
    private var state: [Int: ChannelState] = [:]
    
    private struct ChannelState {
        var paramMSB: Int?
        var paramLSB: Int?
        var isRPN: Bool = false
        var valueMSB: Int?
    }
    
    public init() {}
    
    /// Feed every Control Change; returns an event when a data entry completes a value.
    public mutating func control(channel: Int, controller: Int, value: Int) -> Event? {
        if state[channel] == nil {
            state[channel] = ChannelState()
        }
        
        var channelState = state[channel]!
        var out: Event? = nil
        
        switch controller {
        case 99: // NRPN MSB
            channelState.paramMSB = value
            channelState.isRPN = false
            channelState.valueMSB = nil
        case 98: // NRPN LSB
            channelState.paramLSB = value
            channelState.isRPN = false
            channelState.valueMSB = nil
        case 101: // RPN MSB
            channelState.paramMSB = value
            channelState.isRPN = true
            channelState.valueMSB = nil
        case 100: // RPN LSB
            channelState.paramLSB = value
            channelState.isRPN = true
            channelState.valueMSB = nil
        case 6: // Data Entry MSB
            if let paramMSB = channelState.paramMSB, let paramLSB = channelState.paramLSB {
                channelState.valueMSB = value
                let parameter = paramMSB << 7 | paramLSB
                if channelState.isRPN {
                    out = .rpn(channel: channel, parameter: parameter, value: value << 7)
                } else {
                    out = .nrpn(channel: channel, parameter: parameter, value: value << 7)
                }
            }
        case 38: // Data Entry LSB
            if let paramMSB = channelState.paramMSB, let paramLSB = channelState.paramLSB, let valueMSB = channelState.valueMSB {
                let parameter = paramMSB << 7 | paramLSB
                let fullValue = (valueMSB << 7) | value
                if channelState.isRPN {
                    out = .rpn(channel: channel, parameter: parameter, value: fullValue)
                } else {
                    out = .nrpn(channel: channel, parameter: parameter, value: fullValue)
                }
            }
        default:
            break
        }
        
        // If we're setting a parameter, clear the valueMSB for next use
        if controller == 99 || controller == 98 || controller == 101 || controller == 100 {
            channelState.valueMSB = nil
        }
        
        // Handle RPN null (both parameters are 127)
        if let paramMSB = channelState.paramMSB, let paramLSB = channelState.paramLSB,
           paramMSB == 127 && paramLSB == 127 && channelState.isRPN {
            channelState.paramMSB = nil
            channelState.paramLSB = nil
        }
        
        state[channel] = channelState
        
        return out
    }
}