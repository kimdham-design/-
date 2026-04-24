import SwiftUI

enum MindMapTheme {
    static let backdropTop = Color(hex: "#EEF7FF") ?? .white
    static let backdropBottom = Color(hex: "#DDEBFF") ?? .white
    static let inkPrimary = Color(hex: "#16202A") ?? .black
    static let inkSecondary = Color(hex: "#4D5A69") ?? .gray
    static let lineGlow = Color(hex: "#A7D8FF") ?? .blue
    static let selection = Color(hex: "#0F1725") ?? .black
    static let glassHighlight = Color.white.opacity(0.86)
    static let glassEdge = Color.white.opacity(0.7)
    static let canvasFill = Color.white.opacity(0.18)
    static let editorFill = Color.white.opacity(0.52)
}

extension Color {
    init?(hex: String) {
        let cleaned = hex
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "#", with: "")

        guard cleaned.count == 6, let value = Int(cleaned, radix: 16) else {
            return nil
        }

        let red = Double((value >> 16) & 0xFF) / 255
        let green = Double((value >> 8) & 0xFF) / 255
        let blue = Double(value & 0xFF) / 255

        self = Color(.sRGB, red: red, green: green, blue: blue)
    }
}

struct AdaptiveGlassBackground: View {
    var body: some View {
        LinearGradient(
            colors: [MindMapTheme.backdropTop, MindMapTheme.backdropBottom],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .overlay(alignment: .topLeading) {
            Circle()
                .fill(Color.white.opacity(0.55))
                .frame(width: 520, height: 520)
                .blur(radius: 28)
                .offset(x: -120, y: -170)
        }
        .overlay(alignment: .bottomTrailing) {
            Circle()
                .fill((Color(hex: "#B7B0FF") ?? .purple).opacity(0.16))
                .frame(width: 480, height: 480)
                .blur(radius: 36)
                .offset(x: 120, y: 120)
        }
        .overlay {
            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [Color.white.opacity(0.25), Color.clear, Color.white.opacity(0.12)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .blendMode(.screen)
        }
        .ignoresSafeArea()
    }
}

extension View {
    @ViewBuilder
    func liquidPanel(cornerRadius: CGFloat = 28, tint: Color = .white.opacity(0.18)) -> some View {
        if #available(macOS 26.0, *) {
            self
                .padding(1)
                .background {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(Color.white.opacity(0.08))
                        .glassEffect(.regular.tint(tint), in: .rect(cornerRadius: cornerRadius))
                }
                .overlay {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .strokeBorder(
                            LinearGradient(
                                colors: [MindMapTheme.glassHighlight, Color.white.opacity(0.18)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                }
        } else {
            self
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .strokeBorder(
                            LinearGradient(
                                colors: [MindMapTheme.glassEdge, Color.white.opacity(0.18)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                }
                .overlay(alignment: .topLeading) {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [Color.white.opacity(0.34), Color.white.opacity(0.02)],
                                startPoint: .topLeading,
                                endPoint: .bottom
                            )
                        )
                        .padding(1)
                }
                .shadow(color: Color.black.opacity(0.06), radius: 14, y: 8)
        }
    }
}
