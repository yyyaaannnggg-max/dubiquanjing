import Foundation
import MusicKit

@MainActor
final class PlayerController: ObservableObject {
    private let player = ApplicationMusicPlayer.shared

    @Published var playbackStatus: MusicPlayer.PlaybackStatus = .stopped
    @Published var currentTitle: String = ""
    @Published var currentArtist: String = ""
    @Published var currentAlbumTitle: String = ""
    @Published var currentArtworkURL: URL?
    @Published var currentIsDolbyAtmos: Bool = false
    @Published var currentIsLossless: Bool = false
    @Published var playbackTime: TimeInterval = 0
    @Published var duration: TimeInterval = 0
    @Published var playError: String?

    var isPlaying: Bool { playbackStatus == .playing }
    var hasCurrent: Bool { !currentTitle.isEmpty }
    var progress: Double {
        guard duration > 0 else { return 0 }
        return min(1, max(0, playbackTime / duration))
    }

    /// 播放一组歌曲（catalog 里的 Song）
    func play(songs: [Song], startingAt start: Song? = nil) async {
        guard !songs.isEmpty else { return }
        playError = nil
        do {
            player.queue = ApplicationMusicPlayer.Queue(for: songs, startingAt: start)
            try await player.play()
        } catch {
            playError = "无法播放：\(error.localizedDescription)"
        }
        refresh()
    }

    func togglePlayPause() async {
        if player.state.playbackStatus == .playing {
            player.pause()
        } else {
            do {
                try await player.play()
            } catch {
                playError = "无法继续播放：\(error.localizedDescription)"
            }
        }
        refresh()
    }

    func skipNext() async {
        do {
            try await player.skipToNextEntry()
        } catch {
            playError = "没有下一首了"
        }
        refresh()
    }

    func skipPrevious() async {
        do {
            try await player.skipToPreviousEntry()
        } catch {
            playError = "没有上一首了"
        }
        refresh()
    }

    func stop() {
        player.stop()
        refresh()
    }

    /// 轮询系统播放器状态刷新界面
    func refresh() {
        playbackStatus = player.state.playbackStatus
        playbackTime = player.playbackTime
        if let entry = player.queue.currentEntry {
            currentTitle = entry.title
            currentArtist = entry.subtitle ?? ""
            currentArtworkURL = entry.artwork?.url(width: 600, height: 600)
            if let item = entry.item, case .song(let song) = item {
                currentIsDolbyAtmos = song.hasDolbyAtmos
                currentIsLossless = song.hasLossless
                currentAlbumTitle = song.albumTitle ?? ""
                duration = song.duration ?? 0
            } else {
                currentIsDolbyAtmos = false
                currentIsLossless = false
                duration = 0
            }
        } else {
            currentTitle = ""
            currentArtist = ""
            currentAlbumTitle = ""
            currentArtworkURL = nil
            currentIsDolbyAtmos = false
            currentIsLossless = false
            duration = 0
        }
    }
}