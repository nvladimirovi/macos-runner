# SideStoreMusicWidget — macOS Runner Builder

Standalone public builder repository that compiles **only** the iOS `SideStoreMusicWidget.appex` (WidgetKit + ActivityKit Lock Screen & Dynamic Island Live Activity music player) using Xcode on GitHub's free `macos-latest` runner.

## Why This Repo Exists

`xtool` on Linux can compile the main SwiftUI iOS app, but WidgetKit / ActivityKit `.appex` extensions require Xcode's native extension build pipeline (`ExtensionFoundation` / `WidgetKit` metadata and linkage). This lightweight public repo compiles only the self-contained `.appex` module (statically linking `SideStoreShared` so there is zero external `.framework` dependency) and publishes it as a downloadable zip.

## Output

Every push to `main` (or manual **Run workflow** dispatch) produces:
- **GitHub Actions Artifact:** `SideStoreMusicWidget-appex`
- **Direct Release Download URL:**
  `https://github.com/nvladimirovi/macos-runner/releases/download/latest-widget/SideStoreMusicWidget.appex.zip`

Inject the downloaded `SideStoreMusicWidget.appex` into `Payload/SideStoreStarter.app/PlugIns/` before signing your `.ipa`.
