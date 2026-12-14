import SwiftUI

/// 字幕布局编辑器：拖动移动、双指缩放，保存后锁定
struct SubtitleLayoutEditor: View {
    @ObservedObject var model: AppModel

    @State private var dx: CGFloat = 0
    @State private var dy: CGFloat = 0
    @State private var pinch: CGFloat = 1

    private var baseScale: CGFloat { CGFloat(model.settings.subtitleLayoutScale) }
    private var scale: CGFloat { min(max(baseScale * pinch, 0.35), 1.6) }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color.black.opacity(0.72).ignoresSafeArea()

                VStack(spacing: 8) {
                    Text("拖动字幕调整位置，双指缩放调整大小")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.9))
                        .padding(.top, 24)

                    Text("电台：那些长眠的人，初熟的——")
                        .font(.system(size: 52 * scale, weight: .bold))
                        .foregroundStyle(.white)
                        .shadow(color: .black.opacity(0.9), radius: 6, y: 3)
                        .padding(8)
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(.white.opacity(0.5), style: StrokeStyle(lineWidth: 1, dash: [6, 4])))
                        .position(
                            x: geo.size.width * CGFloat(model.settings.subtitleLayoutX) + dx,
                            y: geo.size.height * CGFloat(model.settings.subtitleLayoutY) + dy
                        )
                        .gesture(
                            DragGesture()
                                .onChanged { v in dx = v.translation.width; dy = v.translation.height }
                        )
                        .simultaneousGesture(
                            MagnificationGesture()
                                .onChanged { v in pinch = v }
                        )

                    Spacer()

                    HStack(spacing: 14) {
                        Button("取消") {
                            model.settings.subtitleEditMode = false
                        }
                        .buttonStyle(.bordered)

                        Button("保存并锁定") {
                            let x = min(max((CGFloat(model.settings.subtitleLayoutX) + dx / geo.size.width), 0.05), 0.95)
                            let y = min(max((CGFloat(model.settings.subtitleLayoutY) + dy / geo.size.height), 0.05), 0.95)
                            model.settings.subtitleLayoutX = Double(x)
                            model.settings.subtitleLayoutY = Double(y)
                            model.settings.subtitleLayoutScale = Double(scale)
                            model.settings.subtitleEditMode = false
                            model.applySettings()
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .padding(.bottom, 30)
                }
            }
        }
    }
}
