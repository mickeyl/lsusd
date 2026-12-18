import LSUSDCore
import SwiftUI

struct TopologyDiagram: View {
    @Environment(AppModel.self) private var model
    let graph: USBTopologyGraph
    let path: Set<USBDevice.ID>
    @Binding var selection: USBDevice.ID?

    let viewport: CGSize
    private let height: CGFloat = 40
    private let gap: CGFloat = 52
    private let pitch: CGFloat = 48
    private let hostWidth: CGFloat = 60
    private let inset: CGFloat = 14

    private var width: CGFloat {
        let available = viewport.width * diagramHeight / max(1, viewport.height)
        let perColumn = (available - inset * 2 - hostWidth) / CGFloat(max(1, graph.columns))
        return min(220, max(172, perColumn - gap))
    }

    private var diagramHeight: CGFloat {
        inset * 2 + max(hostWidth, CGFloat(graph.rows) * pitch)
    }

    var size: CGSize {
        CGSize(
            width: inset * 2 + hostWidth + CGFloat(graph.columns) * (width + gap),
            height: diagramHeight
        )
    }

    private func center(_ vertex: USBTopologyGraph.Vertex) -> CGPoint {
        CGPoint(
            x: inset + hostWidth + gap + width / 2 + CGFloat(vertex.column) * (width + gap),
            y: size.height / 2 + (vertex.row - Double(graph.rows - 1) / 2) * pitch
        )
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            Canvas { context, _ in
                for active in [false, true] {
                    for vertex in graph.vertices where path.contains(vertex.id) == active {
                        let point = center(vertex)
                        let end = CGPoint(x: point.x - width / 2, y: point.y)
                        let parentY = vertex.parentIndex.map { center(graph.vertices[$0]).y } ?? size.height / 2
                        let spread: CGFloat = vertex.parentIndex == nil ? 20 : 10
                        let offset = spread * tanh((end.y - parentY) / (pitch * 3))
                        let start = CGPoint(x: end.x - gap, y: parentY + offset)
                        var cable = Path()
                        cable.move(to: start)
                        cable.addCurve(
                            to: end,
                            control1: CGPoint(x: start.x + gap * 0.6, y: start.y),
                            control2: CGPoint(x: end.x - gap * 0.6, y: end.y)
                        )
                        let tint: Color = active ? .accentColor : .secondary.opacity(0.55)
                        context.stroke(cable, with: .color(tint), lineWidth: active ? 3 : 1.8)
                        for plug in [start, end] {
                            let socket = CGRect(x: plug.x - 3, y: plug.y - 3, width: 6, height: 6)
                            context.fill(Path(ellipseIn: socket), with: .color(tint))
                        }
                    }
                }
            }
            .accessibilityHidden(true)
            Image(systemName: "desktopcomputer")
                .font(.system(size: 30, weight: .medium))
                .foregroundStyle(.white)
                .frame(width: hostWidth, height: hostWidth)
                .background(Color.accentColor.gradient, in: .rect(cornerRadius: 16))
                .accessibilityLabel(R.L.TopologyView_HOST)
                .help(R.L.TopologyView_HOST)
                .position(x: inset + hostWidth / 2, y: size.height / 2)
            ForEach(graph.vertices) { vertex in
                TopologyGraphNode(
                    device: vertex.device,
                    selected: selection == vertex.id,
                    highlighted: path.contains(vertex.id)
                ) {
                    selection = selection == vertex.id ? nil : vertex.id
                }
                .frame(width: width, height: height)
                .opacity(model.matchesSearch(vertex.device) ? 1 : 0.32)
                .position(center(vertex))
            }
        }
        .frame(width: size.width, height: size.height)
    }
}
