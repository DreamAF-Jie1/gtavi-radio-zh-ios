import AVFoundation
import Foundation

/// 串流游戏音频播放（解码后的单声道 PCM）
final class ChiakiAudioOutput {
    static let shared = ChiakiAudioOutput()

    private let engine = AVAudioEngine()
    private let player = AVAudioPlayerNode()
    private var format: AVAudioFormat?
    private var started = false
    var enabled = true
    var volume: Float = 1.0 {
        didSet { player.volume = volume }
    }

    private init() {}

    func start() {
        guard !started else { return }
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
        try? session.setActive(true)

        guard let fmt = AVAudioFormat(standardFormatWithSampleRate: 48_000, channels: 1) else { return }
        format = fmt
        engine.attach(player)
        engine.connect(player, to: engine.mainMixerNode, format: fmt)
        engine.mainMixerNode.outputVolume = 1.0
        do {
            try engine.start()
            player.play()
            started = true
            NSLog("[gs] audio output started")
        } catch {
            NSLog("[gs] audio output failed: %@", error.localizedDescription)
        }
    }

    func stop() {
        guard started else { return }
        player.stop()
        engine.stop()
        started = false
    }

    /// 由 C 回调驱动（48kHz 单声道 float）
    func push(_ pcm: UnsafePointer<Float>, frames: Int) {
        guard started, enabled, frames > 0, let format else { return }
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(frames)) else { return }
        buffer.frameLength = AVAudioFrameCount(frames)
        if let dst = buffer.floatChannelData?[0] {
            dst.update(from: pcm, count: frames)
        }
        player.scheduleBuffer(buffer, completionHandler: nil)
        if !player.isPlaying { player.play() }
    }
}
