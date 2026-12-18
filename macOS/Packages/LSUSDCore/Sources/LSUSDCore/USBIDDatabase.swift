import Foundation

struct USBIDDatabase: Sendable {
    private final class BundleToken {}

    static let bundled: Self = {
        #if SWIFT_PACKAGE
        let bundle = Bundle.module
        #else
        let bundle = Bundle(for: BundleToken.self)
        #endif
        guard let url = bundle.url(forResource: "usb", withExtension: "ids"),
              let data = try? Data(contentsOf: url) else { return Self("") }

        // Some unrelated HID descriptions in usb.ids contain invalid UTF-8.
        return Self(String(decoding: data, as: UTF8.self))
    }()

    private var vendors: [UInt16: String] = [:]
    private var products: [UInt16: [UInt16: String]] = [:]

    init(_ text: String) {
        var vendorID: UInt16?
        for line in text.split(whereSeparator: \.isNewline) {
            guard !line.hasPrefix("#"), !line.hasPrefix("\t\t") else { continue }
            let isProduct = line.hasPrefix("\t")
            let entry = isProduct ? line.dropFirst() : line
            if !isProduct { vendorID = nil }
            guard entry.dropFirst(4).hasPrefix("  "),
                  let id = UInt16(entry.prefix(4), radix: 16) else { continue }
            let name = entry.dropFirst(6).trimmingCharacters(in: .whitespaces)
            guard !name.isEmpty else { continue }

            if isProduct {
                guard let vendorID else { continue }
                products[vendorID, default: [:]][id] = name
            } else {
                vendorID = id
                vendors[id] = name
            }
        }
    }

    func names(vendorID: UInt16, productID: UInt16, vendor: String, product: String) -> (vendor: String, product: String) {
        let missingProduct = product == "?" || product == "IOUSBHostDevice"
        return (
            vendor == "?" ? vendors[vendorID] ?? vendor : vendor,
            missingProduct ? products[vendorID]?[productID] ?? product : product
        )
    }
}
