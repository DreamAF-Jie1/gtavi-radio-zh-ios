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
                GiantSubtitleView(model: model, size: geo.size)
                hud

                if !model.stallNotice.isEmpty {
                    VStack {
                        HStack(spacing: 8) {
                            Text(model.stallNotice)
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(.white)
                                .lineLimit(3)
                            Spacer(minLength: 4)
                            Button("X") { model.stallNotice = "" }
                                .font(.system(size: 12, weight: .bold))
                                .foregroundStyle(.white.opacity(0.8))
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)
                        .background(RoundedRectangle(cornerRadius: 10).fill(.black.opacity(0.78)))
                        .padding(.horizontal, 12)
                        .padding(.top, 46)
                        Spacer()
                    }
                    .transition(.opacity)
                }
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
}
