import LSUSDCore
import SwiftUI

struct TopologyGraphNode: View {
    let device: USBDevice
    let selected: Bool
    let highlighted: Bool
    let action: () -> Void

    private var title: String {
        guard device.product == "?" else { return device.product }
        return device.isHub ? R.L.Details_HUB : USBDisplayValue.text(device.vendor)
    }

    private var symbol: String {
        if device.isHub { return "point.3.connected.trianglepath.dotted" }
        if device.deviceNode != nil { return "terminal" }
        return switch device.deviceClass {
            case 1: "speaker.wave.2"
            case 8: "externaldrive"
            case 14: "video"
            default: "cable.connector"
        }
    }

    private var tint: Color {
        if highlighted { return .accentColor }
        return device.isHub ? .teal : .indigo
    }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 10)
        Button(action: action) {
            HStack(spacing: 7) {
                Image(systemName: symbol)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(tint)
                    .frame(width: 26, height: 26)
                    .background(tint.opacity(0.13), in: .rect(cornerRadius: 7))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 1) {
                    Text(verbatim: title)
                        .font(.system(size: 13, weight: .semibold))
                        .minimumScaleFactor(0.88)
                        .truncationMode(.middle)
                    HStack(spacing: 6) {
                        Text(verbatim: device.vidpid)
                            .monospaced()
                        Text(verbatim: USBDisplayValue.text(device.displaySpeed))
                    }
                    .font(.system(size: 10))
                    .foregroundStyle(.secondary)
                }
                .lineLimit(1)
            }
            .padding(.horizontal, 7)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            .background(shape.fill(.background).shadow(color: .black.opacity(0.12), radius: 3, y: 1))
            .overlay(shape.fill(tint.opacity(selected ? 0.15 : 0.035)))
            .overlay(shape.strokeBorder(tint.opacity(highlighted ? 1 : 0.42), lineWidth: selected ? 2 : 1))
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
        .help([device.product, device.vendor, device.vidpid, device.deviceNode].compactMap { $0 }.joined(separator: " · "))
        .copySerialPortContextMenu(for: device)
    }
}
