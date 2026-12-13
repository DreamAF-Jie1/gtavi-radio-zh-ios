import SwiftUI
import UIKit
import AVFoundation

/// 视频显示层（AVSampleBufferDisplayLayer）
final class StreamingVideoState: ObservableObject {
    static let shared = StreamingVideoState()
    let decoder = ChiakiVideoDecoder()
    @Published private(set) var frameCount: Int64 = 0
    @Published var active = false

    private init() {}

    func push(_ data: Data, framesLost: Int32) {
        decoder.push(data, framesLost: framesLost)
        if decoder.frameCount % 10 == 0 {
            DispatchQueue.main.async { self.frameCount = self.decoder.frameCount }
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
