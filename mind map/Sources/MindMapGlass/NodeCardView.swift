import SwiftUI

struct NodeCardView: View {
    let node: MindMapNode
    let isSelected: Bool
    let allowsDoubleClickToggle: Bool
    let onSelect: () -> Void
    let onToggle: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 10) {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [node.tint.opacity(0.9), Color.white.opacity(0.6)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 34, height: 34)
                    .overlay {
                        Image(systemName: node.iconName)
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(MindMapTheme.inkPrimary.opacity(0.82))
                    }

                VStack(alignment: .leading, spacing: 6) {
                    Text(node.title)
                        .font(.system(size: node.children.isEmpty ? 15 : 16, weight: .bold, design: .rounded))
                        .foregroundStyle(MindMapTheme.inkPrimary)
                        .multilineTextAlignment(.leading)

                    if !node.note.isEmpty {
                        Text(node.note)
                            .font(.system(size: 12.5, weight: .medium))
                            .foregroundStyle(MindMapTheme.inkSecondary)
                            .lineLimit(3)
                            .multilineTextAlignment(.leading)
                    }
                }
            }

            HStack {
                Text(statusText)
                    .font(.system(size: 11.5, weight: .semibold))
                    .foregroundStyle(MindMapTheme.inkSecondary)
                Spacer()
                Text("\(node.children.count)")
                    .font(.system(size: 11.5, weight: .bold))
                    .foregroundStyle(MindMapTheme.inkPrimary.opacity(0.72))
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 13)
        .frame(width: nodeWidth, alignment: .leading)
        .background(cardBackground)
        .overlay {
            RoundedRectangle(cornerRadius: 30, style: .continuous)
                .strokeBorder(isSelected ? MindMapTheme.selection.opacity(0.75) : Color.white.opacity(0.58), lineWidth: isSelected ? 2 : 1)
        }
        .shadow(color: Color.black.opacity(isSelected ? 0.16 : 0.06), radius: isSelected ? 14 : 8, y: 8)
        .onTapGesture(perform: onSelect)
        .onTapGesture(count: 2) {
            guard allowsDoubleClickToggle else { return }
            onToggle()
        }
        .scaleEffect(isSelected ? 1.02 : 1)
    }

    private var nodeWidth: CGFloat {
        node.children.isEmpty ? 188 : 208
    }

    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: 30, style: .continuous)
            .fill(
                LinearGradient(
                    colors: [
                        Color.white.opacity(0.82),
                        node.tint.opacity(0.18),
                        Color.white.opacity(0.58)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .overlay(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: 30, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color.white.opacity(0.65), Color.white.opacity(0.06)],
                            startPoint: .topLeading,
                            endPoint: .bottom
                        )
                    )
                    .padding(1)
            }
    }

    private var statusText: String {
        "선택"
    }
}
