import SwiftUI

struct InspectorPanel: View {
    @Bindable var store: MindMapStore
    @State private var draftTitle = ""
    @State private var draftNote = ""
    @State private var draftIconName = "circle.hexagongrid.fill"
    @State private var draftTintHex = "#7EE7FF"
    @State private var syncedNodeID: UUID?

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            if let node = store.selectedNode {
                header(node: node)
                editor
                footer(node: node)
            } else {
                Text("노드를 선택하면 세부 편집기가 나타납니다.")
                    .foregroundStyle(MindMapTheme.inkSecondary)
            }
        }
        .onAppear {
            syncDraftsFromSelection()
        }
        .onChange(of: store.selectedNodeID, initial: true) { _, _ in
            syncDraftsFromSelection()
        }
        .onChange(of: draftTitle) { _, newValue in
            guard syncedNodeID == store.selectedNodeID else { return }
            store.updateTitle(newValue)
        }
        .onChange(of: draftNote) { _, newValue in
            guard syncedNodeID == store.selectedNodeID else { return }
            store.updateNote(newValue)
        }
        .onChange(of: draftIconName) { _, newValue in
            guard syncedNodeID == store.selectedNodeID else { return }
            store.updateIcon(newValue)
        }
        .onChange(of: draftTintHex) { _, newValue in
            guard syncedNodeID == store.selectedNodeID else { return }
            store.updateTint(newValue)
        }
    }

    private func header(node: MindMapNode) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("카드 편집")
                .font(.system(size: 23, weight: .bold, design: .rounded))
                .foregroundStyle(MindMapTheme.inkPrimary)

            HStack(spacing: 10) {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [node.tint.opacity(0.95), Color.white.opacity(0.55)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 34, height: 34)
                    .overlay {
                        Image(systemName: "square.on.circle")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(MindMapTheme.inkPrimary.opacity(0.8))
                    }

                VStack(alignment: .leading, spacing: 2) {
                    Text(node.title)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(MindMapTheme.inkPrimary)
                    Text(node.isExpanded ? "펼쳐진 상태" : "접힌 상태")
                        .font(.system(size: 11.5, weight: .medium))
                        .foregroundStyle(MindMapTheme.inkSecondary)
                }

                Spacer()
            }
            .padding(14)
            .background(Color.white.opacity(0.26), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        }
    }

    private var editor: some View {
        VStack(alignment: .leading, spacing: 16) {
            fieldLabel("제목")

            TextField("카드 제목", text: $draftTitle)
                .textFieldStyle(.plain)
                .font(.system(size: 18, weight: .semibold, design: .rounded))
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .background(MindMapTheme.editorFill, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.44), lineWidth: 1)
                }

            fieldLabel("메모")

            TextEditor(text: $draftNote)
                .font(.system(size: 14))
                .foregroundStyle(MindMapTheme.inkPrimary)
                .scrollContentBackground(.hidden)
                .padding(14)
                .frame(minHeight: 180)
                .background(MindMapTheme.editorFill, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.44), lineWidth: 1)
                }

            fieldLabel("아이콘")

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 5), spacing: 10) {
                ForEach(InspectorOptions.icons, id: \.self) { iconName in
                    Button {
                        draftIconName = iconName
                    } label: {
                        Image(systemName: iconName)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(draftIconName == iconName ? Color.white : MindMapTheme.inkPrimary)
                            .frame(height: 40)
                            .frame(maxWidth: .infinity)
                            .background(
                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .fill(draftIconName == iconName ? MindMapTheme.selection.opacity(0.84) : Color.white.opacity(0.28))
                            )
                            .overlay {
                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .strokeBorder(Color.white.opacity(0.35), lineWidth: 1)
                            }
                    }
                    .buttonStyle(.plain)
                }
            }

            fieldLabel("색상")

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 5), spacing: 10) {
                ForEach(InspectorOptions.tintHexes, id: \.self) { tintHex in
                    let tint = Color(hex: tintHex) ?? .cyan
                    Button {
                        draftTintHex = tintHex
                    } label: {
                        Circle()
                            .fill(tint)
                            .frame(width: 28, height: 28)
                            .padding(6)
                            .background(
                                Circle()
                                    .fill(draftTintHex == tintHex ? MindMapTheme.selection.opacity(0.84) : Color.white.opacity(0.26))
                            )
                            .overlay {
                                Circle()
                                    .strokeBorder(Color.white.opacity(0.38), lineWidth: 1)
                            }
                            .frame(maxWidth: .infinity, minHeight: 42)
                    }
                    .buttonStyle(.plain)
                }
            }

            HStack(spacing: 12) {
                actionButton("자식 추가", systemImage: "plus", prominent: true) {
                    store.addChildToSelection()
                }

                actionButton("삭제", systemImage: "trash", prominent: false) {
                    store.deleteSelection()
                }
                .disabled(store.selectedNodeID == store.root.id)
            }

            Text("입력 내용은 바로 반영됩니다.")
                .font(.system(size: 12))
                .foregroundStyle(MindMapTheme.inkSecondary)
        }
        .padding(20)
        .background(
            LinearGradient(
                colors: [Color.white.opacity(0.34), Color.white.opacity(0.16)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 34, style: .continuous)
        )
        .overlay {
            RoundedRectangle(cornerRadius: 34, style: .continuous)
                .strokeBorder(Color.white.opacity(0.4), lineWidth: 1)
        }
    }

    private func footer(node: MindMapNode) -> some View {
        HStack(spacing: 10) {
            summaryChip(label: "하위 카드", value: "\(node.children.count)")
            summaryChip(label: "상태", value: node.isExpanded ? "열림" : "닫힘")
            Spacer()
        }
    }

    private func fieldLabel(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 12, weight: .semibold))
            .foregroundStyle(MindMapTheme.inkSecondary)
            .padding(.horizontal, 6)
    }

    private func summaryChip(label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.system(size: 10.5, weight: .semibold))
                .foregroundStyle(MindMapTheme.inkSecondary)
            Text(value)
                .font(.system(size: 12.5, weight: .bold))
                .foregroundStyle(MindMapTheme.inkPrimary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(Color.white.opacity(0.24), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(Color.white.opacity(0.35), lineWidth: 1)
        }
    }

    private func actionButton(_ title: String, systemImage: String, prominent: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(prominent ? Color.white : MindMapTheme.inkPrimary)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(prominent ? MindMapTheme.selection.opacity(0.82) : Color.white.opacity(0.3))
                )
        }
        .buttonStyle(.plain)
    }

    private func syncDraftsFromSelection() {
        guard let node = store.selectedNode else {
            syncedNodeID = nil
            draftTitle = ""
            draftNote = ""
            draftIconName = "circle.hexagongrid.fill"
            draftTintHex = "#7EE7FF"
            return
        }

        syncedNodeID = node.id
        draftTitle = node.title
        draftNote = node.note
        draftIconName = node.iconName
        draftTintHex = node.tintHex
    }
}

enum InspectorOptions {
    static let icons = [
        "circle.hexagongrid.fill",
        "lightbulb.fill",
        "flag.fill",
        "sparkles",
        "book.fill",
        "briefcase.fill",
        "target",
        "wand.and.stars",
        "person.fill",
        "leaf.fill",
        "star.fill",
        "heart.fill",
        "tray.full.fill",
        "paperplane.fill",
        "chart.bar.fill"
    ]

    static let tintHexes = [
        "#7EE7FF",
        "#92F4FF",
        "#B0A6FF",
        "#C9C0FF",
        "#FFBD73",
        "#FFD7A5",
        "#7DFFA8",
        "#B8FFCF",
        "#FF8DB3",
        "#FFC1D6"
    ]
}
