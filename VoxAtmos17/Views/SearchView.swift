import SwiftUI
import MusicKit

struct SearchView: View {
    @EnvironmentObject private var model: AppModel
    @EnvironmentObject private var player: PlayerController
    @State private var query = ""
    @State private var onlyAtmos = false
    @State private var searchTask: Task<Void, Never>?

    private var songs: [Song] {
        onlyAtmos ? model.searchSongs.filter { $0.hasDolbyAtmos } : model.searchSongs
    }

    private var albums: [Album] {
        onlyAtmos ? model.searchAlbums.filter { $0.hasDolbyAtmos } : model.searchAlbums
    }

    private var hasSearched: Bool {
        !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Toggle("只看杜比全景声", isOn: $onlyAtmos)
                }

                if model.isSearching {
                    Section {
                        HStack(spacing: 10) {
                            ProgressView()
                            Text("正在搜索…")
                                .foregroundStyle(.secondary)
                        }
                    }
                } else if !hasSearched {
                    Section {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("搜索 Apple Music 曲库")
                                .font(.subheadline.weight(.semibold))
                            Text("输入歌名、专辑或艺人名，比如“周杰伦”“Dolby Atmos”“Taylor Swift”。打开“只看杜比全景声”后只会留下带 Dolby Atmos 标记的条目。")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                } else {
                    Section("歌曲（\(songs.count)）") {
                        if songs.isEmpty {
                            Text(onlyAtmos ? "没有找到带杜比全景声的歌曲" : "没有找到歌曲")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        } else {
                            ForEach(songs) { song in
                                SongRow(song: song, isCurrent: player.currentTitle == song.title) {
                                    Task { await player.play(songs: songs, startingAt: song) }
                                }
                            }
                        }
                    }

                    Section("专辑（\(albums.count)）") {
                        if albums.isEmpty {
                            Text(onlyAtmos ? "没有找到带杜比全景声的专辑" : "没有找到专辑")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        } else {
                            ForEach(albums) { album in
                                NavigationLink {
                                    AlbumDetailView(album: album)
                                } label: {
                                    AlbumRow(album: album)
                                }
                            }
                        }
                    }
                }

                if let err = model.lastError {
                    Section {
                        Text(err)
                            .font(.caption)
                            .foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle("搜索")
            .searchable(text: $query, prompt: "搜索歌曲、专辑")
            .onSubmit(of: .search) {
                searchTask?.cancel()
                Task { await model.search(term: query) }
            }
            .onChange(of: query) { _, newValue in
                searchTask?.cancel()
                let keyword = newValue
                searchTask = Task {
                    try? await Task.sleep(nanoseconds: 500_000_000)
                    guard !Task.isCancelled else { return }
                    await model.search(term: keyword)
                }
            }
        }
    }
}