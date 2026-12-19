import Foundation
import MusicKit

extension Song {
    /// 该歌曲是否提供杜比全景声（Dolby Atmos）版本
    var hasDolbyAtmos: Bool {
        (audioVariants ?? []).contains(.dolbyAtmos)
    }

    var hasLossless: Bool {
        (audioVariants ?? []).contains(.lossless)
    }

    var hasHiResLossless: Bool {
        (audioVariants ?? []).contains(.highResolutionLossless)
    }
}

extension Album {
    var hasDolbyAtmos: Bool {
        (audioVariants ?? []).contains(.dolbyAtmos)
    }

    var hasLossless: Bool {
        (audioVariants ?? []).contains(.lossless)
    }

    var hasHiResLossless: Bool {
        (audioVariants ?? []).contains(.highResolutionLossless)
    }
}

extension Track {
    /// 专辑曲目里的歌曲（过滤掉 MV）
    var asSong: Song? {
        if case .song(let song) = self { return song }
        return nil
    }
}

func formatTime(_ seconds: TimeInterval) -> String {
    let total = max(0, Int(seconds.rounded()))
    return String(format: "%d:%02d", total / 60, total % 60)
}