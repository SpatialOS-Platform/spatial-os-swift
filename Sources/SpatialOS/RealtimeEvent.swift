import Foundation

/// Realtime events from WebSocket connection
public enum RealtimeEvent {
    case connected(spaceId: String)
    case disconnected
    case error(String)
    case anchorCreated(Anchor)
    case anchorUpdated(Anchor)
    case anchorDeleted(String)
    case userJoined(String)
    case userLeft(String)
    case positionUpdate(userId: String, position: SIMD3<Float>)
}

/// Extension for event type checking
extension RealtimeEvent {
    public var isConnectionEvent: Bool {
        switch self {
        case .connected, .disconnected, .error:
            return true
        default:
            return false
        }
    }
    
    public var isAnchorEvent: Bool {
        switch self {
        case .anchorCreated, .anchorUpdated, .anchorDeleted:
            return true
        default:
            return false
        }
    }
    
    public var isUserEvent: Bool {
        switch self {
        case .userJoined, .userLeft, .positionUpdate:
            return true
        default:
            return false
        }
    }
}
