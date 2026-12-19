import SwiftUI
import MusicKit

/// 杜比全景声徽标
struct AtmosBadge: View {
    var body: some View {
        HStack(spacing: 3) {
            Image(systemName: "waveform")
                .font(.system(size: 9, weight: .bold))
            Text("Dolby Atmos")
                .font(.system(size: 10, weight: .semibold))
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 2)
        .background(Color.accentColor.opacity(0.15))
        .foregroundStyle(Color.accentColor)
        .clipShape(Capsule())
    }
}

struct SmallBadge: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.system(size: 10, weight: .medium))
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(Color.secondary.opacity(0.15))
            .foregroundStyle(.secondary)
            .clipShape(Capsule())
    }
}

/// 通过 URL 显示的方形封面
struct RemoteArtwork: View {
    let url: URL?
    var size: CGFloat
    var corner: CGFloat = 10

    var body: some View {
        Group {
            if let url = url {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image.resizable().scaledToFill()
                    case .failure:
                        placeholder
                    default:
                        ZStack {
                            placeholder
                            ProgressView()
                        }
                    }
                }
            } else {
                placeholder
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: corner, style: .continuous))
    }

    private var placeholder: some View {
        RoundedRectangle(cornerRadius: corner, style: .continuous)
            .fill(Color.secondary.opacity(0.15))
            .frame(width: size, height: size)
            .overlay(
                Image(systemName: "music.note")
                    .font(.title3)
                    .foregroundStyle(.secondary)
            )
    }
}

/// 用 MusicKit Artwork 显示的封面
struct ArtworkView: View {
    let artwork: Artwork?
    var size: CGFloat

    var body: some View {
        RemoteArtwork(url: artwork?.url(width: 600, height: 600), size: size)
    }
}

/// 歌曲行
struct SongRow: View {
    let song: Song
    var isCurrent: Bool = false
    var onPlay: () -> Void

    var body: some View {
        Button(action: onPlay) {
            HStack(spacing: 12) {
                ArtworkView(artwork: song.artwork, size: 54)
                VStack(alignment: .leading, spacing: 3) {
                    Text(song.title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                    Text(song.artistName)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                    HStack(spacing: 6) {
                        if song.hasDolbyAtmos { AtmosBadge() }
                        if song.hasHiResLossless {
                            SmallBadge(text: "高解析无损")
                        } else if song.hasLossless {
                            SmallBadge(text: "无损")
                        }
                        if let d = song.duration {
                            Text(formatTime(d))
                                .font(.caption2)
                                .foregroundStyle(.tertiary)
                        }
                    }
                }
                Spacer(minLength: 0)
                if isCurrent {
                    Image(systemName: "waveform")
                        .foregroundStyle(Color.accentColor)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// 专辑行
struct AlbumRow: View {
    let album: Album

    var body: some View {
        HStack(spacing: 12) {
            ArtworkView(artwork: album.artwork, size: 54)
            VStack(alignment: .leading, spacing: 3) {
                Text(album.title)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(1)
                Text(album.artistName)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                HStack(spacing: 6) {
                    if album.hasDolbyAtmos { AtmosBadge() }
                    Text("\(album.trackCount) 首")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }
            }
            Spacer(minLength: 0)
        }
    }
}

/// 专辑详情里的曲目行
struct TrackRow: View {
    let index: Int
    let track: Track
    var onPlay: () -> Void

    var body: some View {
        Button(action: onPlay) {
            HStack(spacing: 12) {
                Text("\(index)")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
                    .frame(width: 22, alignment: .trailing)
                VStack(alignment: .leading, spacing: 2) {
                    Text(track.title)
                        .font(.subheadline)
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                    HStack(spacing: 6) {
                        if let song = track.asSong, song.hasDolbyAtmos { AtmosBadge() }
                        if let d = track.duration {
                            Text(formatTime(d))
                                .font(.caption2)
                                .foregroundStyle(.tertiary)
                        }
                    }
                }
                Spacer(minLength: 0)
                Image(systemName: "play.fill")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}