import SwiftUI
import SideStoreShared

/// Minimal unsigned host stub used ONLY during Xcode's macOS build so
/// `appintentsmetadataprocessor` generates `Metadata.appintents/` for the
/// `SideStoreShared` Live Activity intents (`MusicTogglePlayIntent`,
/// `MusicNextTrackIntent`, `MusicPreviousTrackIntent`).
@main
struct SideStoreStarterStubApp: App {
    var body: some Scene {
        WindowGroup {
            EmptyView()
                .task {
                    if #available(iOS 17.0, *) {
                        MusicIntentBridge.register { _ in }
                    }
                }
        }
    }
}
