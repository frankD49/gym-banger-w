#if os(watchOS)
import WatchKit
#endif

import Foundation

/// Defines the haptic feedback interface so it can be mocked in tests.
public protocol HapticFeedbackProvider {
    func playHaptic(for accent: BeatAccent)
}

/// Maps beat accents to watchOS haptic feedback types.
public final class HapticManager: HapticFeedbackProvider {
    public init() {}

    public func playHaptic(for accent: BeatAccent) {
        #if os(watchOS)
        switch accent {
        case .silent:
            break
        case .weak:
            WKInterfaceDevice.current().play(.click)
        case .medium:
            WKInterfaceDevice.current().play(.directionUp)
        case .strong:
            WKInterfaceDevice.current().play(.notification)
        }
        #endif
    }

    /// Returns the haptic type name for a given accent (useful for logging/testing).
    public static func hapticTypeName(for accent: BeatAccent) -> String {
        switch accent {
        case .silent: return "none"
        case .weak: return "click"
        case .medium: return "directionUp"
        case .strong: return "notification"
        }
    }
}
