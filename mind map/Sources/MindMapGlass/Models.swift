import Foundation
import Observation
import SwiftUI
import AppKit
import UniformTypeIdentifiers

struct MindMapNode: Identifiable, Hashable, Codable {
    let id: UUID
    var title: String
    var note: String
    var iconName: String
    var tintHex: String
    var isExpanded: Bool
    var children: [MindMapNode]

    init(
        id: UUID = UUID(),
        title: String,
        note: String = "",
        iconName: String = "circle.hexagongrid.fill",
        tintHex: String,
        isExpanded: Bool = true,
        children: [MindMapNode] = []
    ) {
        self.id = id
        self.title = title
        self.note = note
        self.iconName = iconName
        self.tintHex = tintHex
        self.isExpanded = isExpanded
        self.children = children
    }

    var tint: Color {
        Color(hex: tintHex) ?? .cyan
    }

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case note
        case iconName
        case tintHex
        case isExpanded
        case children
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        title = try container.decode(String.self, forKey: .title)
        note = try container.decode(String.self, forKey: .note)
        iconName = try container.decodeIfPresent(String.self, forKey: .iconName) ?? "circle.hexagongrid.fill"
        tintHex = try container.decode(String.self, forKey: .tintHex)
        isExpanded = try container.decode(Bool.self, forKey: .isExpanded)
        children = try container.decode([MindMapNode].self, forKey: .children)
    }
}

struct LayoutEdge: Identifiable {
    let id = UUID()
    let from: UUID
    let to: UUID
}

struct MindMapDocument: Codable {
    var root: MindMapNode
    var zoom: Double
    var panWidth: Double
    var panHeight: Double
}

@MainActor
@Observable
final class MindMapStore {
    var root: MindMapNode
    var layout: RadialMindMapLayout
    var selectedNodeID: UUID?
    var zoom: CGFloat = 1
    var pan: CGSize = .zero
    var showsInspector = true
    var isCanvasOnlyMode = false
    var currentDocumentURL: URL?
    var startupChoiceVisible = true
    var lastErrorMessage: String?

    init(root: MindMapNode = SampleMindMap.make()) {
        self.root = root
        self.layout = RadialMindMapLayout(root: root)
        self.selectedNodeID = root.id
    }

    var selectedNode: MindMapNode? {
        guard let selectedNodeID else { return nil }
        return root.node(withID: selectedNodeID)
    }

    var visibleNodeCount: Int {
        root.visibleNodes.count
    }

    func select(_ nodeID: UUID) {
        selectedNodeID = nodeID
    }

    func toggleNode(_ nodeID: UUID) {
        root.toggleExpansion(for: nodeID)
        refreshLayout()
        selectedNodeID = nodeID
    }

    func updateTitle(_ title: String) {
        guard let selectedNodeID else { return }
        root.updateNode(nodeID: selectedNodeID) { node in
            node.title = title.isEmpty ? "새 노드" : title
        }
        refreshLayout()
    }

    func updateNote(_ note: String) {
        guard let selectedNodeID else { return }
        root.updateNode(nodeID: selectedNodeID) { node in
            node.note = note
        }
        refreshLayout()
    }

    func updateIcon(_ iconName: String) {
        guard let selectedNodeID else { return }
        root.updateNode(nodeID: selectedNodeID) { node in
            node.iconName = iconName
        }
        refreshLayout()
    }

    func updateTint(_ tintHex: String) {
        guard let selectedNodeID else { return }
        root.updateNode(nodeID: selectedNodeID) { node in
            node.tintHex = tintHex
        }
        refreshLayout()
    }

    func addChildToSelection() {
        guard let currentSelectionID = selectedNodeID else { return }
        let baseColor = selectedNode?.tintHex ?? "#7EE7FF"
        let newNode = MindMapNode(
            title: "새 아이디어",
            note: "",
            iconName: selectedNode?.iconName ?? "circle.hexagongrid.fill",
            tintHex: baseColor
        )

        root.updateNode(nodeID: currentSelectionID) { node in
            node.isExpanded = true
            node.children.append(newNode)
        }

        refreshLayout()
        selectedNodeID = newNode.id
        showsInspector = true
    }

    func deleteSelection() {
        guard let selectedNodeID, selectedNodeID != root.id else { return }
        if root.removeNode(withID: selectedNodeID) {
            refreshLayout()
            self.selectedNodeID = root.id
        }
    }

    func resetViewport() {
        withAnimation(.spring(response: 0.5, dampingFraction: 0.85)) {
            zoom = 1
            pan = .zero
        }
    }

    func applyPan(_ translation: CGSize) {
        pan = CGSize(width: pan.width + translation.width, height: pan.height + translation.height)
    }

    func applyZoom(_ factor: CGFloat) {
        zoom = min(max(zoom * factor, 0.45), 1.8)
    }

    func focusRoot() {
        selectedNodeID = root.id
        resetViewport()
    }

    func toggleInspector() {
        showsInspector.toggle()
    }

    func toggleCanvasOnlyMode() {
        isCanvasOnlyMode.toggle()
    }

    func createNewDocument() {
        let newRoot = SampleMindMap.make()
        root = newRoot
        layout = RadialMindMapLayout(root: newRoot)
        selectedNodeID = newRoot.id
        currentDocumentURL = nil
        zoom = 1
        pan = .zero
        isCanvasOnlyMode = false
        showsInspector = true
        startupChoiceVisible = false
        lastErrorMessage = nil
    }

    func requestOpenDocument() {
        do {
            guard let url = try MindMapFileService.openPanelURL() else { return }
            try loadDocument(from: url)
            startupChoiceVisible = false
        } catch {
            lastErrorMessage = error.localizedDescription
        }
    }

    func saveDocument() {
        do {
            if let currentDocumentURL {
                try saveDocument(to: currentDocumentURL)
            } else {
                try saveDocumentAs()
            }
        } catch {
            lastErrorMessage = error.localizedDescription
        }
    }

    func saveDocumentAs() throws {
        guard let url = try MindMapFileService.savePanelURL(suggestedName: suggestedFilename) else { return }
        try saveDocument(to: url)
    }

    private func saveDocument(to url: URL) throws {
        let document = MindMapDocument(
            root: root,
            zoom: zoom,
            panWidth: pan.width,
            panHeight: pan.height
        )
        try MindMapFileService.save(document: document, to: url)
        currentDocumentURL = url
        lastErrorMessage = nil
    }

    private func loadDocument(from url: URL) throws {
        let document = try MindMapFileService.load(from: url)
        root = document.root
        layout = RadialMindMapLayout(root: document.root)
        selectedNodeID = document.root.id
        zoom = document.zoom
        pan = CGSize(width: document.panWidth, height: document.panHeight)
        currentDocumentURL = url
        lastErrorMessage = nil
    }

    var suggestedFilename: String {
        let title = root.title.trimmingCharacters(in: .whitespacesAndNewlines)
        return title.isEmpty ? "MindMap" : title
    }

    var currentDocumentName: String {
        currentDocumentURL?.lastPathComponent ?? "새 파일"
    }

    private func refreshLayout() {
        layout = RadialMindMapLayout(root: root)
    }
}

enum MindMapFileService {
    static func save(document: MindMapDocument, to url: URL) throws {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        let data = try encoder.encode(document)
        try data.write(to: url, options: .atomic)
    }

    static func load(from url: URL) throws -> MindMapDocument {
        let data = try Data(contentsOf: url)
        return try JSONDecoder().decode(MindMapDocument.self, from: data)
    }

    @MainActor
    static func openPanelURL() throws -> URL? {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.json]
        panel.canChooseDirectories = false
        panel.canChooseFiles = true
        panel.allowsMultipleSelection = false
        panel.prompt = "열기"
        return panel.runModal() == .OK ? panel.url : nil
    }

    @MainActor
    static func savePanelURL(suggestedName: String) throws -> URL? {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.json]
        panel.nameFieldStringValue = suggestedName + ".json"
        panel.canCreateDirectories = true
        panel.prompt = "저장"
        return panel.runModal() == .OK ? panel.url : nil
    }
}

extension MindMapNode {
    var visibleNodes: [MindMapNode] {
        [self] + (isExpanded ? children.flatMap(\.visibleNodes) : [])
    }

    func node(withID id: UUID) -> MindMapNode? {
        if self.id == id { return self }
        for child in children {
            if let found = child.node(withID: id) {
                return found
            }
        }
        return nil
    }

    mutating func updateNode(nodeID: UUID, mutate: (inout MindMapNode) -> Void) {
        if id == nodeID {
            mutate(&self)
            return
        }

        for index in children.indices {
            children[index].updateNode(nodeID: nodeID, mutate: mutate)
        }
    }

    mutating func toggleExpansion(for nodeID: UUID) {
        updateNode(nodeID: nodeID) { node in
            guard !node.children.isEmpty else { return }
            node.isExpanded.toggle()
        }
    }

    @discardableResult
    mutating func removeNode(withID nodeID: UUID) -> Bool {
        if let index = children.firstIndex(where: { $0.id == nodeID }) {
            children.remove(at: index)
            return true
        }

        for index in children.indices {
            if children[index].removeNode(withID: nodeID) {
                return true
            }
        }

        return false
    }

    var branchCount: Int {
        max(1, children.reduce(0) { $0 + $1.branchCount })
    }
}

extension String {
    var nonEmpty: String? {
        isEmpty ? nil : self
    }
}
