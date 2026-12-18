import LSUSDCore
import SwiftUI

struct TopologyGraphView: View {
    let graph: USBTopologyGraph
    @Binding var selection: USBDevice.ID?
    @State private var zoom: CGFloat?

    var body: some View {
        GeometryReader { proxy in
            let barHeight: CGFloat = 34
            let availableHeight = max(1, proxy.size.height - barHeight)
            let diagram = TopologyDiagram(
                graph: graph,
                path: graph.path(to: selection),
                selection: $selection,
                viewport: CGSize(width: proxy.size.width, height: availableHeight)
            )
            let size = diagram.size
            let fit = min(1.25, proxy.size.width / size.width, availableHeight / size.height)
            let scale = max(fit, zoom ?? fit)
            VStack(spacing: 0) {
                ScrollView([.horizontal, .vertical]) {
                    diagram
                        .frame(width: size.width, height: size.height)
                        .scaleEffect(scale)
                        .frame(width: size.width * scale, height: size.height * scale)
                        .frame(minWidth: proxy.size.width, minHeight: availableHeight)
                }
                .defaultScrollAnchor(.center, for: .alignment)
                .background(Color(nsColor: .underPageBackgroundColor))

                HStack(spacing: 10) {
                    Text(LocalizedDeviceCount.usb(graph.vertices.count))
                        .foregroundStyle(.secondary)
                    Spacer()
                    Button(R.L.TopologyView_ZOOM_OUT, systemImage: "minus.magnifyingglass") {
                        zoom = scale / 1.25 <= fit ? nil : scale / 1.25
                    }
                    .help(R.L.TopologyView_ZOOM_OUT)
                    .disabled(scale <= fit)
                    Text(Double(scale).formatted(.percent.precision(.fractionLength(0))))
                        .monospacedDigit()
                        .frame(minWidth: 42)
                    Button(R.L.TopologyView_ZOOM_IN, systemImage: "plus.magnifyingglass") {
                        zoom = min(3, scale * 1.25)
                    }
                    .help(R.L.TopologyView_ZOOM_IN)
                    .disabled(scale >= 3)
                    Button(R.L.TopologyView_FIT, systemImage: "arrow.up.left.and.arrow.down.right") {
                        zoom = nil
                    }
                    .help(R.L.TopologyView_FIT)
                }
                .labelStyle(.iconOnly)
                .buttonStyle(.borderless)
                .padding(.horizontal, 14)
                .frame(height: barHeight)
                .background(.bar)
            }
        }
    }
}
