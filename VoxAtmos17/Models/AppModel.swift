import Foundation
import MusicKit

@MainActor
final class AppModel: ObservableObject {
    @Published var authStatus: MusicAuthorization.Status = MusicAuthorization.currentStatus
    @Published var subscription: MusicSubscription?
    @Published var isLoadingCharts = false
    @Published var isSearching = false
    @Published var chartSongs: [Song] = []
    @Published var chartAlbums: [Album] = []
    @Published var searchSongs: [Song] = []
    @Published var searchAlbums: [Album] = []
    @Published var lastError: String?
    @Published var hasLoadedCharts = false

    var isAuthorized: Bool { authStatus == .authorized }
    var canPlayCatalogContent: Bool { subscription?.canPlayCatalogContent ?? false }

    func bootstrap() async {
        if authStatus == .notDetermined {
            authStatus = await MusicAuthorization.request()
        }
        await refreshSubscription()
        if isAuthorized && !hasLoadedCharts {
            await loadCharts()
        }
    }

    func requestAuthorization() async {
        authStatus = await MusicAuthorization.request()
        await refreshSubscription()
        if isAuthorized && !hasLoadedCharts {
            await loadCharts()
        }
    }

    func refreshSubscription() async {
        do {
            subscription = try await MusicSubscription.current
        } catch {
            subscription = nil
        }
    }

    func loadCharts() async {
        guard isAuthorized else { return }
        isLoadingCharts = true
        lastError = nil
        do {
            var request = MusicCatalogChartsRequest(types: [Song.self, Album.self])
            request.limit = 25
            let response = try await request.response()
            chartSongs = response.songCharts.flatMap { Array($0.items) }
            chartAlbums = response.albumCharts.flatMap { Array($0.items) }
            hasLoadedCharts = true
        } catch {
            lastError = "加载热门内容失败：\(error.localizedDescription)"
        }
        isLoadingCharts = false
    }

    func search(term: String) async {
        let keyword = term.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !keyword.isEmpty else {
            searchSongs = []
            searchAlbums = []
            return
        }
        guard isAuthorized else {
            lastError = "尚未授权访问 Apple Music"
            return
        }
        isSearching = true
        lastError = nil
        do {
            var request = MusicCatalogSearchRequest(term: keyword, types: [Song.self, Album.self])
            request.limit = 25
            let response = try await request.response()
            searchSongs = Array(response.songs)
            searchAlbums = Array(response.albums)
        } catch {
            lastError = "搜索失败：\(error.localizedDescription)"
        }
        isSearching = false
    }

    /// 拉取专辑的完整曲目列表
    func loadDetailedAlbum(_ album: Album) async -> Album {
        do {
            return try await album.with([.tracks])
        } catch {
            return album
        }
    }
}