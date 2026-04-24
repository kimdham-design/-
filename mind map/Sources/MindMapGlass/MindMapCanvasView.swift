import SwiftUI

struct MindMapCanvasView: View {
    @Bindable var store: MindMapStore

    @State private var gesturePan: CGSize = .zero
    @State private var gestureZoom: CGFloat = 1

    var body: some View {
        GeometryReader { proxy in
            let layout = store.layout
            let transformedNodes = transformedPositions(layout.positions, in: proxy.size)

            ZStack {
                canvasSurface

                edgesLayer(layout: layout, positions: transformedNodes)
                nodesLayer(layout: layout, positions: transformedNodes)
            }
            .contentShape(Rectangle())
            .gesture(dragGesture)
            .simultaneousGesture(magnifyGesture)
            .animation(.spring(response: 0.5, dampingFraction: 0.84), value: layout.nodes.count)
            .animation(.spring(response: 0.4, dampingFraction: 0.9), value: store.selectedNodeID)
            .animation(.easeInOut(duration: 0.18), value: store.zoom)
            .animation(.easeInOut(duration: 0.18), value: store.pan)
        }
        .padding(store.isCanvasOnlyMode ? 0 : 14)
        .liquidPanel(cornerRadius: 34, tint: .white.opacity(0.1))
    }

    private var canvasSurface: some View {
        RoundedRectangle(cornerRadius: 38, style: .continuous)
            .fill(Color.white.opacity(0.28))
            .overlay {
                RoundedRectangle(cornerRadius: 38, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.55), lineWidth: 1)
            }
            .overlay {
                Canvas { context, size in
                    let spacing: CGFloat = 36
                    let columns = Int(size.width / spacing)
                    let rows = Int(size.height / spacing)

                    for column in 0...columns {
                        let x = CGFloat(column) * spacing
                        var path = Path()
                        path.move(to: CGPoint(x: x, y: 0))
                        path.addLine(to: CGPoint(x: x, y: size.height))
                        context.stroke(path, with: .color(Color.white.opacity(0.13)), lineWidth: 0.7)
                    }

                    for row in 0...rows {
                        let y = CGFloat(row) * spacing
                        var path = Path()
                        path.move(to: CGPoint(x: 0, y: y))
                        path.addLine(to: CGPoint(x: size.width, y: y))
                        context.stroke(path, with: .color(Color.white.opacity(0.11)), lineWidth: 0.7)
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 38, style: .continuous))
            }
    }

    private func edgesLayer(layout: RadialMindMapLayout, positions: [UUID: CGPoint]) -> some View {
        Canvas { context, _ in
            for edge in layout.edges {
                guard let start = positions[edge.from], let end = positions[edge.to] else { continue }
                var path = Path()
                path.move(to: start)

                let midX = (start.x + end.x) / 2
                path.addCurve(
                    to: end,
                    control1: CGPoint(x: midX, y: start.y),
                    control2: CGPoint(x: midX, y: end.y)
                )

                context.stroke(
                    path,
                    with: .linearGradient(
                        Gradient(colors: [MindMapTheme.lineGlow.opacity(0.9), Color.white.opacity(0.55)]),
                        startPoint: start,
                        endPoint: end
                    ),
                    style: StrokeStyle(lineWidth: 2.4, lineCap: .round, lineJoin: .round)
                )
            }
        }
    }

    private func nodesLayer(layout: RadialMindMapLayout, positions: [UUID: CGPoint]) -> some View {
        ForEach(layout.nodes, id: \.id) { node in
            if let point = positions[node.id] {
                NodeCardView(
                    node: node,
                    isSelected: store.selectedNodeID == node.id
                    ,
                    allowsDoubleClickToggle: !store.isCanvasOnlyMode
                ) {
                    store.select(node.id)
                } onToggle: {
                    store.toggleNode(node.id)
                }
                .position(point)
            }
        }
    }

    private func transformedPositions(_ positions: [UUID: CGPoint], in size: CGSize) -> [UUID: CGPoint] {
        let currentZoom = store.zoom * gestureZoom
        let currentPan = CGSize(
            width: store.pan.width + gesturePan.width,
            height: store.pan.height + gesturePan.height
        )
        let center = CGPoint(x: size.width / 2 + currentPan.width, y: size.height / 2 + currentPan.height)

        return positions.mapValues { position in
            CGPoint(
                x: center.x + position.x * currentZoom,
                y: center.y + position.y * currentZoom
            )
        }
    }

    private var dragGesture: some Gesture {
        DragGesture()
            .onChanged { value in
                gesturePan = value.translation
            }
            .onEnded { value in
                store.applyPan(value.translation)
                gesturePan = .zero
            }
    }

    private var magnifyGesture: some Gesture {
        MagnifyGesture()
            .onChanged { value in
                gestureZoom = value.magnification
            }
            .onEnded { value in
                store.applyZoom(value.magnification)
                gestureZoom = 1
            }
    }
}

struct RadialMindMapLayout {
    let root: MindMapNode
    private(set) var positions: [UUID: CGPoint] = [:]
    private(set) var nodes: [MindMapNode] = []
    private(set) var edges: [LayoutEdge] = []

    init(root: MindMapNode) {
        self.root = root
        var positions: [UUID: CGPoint] = [:]
        var nodes: [MindMapNode] = []
        var edges: [LayoutEdge] = []

        Self.place(
            node: root,
            level: 0,
            baseAngle: 0,
            angleSpan: .pi * 2,
            origin: .zero,
            positions: &positions,
            nodes: &nodes,
            edges: &edges
        )

        self.positions = positions
        self.nodes = nodes
        self.edges = edges
    }

    private static func place(
        node: MindMapNode,
        level: Int,
        baseAngle: CGFloat,
        angleSpan: CGFloat,
        origin: CGPoint,
        positions: inout [UUID: CGPoint],
        nodes: inout [MindMapNode],
        edges: inout [LayoutEdge]
    ) {
        positions[node.id] = origin
        nodes.append(node)

        guard node.isExpanded, !node.children.isEmpty else { return }

        let radius = CGFloat(180 + (level * 28))
        let totalWeight = CGFloat(node.children.reduce(0) { $0 + $1.branchCount })
        var cursor = baseAngle - (angleSpan / 2)

        for child in node.children {
            let weight = CGFloat(child.branchCount) / totalWeight
            let slice = max(angleSpan * weight, .pi / 10)
            let angle = cursor + slice / 2
            let childOrigin = CGPoint(
                x: origin.x + cos(angle) * radius,
                y: origin.y + sin(angle) * radius
            )

            edges.append(LayoutEdge(from: node.id, to: child.id))

            place(
                node: child,
                level: level + 1,
                baseAngle: angle,
                angleSpan: min(slice * 0.88, .pi * 0.92),
                origin: childOrigin,
                positions: &positions,
                nodes: &nodes,
                edges: &edges
            )
            cursor += slice
        }
    }
}
