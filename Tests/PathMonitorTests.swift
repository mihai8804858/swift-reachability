import Network
import Testing
@testable import SwiftReachability

struct PathMonitorTests {
    @Test func connectionStatus_whenPathIsNotSatisfied_shouldReturnDisconnected() {
        let path = MockPath(status: .unsatisfied, unsatisfiedReason: .cellularDenied)
        #if os(iOS)
        let mockTelephonyInfo = MockTelephonyInfo()
        let monitor = MockPathMonitor(telephonyNetworkInfo: mockTelephonyInfo, path: path)
        #else
        let monitor = MockPathMonitor(path: path)
        #endif
        let connectionStatus = monitor.connectionStatus(for: path)
        #expect(connectionStatus == .disconnected(.cellularDenied))
    }

    @Test func connectionStatus_whenPathIsSatisfied_whenThereIsWiredInterface_shouldReturnCorrectConnection() {
        let monitor = MockPathMonitor(path: MockPath())
        let path = MockPath(status: .satisfied, availableInterfaceTypes: .wiredEthernet)
        let connectionStatus = monitor.connectionStatus(for: path)
        #expect(connectionStatus == .connected(.wiredEthernet))
    }

    @Test func connectionStatus_whenPathIsSatisfied_whenThereIsLoopbackInterface_shouldReturnCorrectConnection() {
        let monitor = MockPathMonitor(path: MockPath())
        let path = MockPath(status: .satisfied, availableInterfaceTypes: .loopback)
        let connectionStatus = monitor.connectionStatus(for: path)
        #expect(connectionStatus == .connected(.loopback))
    }

    @Test func connectionStatus_whenPathIsSatisfied_whenThereIsWiFiInterface_shouldReturnCorrectConnection() {
        #if os(iOS)
        let mockTelephonyInfo = MockTelephonyInfo()
        let monitor = MockPathMonitor(telephonyNetworkInfo: mockTelephonyInfo, path: MockPath())
        #else
        let monitor = MockPathMonitor(path: MockPath())
        #endif
        let path = MockPath(status: .satisfied, availableInterfaceTypes: .wifi)
        let connectionStatus = monitor.connectionStatus(for: path)
        #expect(connectionStatus == .connected(.wifi))
    }

    #if os(iOS)
    @Test func connectionStatus_whenPathIsSatisfied_whenThereIsCellularInterface_shouldReturnCorrectConnection() {
        let mockTelephonyInfo = MockTelephonyInfo(type: .cellular4G)
        let monitor = MockPathMonitor(telephonyNetworkInfo: mockTelephonyInfo, path: MockPath())
        let path = MockPath(status: .satisfied, availableInterfaceTypes: .cellular)
        let connectionStatus = monitor.connectionStatus(for: path)
        #expect(connectionStatus == .connected(.cellular(.cellular4G)))
    }
    #endif

    @Test func connectionStatus_whenPathIsSatisfied_whenThereIsUnsupportedInterface_shouldReturnCorrectConnection() {
        #if os(iOS)
        let mockTelephonyInfo = MockTelephonyInfo()
        let monitor = MockPathMonitor(telephonyNetworkInfo: mockTelephonyInfo, path: MockPath())
        #else
        let monitor = MockPathMonitor(path: MockPath())
        #endif
        let path = MockPath(status: .satisfied, availableInterfaceTypes: .other)
        let connectionStatus = monitor.connectionStatus(for: path)
        #expect(connectionStatus == .connected(.unknown))
    }
}
