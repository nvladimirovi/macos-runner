import Foundation
#if canImport(AppIntents)
import AppIntents
#endif

public enum MusicTransportCommand: String, Sendable {
    case toggle
    case next
    case previous
}

/// Bridge allowing `SideStoreShared` AppIntents (invoked in-process by iOS 17+ Live Activity
/// buttons) to dispatch playback commands to the main app's audio engine without coupling
/// the public widget repo to any private app code.
@MainActor
public enum MusicIntentBridge {
    public static var handler: ((MusicTransportCommand) -> Void)?

    #if canImport(AppIntents)
    @available(iOS 17.0, *)
    private static var retainedIntentTypes: [any AppIntent.Type] = []

    /// Call once on app launch. Retains the intent metatypes so SwiftPM / ld never dead-strips
    /// them from the main app binary when building with xtool on Linux.
    @available(iOS 17.0, *)
    public static func register(handler: @escaping (MusicTransportCommand) -> Void) {
        self.handler = handler
        self.retainedIntentTypes = [
            MusicTogglePlayIntent.self,
            MusicNextTrackIntent.self,
            MusicPreviousTrackIntent.self
        ]
    }
    #endif
}

#if canImport(AppIntents)
@available(iOS 17.0, *)
public struct MusicTogglePlayIntent: LiveActivityIntent, AudioPlaybackIntent {
    public static var title: LocalizedStringResource = "Play or Pause Music"
    public static var openAppWhenRun: Bool = false
    public static var isDiscoverable: Bool = false

    public init() {}

    public func perform() async throws -> some IntentResult {
        await MainActor.run {
            MusicIntentBridge.handler?(.toggle)
        }
        return .result()
    }
}

@available(iOS 17.0, *)
public struct MusicNextTrackIntent: LiveActivityIntent, AudioPlaybackIntent {
    public static var title: LocalizedStringResource = "Next Track"
    public static var openAppWhenRun: Bool = false
    public static var isDiscoverable: Bool = false

    public init() {}

    public func perform() async throws -> some IntentResult {
        await MainActor.run {
            MusicIntentBridge.handler?(.next)
        }
        return .result()
    }
}

@available(iOS 17.0, *)
public struct MusicPreviousTrackIntent: LiveActivityIntent, AudioPlaybackIntent {
    public static var title: LocalizedStringResource = "Previous Track"
    public static var openAppWhenRun: Bool = false
    public static var isDiscoverable: Bool = false

    public init() {}

    public func perform() async throws -> some IntentResult {
        await MainActor.run {
            MusicIntentBridge.handler?(.previous)
        }
        return .result()
    }
}
#endif
