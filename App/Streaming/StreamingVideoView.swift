import SwiftUI
import UIKit
import AVFoundation

/// 视频显示层（AVSampleBufferDisplayLayer）
final class StreamingVideoState: ObservableObject {
    static let shared = StreamingVideoState()
    let decoder = ChiakiVideoDecoder()
    @Published private(set) var frameCount: Int64 = 0
    @Published var active = false

    // 统计
    @Published private(set) var fps: Double = 0
    @Published private(set) var intervalMs: Double = 0
    @Published private(set) var framesLost: Int32 = 0
    @Published private(set) var rttMs: Double = 0

    private var lastFrameAt: TimeInterval = 0
    private var lastTick: TimeInterval = 0
    private var framesSinceTick = 0
    private var intervalEMA: Double = 0

    private init() {}

    func push(_ data: Data, framesLost: Int32) {
        let now = ProcessInfo.processInfo.systemUptime
        if lastFrameAt > 0 {
            let dt = (now - lastFrameAt) * 1000
            intervalEMA = intervalEMA == 0 ? dt : intervalEMA * 0.9 + dt * 0.1
        }
        lastFrameAt = now
        framesSinceTick += 1

        if framesLost > 0 {
            ChiakiStreamingClient.requestIDR()
        }
        decoder.push(data, framesLost: framesLost)

        if now - lastTick >= 0.5 {
            let elapsed = now - lastTick
            let rtt = Double(gs_chiaki_get_rtt_us()) / 1000.0
            DispatchQueue.main.async {
                self.fps = self.lastTick == 0 ? 0 : Double(self.framesSinceTick) / elapsed
                self.intervalMs = self.intervalEMA
                self.framesLost = framesLost
                self.rttMs = rtt
                self.frameCount = self.decoder.frameCount
            }
            lastTick = now
            framesSinceTick = 0
        }
    }

    func reset() {
        decoder.reset()
        DispatchQueue.main.async {
            self.frameCount = 0
            self.active = false
        }
    }
}

struct StreamingVideoView: UIViewRepresentable {
    @ObservedObject var state = StreamingVideoState.shared

    func makeUIView(context: Context) -> LayerView {
        let view = LayerView()
        view.backgroundColor = .black
        view.layer.addSublayer(state.decoder.layer)
        return view
    }

    func updateUIView(_ uiView: LayerView, context: Context) {
        uiView.setNeedsLayout()
    }

    final class LayerView: UIView {
        override func layoutSubviews() {
            super.layoutSubviews()
            CATransaction.begin()
            CATransaction.setDisableActions(true)
            StreamingVideoState.shared.decoder.layer.frame = bounds
            CATransaction.commit()
        }
    }
}


/// 串流延迟/性能面板
struct StreamStatsPanel: View {
    @ObservedObject var state = StreamingVideoState.shared

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("延迟面板").font(.system(size: 10, weight: .semibold)).foregroundStyle(.white.opacity(0.55))
            row("RTT", String(format: "%.1f ms", state.rttMs))
            row("帧率", String(format: "%.1f fps", state.fps))
            row("帧间隔", String(format: "%.1f ms", state.intervalMs))
            row("丢帧", "\(state.framesLost)")
            row("解码帧", "\(state.frameCount)")
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(RoundedRectangle(cornerRadius: 8).fill(.black.opacity(0.55)))
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(.white.opacity(0.12), lineWidth: 1))
    }

    private func row(_ key: String, _ value: String) -> some View {
        HStack(spacing: 8) {
            Text(key).font(.system(size: 10, design: .monospaced)).foregroundStyle(.white.opacity(0.5))
            Spacer(minLength: 6)
            Text(value).font(.system(size: 10, weight: .medium, design: .monospaced)).foregroundStyle(.white.opacity(0.9))
        }
        .frame(width: 108)
    }
}
