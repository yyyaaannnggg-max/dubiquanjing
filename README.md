# 全景新声17（iOS 17 原创重写版）

这是为 iOS 17.0 重新写的独立 App（不是原「全景新声」IPA 的修改版），只保留核心流程：

**Apple Music 曲库 → 搜索/热门榜单 → 筛选带 Dolby Atmos 标记的歌曲与专辑 → 用系统 MusicKit 播放。**

- 显示名：全景新声17
- Bundle ID：com.example.voxatmos17
- 最低系统：iOS 17.0
- 功能：发现（热门歌曲/专辑，默认只看杜比全景声）、搜索（歌曲/专辑，可只看杜比全景声）、专辑详情（曲目列表、播放全部、单曲播放）、正在播放（封面/进度/上一首/下一首/暂停）。

---

## 一、上传到 GitHub 并云端编译（全免费，不需要 Mac）

1. 注册/登录 GitHub（github.com）。点右上角 **+ → New repository**，仓库名填 `voxatmos17`，必须选择 **Public**，点 **Create repository**。
2. 在新仓库页面，点 **uploading an existing file**（或 **Add file → Upload files**）。
3. 把本压缩包解压后得到的 `VoxAtmos17-iOS17` 文件夹里的**全部内容**（`VoxAtmos17.xcodeproj`、`VoxAtmos17` 文件夹、`README.md`、`workflow-build.yml`）一起拖进页面里的上传框。**必须保持文件夹结构**（`VoxAtmos17.xcodeproj` 和 `VoxAtmos17` 要并列在同一层）。拖完后点绿色 **Commit changes**。
4. 检查构建配置文件是否已经上传：在仓库文件列表里看有没有 `.github/workflows/build.yml`。
   - **如果有**，跳过这一步。
   - **如果没有**（浏览器上传常常会漏掉隐藏文件夹）：点 **Add file → Create new file**，在文件名输入框里输入：
     `.github/workflows/build.yml`（输入斜杠会自动建文件夹），然后把仓库里 `workflow-build.yml` 的全部内容复制粘贴进去，点 **Commit changes**。
5. 点仓库顶部 **Actions** 标签。如果提示启用工作流，点启用。左侧点 **Build IPA**，右侧点 **Run workflow → Run workflow**。
   （通常第 3 步提交后会自动开始跑，也可在 Actions 里直接看进度。）
6. 等 3~5 分钟，出现绿色 ✓ 表示编译成功。点开这次运行，页面底部 **Artifacts** 里下载 `VoxAtmos17-ipa`（一个 zip），解压得到 **VoxAtmos17.ipa**。
7. 安装到 iOS 17.0 手机：
   - 有 **TrollStore**：把 ipa 传到手机，在「文件」里用 TrollStore 打开安装。
   - 没有 **TrollStore**：电脑装 **Sideloadly**（或爱思助手），把 ipa 拖进去，登录自己的 Apple ID 免费签名后装到手机（免费签名 7 天后需要在电脑上重签一次）。
8. 首次打开 App：弹窗选「允许」访问媒体与 Apple Music；手机 **设置 → 音乐 → 杜比全景声** 设为「自动」或「始终开启」，并且使用支持空间音频的耳机/扬声器。
9. 如果 Actions 里是红色 ✗：点开失败的那一步，把报错日志复制或截图发给我，我来改。

---

## 二、可能遇到的问题

- **搜索/榜单加载失败（403 或未授权提示）**：MusicKit 可能要求签名证书带有 MusicKit 权限。先试 Sideloadly 用自己 Apple ID 免费重签；还不行再考虑 99 美元/年的开发者账号方案，或者告诉我具体报错。
- **播放**：只播放 Apple Music 订阅有效的完整曲目，不会下载或解密音频文件；订阅失效时只能预览或不能播放。
- **是否真的输出全景声**：由系统决定（设置里的杜比全景声开关 + 支持的设备），App 只负责筛选和把杜比全景声版本交给系统播放。
- **编译环境**：workflow 默认用 `macos-15`。如果以后这个构建机下线导致报错，把 `.github/workflows/build.yml` 第 8 行改成 `runs-on: macos-latest` 即可。

## 三、工程结构

```
VoxAtmos17-iOS17/
├── VoxAtmos17.xcodeproj/project.pbxproj   （Xcode 工程，objectVersion 77，同步文件夹）
├── VoxAtmos17/
│   ├── VoxAtmos17App.swift                （@main 入口）
│   ├── Models/AppModel.swift              （授权、订阅、榜单、搜索）
│   ├── Models/PlayerController.swift      （ApplicationMusicPlayer 封装）
│   ├── Models/MusicExtensions.swift       （audioVariants 判定杜比全景声）
│   ├── Views/RootView.swift               （TabView：发现/搜索/正在播放）
│   ├── Views/DiscoverView.swift           （热门榜单 + 只看全景声）
│   ├── Views/SearchView.swift             （搜索 + 只看全景声）
│   ├── Views/AlbumDetailView.swift        （专辑曲目详情）
│   ├── Views/NowPlayingView.swift         （正在播放）
│   ├── Views/Components.swift             （徽标、封面、列表行）
│   └── Assets.xcassets                    （App 图标、主题色）
├── .github/workflows/build.yml            （GitHub Actions 云端编译 + ad-hoc 签名 + 打包 IPA）
├── workflow-build.yml                     （workflow 的可见副本，用于在网页上手动新建）
└── README.md
```