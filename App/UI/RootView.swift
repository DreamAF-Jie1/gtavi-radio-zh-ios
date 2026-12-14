import SwiftUI

private enum SheetKind: String, Identifiable {
    case settings, debug
    var id: String { rawValue }
}

struct RootView: View {
    @ObservedObject var model: AppModel

    @State private var hudVisible = true
    @State private var hudTick = 0
    @State private var activeSheet: SheetKind?

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color.black
                if model.streamingActive, model.settings.streamVideo {
                    StreamingVideoView()
                        .ignoresSafeArea()
                }
                GiantSubtitleView(model: model, size: geo.size)

                if model.settings.subtitleEditMode {
                    SubtitleLayoutEditor(model: model)
                }
                    .scaleEffect(streamLayoutScale(geo.size), anchor: .bottom)
                    .offset(y: streamLayoutOffset(geo))

                if model.streamingActive, model.settings.streamVideo, model.settings.showStreamStats {
                    VStack {
                        HStack {
                            Spacer()
                            StreamStatsPanel()
                                .padding(.top, 52)
                                .padding(.trailing, 12)
                        }
                        Spacer()
                    }
                    .allowsHitTesting(false)
                }
                hud
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .contentShape(Rectangle())
            .simultaneousGesture(TapGesture().onEnded { touch() })
        }
        .background(Color.black.ignoresSafeArea())
        .task(id: hudTick) {
            hudVisible = true
            try? await Task.sleep(nanoseconds: 3_500_000_000)
            guard !Task.isCancelled else { return }
            withAnimation(.easeOut(duration: 0.7)) { hudVisible = false }
        }
        .sheet(item: $activeSheet) { kind in
            switch kind {
            case .settings:
                SettingsView(model: model) {
                    activeSheet = nil
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                        activeSheet = .debug
                    }
                }
            case .debug:
                DebugView(model: model)
            }
        }
        .onAppear { model.start() }
    }

    // MARK: - HUD（3.5 秒无操作自动隐藏）

    private var hud: some View {
        VStack {
            HStack(spacing: 12) {
                Spacer(minLength: 24)
                Button {
                    activeSheet = .settings
                } label: {
                    Image(systemName: "gearshape.fill")
                        .font(.system(size: 21, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.85))
                        .frame(width: 46, height: 46)
                        .background(Circle().fill(Color.white.opacity(0.10)))
                }
            }
            Spacer()
        }
        .padding(.horizontal, 28)
        .padding(.top, 18)
        .opacity(hudVisible ? 1 : 0)
        .allowsHitTesting(hudVisible)
    }

    private func touch() {
        hudTick += 1
    }

    private var isPad: Bool { UIDevice.current.userInterfaceIdiom == .pad }

    private func streamLayoutScale(_ size: CGSize) -> CGFloat {
        guard model.streamingActive, model.settings.streamVideo else { return 1 }
        return CGFloat(isPad ? model.settings.padStreamScale : model.settings.phoneStreamScale)
    }

    /// 把字幕整体压到画面底部，避免挡住中间画面
    private func streamLayoutOffset(_ geo: GeometryProxy) -> CGFloat {
        guard model.streamingActive, model.settings.streamVideo else { return 0 }
        let y = isPad ? model.settings.padStreamY : model.settings.phoneStreamY
        return geo.size.height * CGFloat(y - 0.86)
    }
}
