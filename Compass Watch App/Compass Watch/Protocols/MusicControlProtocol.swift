import Foundation

/// 音楽再生制御のプロトコル
///
/// システム音楽プレイヤーの制御とナビゲーション指示時の音量調整を抽象化します。
///
/// - Requirements: 5.1, 5.2, 5.3, 5.4, 5.5
protocol MusicControlProtocol {
    /// 現在再生中の曲名
    var nowPlayingTitle: String? { get }

    /// 再生中かどうか
    var isPlaying: Bool { get }

    /// 再生を開始
    func play()

    /// 再生を一時停止
    func pause()

    /// 次の曲へスキップ
    func skipToNext()

    /// 前の曲へスキップ
    func skipToPrevious()

    /// ナビゲーション指示時に音量を一時的に下げる
    ///
    /// - Parameter duration: 音量を下げる時間（秒）
    func duckAudioForNavigationInstruction(duration: TimeInterval)
}
