import Foundation

enum SampleMindMap {
    static func make() -> MindMapNode {
        MindMapNode(
            title: "AI Product Studio",
            note: "서비스 전략, 사용자 경험, 실행 로드맵을 한 화면에서 정리합니다.",
            iconName: "circle.hexagongrid.fill",
            tintHex: "#F5FBFF",
            children: [
                MindMapNode(
                    title: "Vision",
                    note: "왜 이 제품이 필요한지와 차별점을 구조화합니다.",
                    iconName: "eye.fill",
                    tintHex: "#7EE7FF",
                    children: [
                        MindMapNode(title: "Problem", note: "사용자가 반복해서 겪는 핵심 마찰", iconName: "exclamationmark.bubble.fill", tintHex: "#92F4FF"),
                        MindMapNode(title: "Outcome", note: "사용자가 얻게 되는 변화", iconName: "figure.run", tintHex: "#92F4FF"),
                        MindMapNode(title: "North Star", note: "장기적으로 측정할 대표 지표", iconName: "star.fill", tintHex: "#92F4FF")
                    ]
                ),
                MindMapNode(
                    title: "Features",
                    note: "AI와 인터랙션을 함께 설계합니다.",
                    iconName: "sparkles",
                    tintHex: "#B0A6FF",
                    children: [
                        MindMapNode(title: "Mind Capture", note: "빠른 입력과 카드 정리", iconName: "square.and.pencil", tintHex: "#C9C0FF"),
                        MindMapNode(title: "Smart Expand", note: "선택한 노드에서 자동 가지 생성", iconName: "wand.and.stars", tintHex: "#C9C0FF"),
                        MindMapNode(title: "Focus Mode", note: "브랜치별 집중 탐색", iconName: "scope", tintHex: "#C9C0FF")
                    ]
                ),
                MindMapNode(
                    title: "Design",
                    note: "Liquid Glass 감성과 높은 가독성을 동시에 확보합니다.",
                    iconName: "paintpalette.fill",
                    tintHex: "#FFBD73",
                    children: [
                        MindMapNode(title: "Readable Cards", note: "짙은 텍스트와 충분한 여백", iconName: "textformat.size", tintHex: "#FFD7A5"),
                        MindMapNode(title: "Soft Motion", note: "접기/펼치기 시 매끄러운 애니메이션", iconName: "sparkle", tintHex: "#FFD7A5"),
                        MindMapNode(title: "Radial Layout", note: "중심에서 가지가 퍼지는 구조", iconName: "point.3.connected.trianglepath.dotted", tintHex: "#FFD7A5")
                    ]
                ),
                MindMapNode(
                    title: "Roadmap",
                    note: "발견에서 실행까지 단계별로 분해합니다.",
                    iconName: "map.fill",
                    tintHex: "#7DFFA8",
                    children: [
                        MindMapNode(title: "Research", note: "시장·경쟁·사용자 분석", iconName: "magnifyingglass", tintHex: "#B8FFCF"),
                        MindMapNode(title: "Prototype", note: "주요 플로우 검증", iconName: "shippingbox.fill", tintHex: "#B8FFCF"),
                        MindMapNode(title: "Launch", note: "베타 공개와 피드백 루프", iconName: "paperplane.fill", tintHex: "#B8FFCF")
                    ]
                )
            ]
        )
    }
}
