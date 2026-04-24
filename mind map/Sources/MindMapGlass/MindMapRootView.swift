import SwiftUI

struct MindMapRootView: View {
    @Bindable var store: MindMapStore

    var body: some View {
        ZStack {
            AdaptiveGlassBackground()

            VStack(spacing: 14) {
                topBar

                Group {
                    if store.showsInspector && !store.isCanvasOnlyMode {
                        HSplitView {
                            MindMapCanvasView(store: store)

                            InspectorPanel(store: store)
                                .frame(minWidth: 300, idealWidth: 340, maxWidth: 380)
                                .padding(18)
                                .liquidPanel(tint: .white.opacity(0.18))
                        }
                    } else {
                        MindMapCanvasView(store: store)
                    }
                }
            }
            .padding(store.isCanvasOnlyMode ? 10 : 18)
            .blur(radius: store.startupChoiceVisible ? 12 : 0)

            if store.startupChoiceVisible {
                StartupChoiceView(store: store)
                    .transition(.opacity.combined(with: .scale(scale: 0.96)))
            }
        }
        .animation(.easeInOut(duration: 0.2), value: store.startupChoiceVisible)
    }

    private var topBar: some View {
        HStack(spacing: 12) {
            if !store.isCanvasOnlyMode {
                documentChip
                circularToolbarButton(title: "새로 만들기", systemImage: "square.and.pencil") {
                    store.createNewDocument()
                }
                circularToolbarButton(title: "열기", systemImage: "folder") {
                    store.requestOpenDocument()
                }
                circularToolbarButton(title: "저장", systemImage: "square.and.arrow.down") {
                    store.saveDocument()
                }
                circularToolbarButton(title: "다른 이름으로 저장", systemImage: "square.and.arrow.down.on.square") {
                    try? store.saveDocumentAs()
                }
                circularToolbarButton(title: "편집", systemImage: "sidebar.right", isOn: store.showsInspector) {
                    store.toggleInspector()
                }
            }

            Spacer()

            circularToolbarButton(
                title: store.isCanvasOnlyMode ? "전체화면 종료" : "전체화면",
                systemImage: store.isCanvasOnlyMode ? "xmark" : "arrow.up.left.and.arrow.down.right",
                isOn: store.isCanvasOnlyMode
            ) {
                store.toggleCanvasOnlyMode()
            }

            if !store.isCanvasOnlyMode {
                circularToolbarButton(title: "추가", systemImage: "plus") {
                    store.addChildToSelection()
                }
                circularToolbarButton(title: "삭제", systemImage: "trash") {
                    store.deleteSelection()
                }
                circularToolbarButton(title: "중심", systemImage: "scope") {
                    store.focusRoot()
                }
                circularToolbarButton(title: "리셋", systemImage: "arrow.counterclockwise") {
                    store.resetViewport()
                }
            }
        }
        .padding(.horizontal, 4)
        .padding(.vertical, 4)
    }

    private var documentChip: some View {
        HStack(spacing: 8) {
            Image(systemName: "doc")
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(MindMapTheme.inkPrimary)

            Text(store.currentDocumentName)
                .font(.system(size: 12.5, weight: .semibold))
                .foregroundStyle(MindMapTheme.inkPrimary)
                .lineLimit(1)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
        .background(Color.white.opacity(0.28), in: Capsule())
        .overlay {
            Capsule()
                .strokeBorder(Color.white.opacity(0.42), lineWidth: 1)
        }
        .shadow(color: Color.black.opacity(0.05), radius: 8, y: 4)
    }

    private func circularToolbarButton(title: String, systemImage: String, isOn: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(isOn ? Color.white : MindMapTheme.inkPrimary)
                .frame(width: 44, height: 44)
                .background(
                    Circle()
                        .fill(isOn ? MindMapTheme.selection.opacity(0.82) : Color.white.opacity(0.34))
                )
                .overlay {
                    Circle()
                        .strokeBorder(Color.white.opacity(isOn ? 0.18 : 0.48), lineWidth: 1)
                }
        }
        .buttonStyle(.plain)
        .help(title)
    }
}

private struct StartupChoiceView: View {
    @Bindable var store: MindMapStore

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 8) {
                Text("시작하기")
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                    .foregroundStyle(MindMapTheme.inkPrimary)
                Text("새 마인드맵을 만들거나 저장한 파일을 열어 계속 작업하세요.")
                    .font(.system(size: 14))
                    .foregroundStyle(MindMapTheme.inkSecondary)
            }

            HStack(spacing: 14) {
                startCard(
                    title: "새로 만들기",
                    subtitle: "기본 템플릿으로 시작",
                    systemImage: "sparkles.rectangle.stack"
                ) {
                    store.createNewDocument()
                }

                startCard(
                    title: "열기",
                    subtitle: "저장한 JSON 파일 불러오기",
                    systemImage: "folder.badge.person.crop"
                ) {
                    store.requestOpenDocument()
                }
            }

            if let lastErrorMessage = store.lastErrorMessage {
                Text(lastErrorMessage)
                    .font(.system(size: 12.5))
                    .foregroundStyle(.red.opacity(0.9))
            }
        }
        .padding(24)
        .frame(width: 560)
        .liquidPanel(cornerRadius: 36, tint: .white.opacity(0.24))
    }

    private func startCard(title: String, subtitle: String, systemImage: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 14) {
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.36))
                        .frame(width: 52, height: 52)
                    Image(systemName: systemImage)
                        .font(.system(size: 21, weight: .bold))
                        .foregroundStyle(MindMapTheme.inkPrimary)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundStyle(MindMapTheme.inkPrimary)
                    Text(subtitle)
                        .font(.system(size: 13))
                        .foregroundStyle(MindMapTheme.inkSecondary)
                        .multilineTextAlignment(.leading)
                }
            }
            .padding(20)
            .frame(maxWidth: .infinity, minHeight: 170, alignment: .topLeading)
            .background(
                LinearGradient(
                    colors: [Color.white.opacity(0.36), Color.white.opacity(0.18)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                in: RoundedRectangle(cornerRadius: 30, style: .continuous)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 30, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.42), lineWidth: 1)
            }
        }
        .buttonStyle(.plain)
    }
}
