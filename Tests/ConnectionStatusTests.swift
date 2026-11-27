import Testing
@testable import SwiftReachability

struct ConnectionStatusTests {
    @Test func isConnected_whenIsConnected_shouldReturnTrue() {
        let status = ConnectionStatus.connected(.wifi)
        #expect(status.isConnected)
    }

    @Test func isConnected_whenIsDisconnected_shouldReturnFalse() {
        let status = ConnectionStatus.disconnected(.wifiDenied)
        #expect(!status.isConnected)
    }

    @Test func connectionType_whenIsConnected_shouldReturnType() {
        let status = ConnectionStatus.connected(.wifi)
        #expect(status.connectionType == .wifi)
    }

    @Test func connectionType_whenIsDisconnected_shouldReturnNil() {
        let status = ConnectionStatus.disconnected(.localNetworkDenied)
        #expect(status.connectionType == nil)
    }

    @Test func isDisconnected_whenIsDisconnected_shouldReturnTrue() {
        let status = ConnectionStatus.disconnected(.cellularDenied)
        #expect(status.isDisconnected)
    }

    @Test func isDisconnected_whenIsConnected_shouldReturnFalse() {
        let status = ConnectionStatus.connected(.wiredEthernet)
        #expect(!status.isDisconnected)
    }

    @Test func disconnectedReason_whenIsDisconnected_shouldReturnReason() {
        let status = ConnectionStatus.disconnected(.cellularDenied)
        #expect(status.disconnectedReason == .cellularDenied)
    }

    @Test func disconnectedReason_whenIsConnected_shouldReturnNil() {
        let status = ConnectionStatus.connected(.loopback)
        #expect(status.disconnectedReason == nil)
    }
}
