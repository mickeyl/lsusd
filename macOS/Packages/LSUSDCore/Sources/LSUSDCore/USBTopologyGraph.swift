public struct USBTopologyGraph: Sendable {
    public struct Vertex: Identifiable, Sendable {
        public let device: USBDevice
        public let parentIndex: Int?
        public let column: Int
        public fileprivate(set) var row: Double
        public var id: USBDevice.ID { device.id }
    }

    public private(set) var vertices: [Vertex] = []
    public private(set) var rows = 0
    public private(set) var columns = 0

    public init(_ roots: [USBTopologyNode]) {
        for root in roots {
            append(root, parentIndex: nil, column: 0)
        }
    }

    public func path(to selection: USBDevice.ID?) -> Set<USBDevice.ID> {
        guard let selection else { return [] }
        var index = vertices.firstIndex { $0.id == selection }
        var result: Set<USBDevice.ID> = []
        while let current = index {
            result.insert(vertices[current].id)
            index = vertices[current].parentIndex
        }
        return result
    }

    private mutating func append(_ node: USBTopologyNode, parentIndex: Int?, column: Int) {
        let index = vertices.count
        columns = max(columns, column + 1)
        vertices.append(Vertex(device: node.device, parentIndex: parentIndex, column: column, row: Double(rows)))
        guard !node.children.isEmpty else {
            rows += 1
            return
        }

        // Center the hub between its outer connectors, even for asymmetric subtrees.
        let first = vertices.count
        var last = first
        for child in node.children {
            last = vertices.count
            append(child, parentIndex: index, column: column + 1)
        }
        vertices[index].row = (vertices[first].row + vertices[last].row) / 2
    }
}
