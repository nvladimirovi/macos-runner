import SwiftUI
import UIKit
import WidgetKit
#if canImport(ActivityKit)
import ActivityKit
#endif
#if canImport(AppIntents)
import AppIntents
#endif
import SideStoreShared

@main
struct SideStoreMusicWidgetBundle: WidgetBundle {
    var body: some Widget {
        #if canImport(ActivityKit)
        MusicLiveActivityWidget()
        #endif
    }
}

#if canImport(ActivityKit)
@available(iOS 16.1, *)
struct MusicLiveActivityWidget: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: MusicActivityAttributes.self) { context in
            LockScreenMusicBannerView(state: context.state)
                .activityBackgroundTint(Color.black.opacity(0.88))
                .activitySystemActionForegroundColor(.white)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    LockScreenArtworkView(
                        artworkData: context.state.artworkData,
                        accentHex: context.state.accentHex,
                        size: 50
                    )
                    .padding(.leading, 4)
                }

                DynamicIslandExpandedRegion(.center) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(context.state.title)
                            .font(.headline)
                            .foregroundStyle(.white)
                            .lineLimit(1)

                        Text(context.state.artist.isEmpty ? "Music" : context.state.artist)
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.76))
                            .lineLimit(1)

                        if !context.state.queueSummary.isEmpty {
                            Text(context.state.queueSummary)
                                .font(.caption2.weight(.medium))
                                .foregroundStyle(parseHexColor(context.state.accentHex))
                                .lineLimit(1)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                DynamicIslandExpandedRegion(.trailing) {
                    LiveWaveformBadge(
                        isPlaying: context.state.isPlaying,
                        accent: parseHexColor(context.state.accentHex)
                    )
                    .padding(.trailing, 6)
                }

                DynamicIslandExpandedRegion(.bottom) {
                    VStack(spacing: 10) {
                        LiveProgressStrip(
                            state: context.state,
                            accent: parseHexColor(context.state.accentHex)
                        )
                        LockScreenTransportRow(
                            isPlaying: context.state.isPlaying,
                            accentHex: context.state.accentHex,
                            compact: true
                        )
                    }
                    .padding(.top, 4)
                }
            } compactLeading: {
                CompactWaveformGlyph(
                    isPlaying: context.state.isPlaying,
                    accent: parseHexColor(context.state.accentHex)
                )
            } compactTrailing: {
                Image(systemName: context.state.isPlaying ? "pause.fill" : "play.fill")
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(.white)
            } minimal: {
                CompactWaveformGlyph(
                    isPlaying: context.state.isPlaying,
                    accent: parseHexColor(context.state.accentHex)
                )
            }
            .keylineTint(parseHexColor(context.state.accentHex))
            .widgetURL(URL(string: "sidestorestarter://player/open"))
        }
    }
}

/// Custom Apple Music-inspired Lock Screen Live Activity player (works on all iOS 16.1+ iPhones).
/// Uses native `ProgressView(timerInterval:)` and `Text(timerInterval:)` so both the progress bar
/// and elapsed/remaining clocks tick smoothly every second on the Lock Screen without waking the app.
@available(iOS 16.1, *)
private struct LockScreenMusicBannerView: View {
    let state: MusicActivityAttributes.ContentState

    var body: some View {
        let accent = parseHexColor(state.accentHex)

        VStack(spacing: 12) {
            // Top Row: Album Artwork + Track Info + Animated Waveform Badge
            HStack(spacing: 12) {
                LockScreenArtworkView(
                    artworkData: state.artworkData,
                    accentHex: state.accentHex,
                    size: 54
                )

                VStack(alignment: .leading, spacing: 3) {
                    Text(state.title)
                        .font(.system(.headline, design: .rounded).weight(.semibold))
                        .foregroundStyle(.white)
                        .lineLimit(1)

                    Text(subtitleLine)
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.76))
                        .lineLimit(1)

                    HStack(spacing: 6) {
                        if !state.source.isEmpty {
                            Text(formattedSource(state.source))
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(accent)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(accent.opacity(0.18), in: Capsule())
                        }

                        if !state.queueSummary.isEmpty {
                            Text(state.queueSummary)
                                .font(.caption2.weight(.medium))
                                .foregroundStyle(.white.opacity(0.62))
                                .lineLimit(1)
                        }
                    }
                }

                Spacer(minLength: 4)

                LiveWaveformBadge(isPlaying: state.isPlaying, accent: accent)
            }

            // Middle Row: Live 1Hz Ticking Progress Bar + Elapsed / -Remaining Clocks
            LiveProgressStrip(state: state, accent: accent)

            // Bottom Row: Transport Controls (Prev / Play-Pause / Next)
            LockScreenTransportRow(isPlaying: state.isPlaying, accentHex: state.accentHex, compact: false)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(
            ZStack {
                LinearGradient(
                    colors: [accent.opacity(0.28), Color(white: 0.07).opacity(0.95)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                RadialGradient(
                    colors: [accent.opacity(0.20), .clear],
                    center: .topLeading,
                    startRadius: 8,
                    endRadius: 170
                )
            }
        )
        .widgetURL(URL(string: "sidestorestarter://player/open"))
    }

    private var subtitleLine: String {
        let artist = state.artist.isEmpty ? "Music" : state.artist
        if !state.album.isEmpty && state.album.caseInsensitiveCompare(artist) != .orderedSame {
            return "\(artist) · \(state.album)"
        }
        return artist
    }

    private func formattedSource(_ raw: String) -> String {
        switch raw.lowercased() {
        case "youtube": return "YouTube"
        case "apple_music": return "Apple Music"
        case "shazam": return "Shazam"
        default: return raw.replacingOccurrences(of: "_", with: " ").capitalized
        }
    }
}

@available(iOS 16.1, *)
private struct LiveProgressStrip: View {
    let state: MusicActivityAttributes.ContentState
    let accent: Color

    var body: some View {
        let showsHours = state.durationSeconds >= 3600

        VStack(spacing: 5) {
            if state.isPlaying && state.endsAt > state.startedAt {
                ProgressView(
                    timerInterval: state.startedAt...state.endsAt,
                    countsDown: false,
                    label: { EmptyView() },
                    currentValueLabel: { EmptyView() }
                )
                .tint(accent)

                HStack {
                    Text(
                        timerInterval: state.startedAt...state.endsAt,
                        countsDown: false,
                        showsHours: showsHours
                    )
                    .monospacedDigit()

                    Spacer()

                    HStack(spacing: 0) {
                        Text("-")
                        Text(
                            timerInterval: state.startedAt...state.endsAt,
                            countsDown: true,
                            showsHours: showsHours
                        )
                    }
                    .monospacedDigit()
                }
                .font(.caption2.weight(.medium))
                .foregroundStyle(.white.opacity(0.68))
            } else {
                ProgressView(value: state.progress, total: 1.0)
                    .tint(accent.opacity(0.78))

                HStack {
                    Text(formatDuration(state.elapsedSeconds))
                    Spacer()
                    Text("-\(formatDuration(state.remainingSeconds))")
                }
                .font(.caption2.weight(.medium).monospacedDigit())
                .foregroundStyle(.white.opacity(0.62))
            }
        }
    }

    private func formatDuration(_ sec: Double) -> String {
        let total = max(0, Int(sec.rounded()))
        let h = total / 3600
        let m = (total % 3600) / 60
        let s = total % 60
        if h > 0 {
            return String(format: "%d:%02d:%02d", h, m, s)
        }
        return String(format: "%d:%02d", m, s)
    }
}

private struct LockScreenArtworkView: View {
    let artworkData: Data?
    let accentHex: String
    let size: CGFloat

    var body: some View {
        let accent = parseHexColor(accentHex)
        Group {
            if let data = artworkData, let uiImage = UIImage(data: data) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
            } else {
                ZStack {
                    LinearGradient(
                        colors: [accent, accent.opacity(0.45)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    Image(systemName: "music.note")
                        .font(.system(size: size * 0.42, weight: .semibold))
                        .foregroundStyle(.white)
                }
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(Color.white.opacity(0.18), lineWidth: 0.6)
        )
        .shadow(color: accent.opacity(0.35), radius: 8, x: 0, y: 3)
    }
}

private struct LockScreenTransportRow: View {
    let isPlaying: Bool
    let accentHex: String
    let compact: Bool

    var body: some View {
        let accent = parseHexColor(accentHex)
        let spacing: CGFloat = compact ? 28 : 40

        HStack(spacing: spacing) {
            #if canImport(AppIntents)
            if #available(iOS 17.0, *) {
                Button(intent: MusicPreviousTrackIntent()) {
                    prevIcon
                }
                .buttonStyle(.plain)

                Button(intent: MusicTogglePlayIntent()) {
                    toggleIcon(accent: accent)
                }
                .buttonStyle(.plain)

                Button(intent: MusicNextTrackIntent()) {
                    nextIcon
                }
                .buttonStyle(.plain)
            } else {
                legacyLinkRow(accent: accent)
            }
            #else
            legacyLinkRow(accent: accent)
            #endif
        }
    }

    private var prevIcon: some View {
        Image(systemName: "backward.fill")
            .font(.system(size: compact ? 17 : 20, weight: .semibold))
            .foregroundStyle(.white.opacity(0.92))
            .frame(width: compact ? 38 : 46, height: compact ? 30 : 36)
            .contentShape(Rectangle())
    }

    private func toggleIcon(accent: Color) -> some View {
        Image(systemName: isPlaying ? "pause.fill" : "play.fill")
            .font(.system(size: compact ? 20 : 24, weight: .bold))
            .foregroundStyle(.white)
            .frame(width: compact ? 48 : 58, height: compact ? 32 : 38)
            .background(
                Capsule()
                    .fill(accent.opacity(0.36))
                    .overlay(
                        Capsule()
                            .strokeBorder(accent.opacity(0.55), lineWidth: 0.8)
                    )
            )
            .contentShape(Capsule())
    }

    private var nextIcon: some View {
        Image(systemName: "forward.fill")
            .font(.system(size: compact ? 17 : 20, weight: .semibold))
            .foregroundStyle(.white.opacity(0.92))
            .frame(width: compact ? 38 : 46, height: compact ? 30 : 36)
            .contentShape(Rectangle())
    }

    @ViewBuilder
    private func legacyLinkRow(accent: Color) -> some View {
        Link(destination: URL(string: "sidestorestarter://player/prev")!) {
            prevIcon
        }
        Link(destination: URL(string: "sidestorestarter://player/toggle")!) {
            toggleIcon(accent: accent)
        }
        Link(destination: URL(string: "sidestorestarter://player/next")!) {
            nextIcon
        }
    }
}

private struct LiveWaveformBadge: View {
    let isPlaying: Bool
    let accent: Color

    var body: some View {
        if #available(iOS 17.0, *) {
            Image(systemName: "waveform")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(isPlaying ? accent : Color.white.opacity(0.45))
                .symbolEffect(.variableColor.iterative.reversing, isActive: isPlaying)
                .frame(width: 28, height: 22)
        } else {
            let heights: [CGFloat] = isPlaying ? [0.45, 1.0, 0.65, 0.9] : [0.22, 0.28, 0.22, 0.25]
            HStack(alignment: .bottom, spacing: 2.5) {
                ForEach(0..<heights.count, id: \.self) { idx in
                    Capsule()
                        .fill(isPlaying ? accent : Color.white.opacity(0.4))
                        .frame(width: 3)
                        .scaleEffect(y: heights[idx], anchor: .bottom)
                }
            }
            .frame(width: 24, height: 18)
        }
    }
}

private struct CompactWaveformGlyph: View {
    let isPlaying: Bool
    let accent: Color

    var body: some View {
        if #available(iOS 17.0, *) {
            Image(systemName: isPlaying ? "waveform" : "music.note")
                .font(.caption.weight(.semibold))
                .foregroundStyle(accent)
                .symbolEffect(.variableColor.iterative.reversing, isActive: isPlaying)
        } else {
            Image(systemName: isPlaying ? "waveform" : "music.note")
                .font(.caption.weight(.semibold))
                .foregroundStyle(accent)
        }
    }
}

private func parseHexColor(_ raw: String) -> Color {
    let hex = raw.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: "#", with: "")
    guard hex.count == 6, let val = UInt64(hex, radix: 16) else {
        return Color(red: 0.98, green: 0.14, blue: 0.24)
    }
    return Color(
        red: Double((val >> 16) & 0xFF) / 255.0,
        green: Double((val >> 8) & 0xFF) / 255.0,
        blue: Double(val & 0xFF) / 255.0
    )
}
#endif
