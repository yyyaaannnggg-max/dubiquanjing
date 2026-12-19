import SwiftUI
import MusicKit

struct AlbumDetailView: View {
    let album: Album
    @EnvironmentObject private var model: AppModel
    @EnvironmentObject private var player: PlayerController
    @State private var detailedAlbum: Album?
    @State private var isLoadingTracks = false

    private var current: Album { detailedAlbum ?? album }

    private var tracks: [Track] {
        guard let collection = current.tracks else { return [] }
        return Array(collection)
    }

    private var songs: [Song] {
        tracks.compactMap { $0.asSong }
    }

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 12) {
                    HStack(alignment: .top, spacing: 14) {
                        ArtworkView(artwork: current.artwork, size: 110)
                        VStack(alignment: .leading, spacing: 6) {
                            Text(current.title)
                                .font(.headline)
                                .lineLimit(3)
                            Text(current.artistName)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                            if current.hasDolbyAtmos {
                                AtmosBadge()
                            } else {
                                Text("该专辑未标记杜比全景声")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            if current.hasHiResLossless {
                                SmallBadge(text: "高解析无损")
                            } else if current.hasLossless {
                                SmallBadge(text: "无损")
                            }
                            if let release = current.releaseDate {
                                Text("发行日期：\(release.formatted(date: .long, time: .omitted))")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Text("共 \(current.trackCount) 首")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }

                    Button {
                        Task { await player.play(songs: songs) }
                    } label: {
                        Label("播放全部", systemImage: "play.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(songs.isEmpty || !model.canPlayCatalogContent)
                }
            }

            Section("曲目（\(tracks.count)）") {
                if isLoadingTracks && tracks.isEmpty {
                    HStack(spacing: 10) {
                        ProgressView()
                        Text("正在加载曲目…")
                            .foregroundStyle(.secondary)
                    }
                } else if tracks.isEmpty {
                    Text("暂无曲目信息")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(Array(tracks.enumerated()), id: \.element.id) { index, track in
                        TrackRow(index: index + 1, track: track) {
                            Task { await player.play(songs: songs, startingAt: track.asSong) }
                        }
                    }
                }
            }

            if let err = player.playError {
                Section {
                    Text(err)
                        .font(.caption)
                        .foregroundStyle(.red)
                }
            }
        }
        .navigationTitle(current.title)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            guard detailedAlbum == nil else { return }
            isLoadingTracks = true
            detailedAlbum = await model.loadDetailedAlbum(album)
            isLoadingTracks = false
        }
    }
}