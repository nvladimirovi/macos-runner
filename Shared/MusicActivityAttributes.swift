import Foundation
#if canImport(ActivityKit)
import ActivityKit

/// Shared ActivityAttributes contract matching `SideStoreShared.MusicActivityAttributes`
/// in the main iOS container app (`ios-sidestore-starter`).
///
/// IMPORTANT: Keep the Swift module name (`SideStoreShared`), struct name, and Codable
/// field names/types identical between this repository and the main app so ActivityKit
/// seamlessly binds the Lock Screen / Dynamic Island Live Activity across processes.
@available(iOS 16.1, *)
public struct MusicActivityAttributes: ActivityAttributes, Sendable {
    public struct ContentState: Codable, Hashable, Sendable {
        public var title: String
        public var artist: String
        public var album: String
        public var source: String
        public var queueSummary: String
        public var isPlaying: Bool
        public var elapsedSeconds: Double
        public var durationSeconds: Double
        public var startedAt: Date
        public var endsAt: Date
        public var accentHex: String
        /// Compact JPEG thumbnail (<= 2.2 KB) so ActivityKit's 4 KB ContentState limit is never exceeded.
        public var artworkData: Data?

        public init(
            title: String,
            artist: String,
            album: String = "",
            source: String = "Local",
            queueSummary: String = "",
            isPlaying: Bool,
            elapsedSeconds: Double,
            durationSeconds: Double,
            startedAt: Date? = nil,
            endsAt: Date? = nil,
            accentHex: String = "#FA243C",
            artworkData: Data? = nil
        ) {
            let safeDur = max(1, durationSeconds)
            let safeElapsed = min(max(0, elapsedSeconds), safeDur)
            let now = Date()
            self.title = title
            self.artist = artist
            self.album = album
            self.source = source
            self.queueSummary = queueSummary
            self.isPlaying = isPlaying
            self.elapsedSeconds = safeElapsed
            self.durationSeconds = safeDur
            self.startedAt = startedAt ?? now.addingTimeInterval(-safeElapsed)
            self.endsAt = endsAt ?? now.addingTimeInterval(max(1, safeDur - safeElapsed))
            self.accentHex = accentHex
            self.artworkData = artworkData
        }

        public var progress: Double {
            guard durationSeconds > 0 else { return 0 }
            return min(max(elapsedSeconds / durationSeconds, 0), 1)
        }

        public var remainingSeconds: Double {
            max(0, durationSeconds - elapsedSeconds)
        }
    }

    public var moduleId: String
    public var appName: String

    public init(moduleId: String, appName: String = "Music") {
        self.moduleId = moduleId
        self.appName = appName
    }
}
#endif
