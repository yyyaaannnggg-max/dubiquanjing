import SwiftUI

struct RootView: View {
    var body: some View {
        TabView {
            DiscoverView()
                .tabItem {
                    Label("发现", systemImage: "sparkles")
                }
            SearchView()
                .tabItem {
                    Label("搜索", systemImage: "magnifyingglass")
                }
            NowPlayingView()
                .tabItem {
                    Label("正在播放", systemImage: "play.circle")
                }
        }
    }
}