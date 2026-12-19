import SwiftUI
import MusicKit

struct DiscoverView: View {
    @EnvironmentObject private var model: AppModel
    @EnvironmentObject private var player: PlayerController
    @State private var onlyAtmos = true

    private var visibleSongs: [Song] {
        onlyAtmos ? model.chartSongs.filter { $0.hasDolbyAtmos } : model.chartSongs
    }

    private var visibleAlbums: [Album] {
        onlyAtmos ? model.chartAlbums.filter { $0.hasDolbyAtmos } : model.chartAlbums
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Toggle("只看杜比全景声", isOn: $onlyAtmos)
                }

                if !model.isAuthorized {
                    Section {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("需要授权访问 Apple Music")
                                .font(.subheadline.weight(.semibold))
                            Text("首次使用需要允许访问媒体与 Apple Music。")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Button("去授权") {
                                Task { await model.requestAuthorization() }
                            }
                            .buttonStyle(.borderedProminent)
                        }
                    }
                } else if !model.canPlayCatalogContent {
                    Section {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("需要 Apple Music 订阅")
                                .font(.subheadline.weight(.semibold))
                            Text("当前账号没有检测到有效的 Apple Music 订阅，只能浏览，无法播放完整曲目。")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Button("重新检测订阅状态") {
                                Task { await model.refreshSubscription() }
                            }
                        }
                    }
                }

                if model.isLoadingCharts && model.chartSongs.isEmpty {
                    Section {
                        HStack(spacing: 10) {
                            ProgressView()
                            Text("正在加载热门内容…")
                                .foregroundStyle(.secondary)
                        }
                    }
                } else {
                    Section("热门歌曲") {
                        if visibleSongs.isEmpty {
                            Text(model.chartSongs.isEmpty ? "暂无数据" : "热门歌曲里没有杜比全景声版本，试试关掉“只看杜比全景声”")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        } else {
                            ForEach(visibleSongs) { song in
                                SongRow(song: song, isCurrent: player.currentTitle == song.title) {
                                    Task { await player.play(songs: visibleSongs, startingAt: song) }
                                }
                            }
                        }
                    }

                    Section("热门专辑") {
                        if visibleAlbums.isEmpty {
                            Text(model.chartAlbums.isEmpty ? "暂无数据" : "热门专辑里没有杜比全景声版本，试试关掉“只看杜比全景声”")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        } else {
                            ForEach(visibleAlbums) { album in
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

                if let err = player.playError {
                    Section {
                        Text(err)
                            .font(.caption)
                            .foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle("全景新声 17")
            .refreshable {
                await model.refreshSubscription()
                await model.loadCharts()
            }
        }
    }
}