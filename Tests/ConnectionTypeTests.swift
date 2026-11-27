import Testing
@testable import SwiftReachability

struct ConnectionTypeTests {
    #if os(iOS)
    private static let cellularTypes: [ConnectionType] = [
        .cellular(.cellular5G),
        .cellular(.cellular4G),
        .cellular(.cellular3G),
        .cellular(.cellular2G),
        .cellular(.other)
    ]
    #else
    private static let cellularTypes: [ConnectionType] = []
    #endif

    @Test func isWifi_shouldReturnCorrectValue() {
        #expect(ConnectionType.wifi.isWifi)
        for type in Self.cellularTypes {
            #expect(!type.isWifi)
        }
        #expect(!ConnectionType.wiredEthernet.isWifi)
        #expect(!ConnectionType.loopback.isWifi)
        #expect(!ConnectionType.unknown.isWifi)
    }

    #if os(iOS)
    @Test func isCellular_shouldReturnCorrectValue() {
        #expect(!ConnectionType.wiredEthernet.isCellular)
        #expect(!ConnectionType.wifi.isCellular)
        #expect(!ConnectionType.loopback.isCellular)
        #expect(!ConnectionType.unknown.isCellular)
        for type in Self.cellularTypes {
            #expect(type.isCellular)
        }
    }
    #endif

    @Test func isWiredEthernet_shouldReturnCorrectValue() {
        #expect(ConnectionType.wiredEthernet.isWiredEthernet)
        #expect(!ConnectionType.wifi.isWiredEthernet)
        #expect(!ConnectionType.loopback.isWiredEthernet)
        #expect(!ConnectionType.unknown.isWiredEthernet)
        for type in Self.cellularTypes {
            #expect(!type.isWiredEthernet)
        }
    }

    @Test func isLoopback_shouldReturnCorrectValue() {
        #expect(ConnectionType.loopback.isLoopback)
        #expect(!ConnectionType.wifi.isLoopback)
        #expect(!ConnectionType.wiredEthernet.isLoopback)
        #expect(!ConnectionType.unknown.isLoopback)
        for type in Self.cellularTypes {
            #expect(!type.isLoopback)
        }
    }

    @Test func isUnknown_shouldReturnCorrectValue() {
        #expect(ConnectionType.unknown.isUnknown)
        #expect(!ConnectionType.wifi.isUnknown)
        #expect(!ConnectionType.wiredEthernet.isUnknown)
        #expect(!ConnectionType.loopback.isUnknown)
        for type in Self.cellularTypes {
            #expect(!type.isUnknown)
        }
    }
}
