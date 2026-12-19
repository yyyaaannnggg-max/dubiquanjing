import SwiftUI
import Combine
import MusicKit

struct NowPlayingView: View {
    @EnvironmentObject private var player: PlayerController
    private let timer = Timer.publish(every: 0.5, on: .main, in: .common).autoconnect()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    if player.hasCurrent {
                        RemoteArtwork(url: player.currentArtworkURL, size: 300, corner: 18)
                            .shadow(color: .black.opacity(0.18), radius: 16, y: 8)

                        VStack(spacing: 6) {
                            Text(player.currentTitle)
                                .font(.title3.weight(.semibold))
                                .multilineTextAlignment(.center)
                                .lineLimit(2)
                            Text(player.currentArtist)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                            if !player.currentAlbumTitle.isEmpty {
                                Text(player.currentAlbumTitle)
                                    .font(.caption)
                                    .foregroundStyle(.tertiary)
                                    .lineLimit(1)
                            }
                            HStack(spacing: 6) {
                                if player.currentIsDolbyAtmos { AtmosBadge() }
                                if player.currentIsLossless { SmallBadge(text: "无损") }
                            }
                        }

                        VStack(spacing: 4) {
                            ProgressView(value: player.progress)
                            HStack {
                                Text(formatTime(player.playbackTime))
                                Spacer()
                                Text(player.duration > 0 ? "-\(formatTime(player.duration - player.playbackTime))" : "--:--")
                            }
                            .font(.caption2.monospacedDigit())
                            .foregroundStyle(.secondary)
                        }

                        HStack(spacing: 44) {
                            Button {
                                Task { await player.skipPrevious() }
                            } label: {
                                Image(systemName: "backward.fill")
                                    .font(.title)
                            }
                            Button {
                                Task { await player.togglePlayPause() }
                            } label: {
                                Image(systemName: player.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                                    .font(.system(size: 64))
                            }
                            Button {
                                Task { await player.skipNext() }
                            } label: {
                                Image(systemName: "forward.fill")
                                    .font(.title)
                            }
                        }
                        .buttonStyle(.plain)
                        .padding(.top, 4)

                        if let err = player.playError {
                            Text(err)
                                .font(.caption)
                                .foregroundStyle(.red)
                        }

                        Text("播放由系统 MusicKit 负责。若“设置 → 音乐 → 杜比全景声”为自动或始终开启，且耳机/扬声器支持空间音频，全景声曲目会自动以 Dolby Atmos 输出。")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.top, 6)
                    } else {
                        ContentUnavailableView(
                            "暂无正在播放",
                            systemImage: "music.note",
                            description: Text("到“发现”或“搜索”里点一首歌开始播放")
                        )
                        .padding(.top, 80)
                    }
                }
                .padding(20)
            }
            .navigationTitle("正在播放")
            .onReceive(timer) { _ in
                player.refresh()
            }
        }
    }
}