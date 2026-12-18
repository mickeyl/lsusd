import Testing
@testable import LSUSDCore

struct USBIDDatabaseTests {
    @Test func resolvesUnnamedHubFromBundledDatabase() {
        let names = USBIDDatabase.bundled.names(
            vendorID: 0x0451, productID: 0x8142, vendor: "?", product: "?"
        )
        #expect(names.vendor == "Texas Instruments, Inc.")
        #expect(names.product == "TUSB8041 4-Port Hub")
    }

    @Test func fillsOnlyMissingFieldsAndScopesProductsToVendors() {
        let database = USBIDDatabase("""
        1234  First
        \t00ab  Device
        \t\t00ab  Interface
        5678  Second
        # Comment
        \t00ab  Other device
        C 01  Audio
        \t00ab  Unrelated class
        """)
        let first = database.names(vendorID: 0x1234, productID: 0xab, vendor: "Reported", product: "IOUSBHostDevice")
        #expect(first.vendor == "Reported")
        #expect(first.product == "Device")
        let second = database.names(vendorID: 0x5678, productID: 0xab, vendor: "?", product: "Custom")
        #expect(second.vendor == "Second")
        #expect(second.product == "Custom")
        #expect(database.names(vendorID: 0x5678, productID: 0xab, vendor: "?", product: "?").product == "Other device")
        let unknown = database.names(vendorID: 0x1111, productID: 0xab, vendor: "?", product: "?")
        #expect(unknown.vendor == "?")
        #expect(unknown.product == "?")
    }
}
