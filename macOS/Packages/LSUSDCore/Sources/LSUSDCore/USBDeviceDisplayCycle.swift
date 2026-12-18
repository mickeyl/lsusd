public enum USBDeviceDisplayState: Hashable, Sendable {
    case unchanged
    case added
    case removed
}

public struct USBDeviceDisplayItem: Identifiable, Hashable, Sendable {
    public var id: some Hashable & Sendable { device.displayIdentity }
    public let device: USBDevice
    public let state: USBDeviceDisplayState

    public init(
        device: USBDevice,
        state: USBDeviceDisplayState
    ) {
        self.device = device
        self.state = state
    }
}

public struct USBDeviceDisplayCycle: Sendable {
    private var baselineIdentities: Set<USBDeviceDisplayIdentity> = []
    private var currentIdentities: Set<USBDeviceDisplayIdentity> = []
    private var knownDevices: [USBDeviceDisplayIdentity: USBDevice] = [:]
    private var orderedIdentities: [USBDeviceDisplayIdentity] = []

    public init(devices: [USBDevice] = []) {
        reset(to: devices)
    }

    public var devices: [USBDevice] {
        orderedIdentities.compactMap { knownDevices[$0] }
    }

    public var items: [USBDeviceDisplayItem] {
        items(for: devices)
    }

    public func items(for visibleDevices: [USBDevice]) -> [USBDeviceDisplayItem] {
        // Retained and live rows can share a registry ID when USB metadata changes.
        visibleDevices.compactMap { visibleDevice in
            let identity = visibleDevice.displayIdentity
            guard let device = knownDevices[identity] else { return nil }
            let state: USBDeviceDisplayState
            if !currentIdentities.contains(identity) {
                state = .removed
            } else if !baselineIdentities.contains(identity) {
                state = .added
            } else {
                state = .unchanged
            }
            return USBDeviceDisplayItem(device: device, state: state)
        }
    }

    public mutating func reset(to devices: [USBDevice]) {
        knownDevices = [:]
        orderedIdentities = []
        updateKnownDevices(with: devices)
        baselineIdentities = Set(devices.map(\.displayIdentity))
        currentIdentities = baselineIdentities
    }

    public mutating func update(with devices: [USBDevice]) {
        updateKnownDevices(with: devices)
        currentIdentities = Set(devices.map(\.displayIdentity))
    }

    private mutating func updateKnownDevices(with devices: [USBDevice]) {
        for device in devices {
            let identity = device.displayIdentity
            if knownDevices[identity] == nil {
                orderedIdentities.append(identity)
            }
            knownDevices[identity] = device
        }
    }
}

private enum USBDeviceDisplayIdentity: Hashable, Sendable {
    case location(
        id: UInt32,
        vendorID: UInt16,
        productID: UInt16,
        serial: String?,
        deviceNode: String?
    )
    case registry(USBDevice.ID)
}

private extension USBDevice {
    var displayIdentity: USBDeviceDisplayIdentity {
        guard let locationID else { return .registry(id) }
        return .location(
            id: locationID,
            vendorID: vendorID,
            productID: productID,
            serial: serial == "?" ? nil : serial,
            deviceNode: isSerialPort ? deviceNode : nil
        )
    }
}
