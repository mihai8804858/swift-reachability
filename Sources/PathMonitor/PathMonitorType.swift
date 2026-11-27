import Network
#if os(iOS)
import CoreTelephony
#endif

protocol PathMonitorType: Sendable {
    #if os(iOS)
    var telephonyNetworkInfo: TelephonyInfoType { get }
    #endif
    var path: PathType { get }

    func onPathUpdate(_ callback: @escaping @Sendable (PathType) -> Void)
    func start(queue: DispatchQueue)
    func cancel()
}

extension PathMonitorType {
    func connectionStatus(for path: PathType) -> ConnectionStatus {
        switch path.status {
        case .satisfied: .connected(connectionType(for: path))
        case .unsatisfied, .requiresConnection: .disconnected(path.unsatisfiedReason.disconnectedReason)
        @unknown default: .disconnected(path.unsatisfiedReason.disconnectedReason)
        }
    }

    func connectionType(for path: PathType) -> ConnectionType {
        if path.usesInterfaceType(.loopback) { return .loopback }
        if path.usesInterfaceType(.wiredEthernet) { return .wiredEthernet }
        if path.usesInterfaceType(.wifi) { return .wifi }
        #if os(iOS)
        if path.usesInterfaceType(.cellular) { return .cellular(telephonyNetworkInfo.cellularConnectionType) }
        #endif

        return .unknown
    }
}

/// Wraps `NWPathMonitor`, whose own `Sendable` conformance is only available on iOS 17 / macOS 14 and newer.
/// `NWPathMonitor` is thread-safe, so the wrapper can be marked `@unchecked Sendable`.
final class NetworkPathMonitor: PathMonitorType, @unchecked Sendable {
    private let monitor = NWPathMonitor()

    #if os(iOS)
    var telephonyNetworkInfo: TelephonyInfoType { CTTelephonyNetworkInfo() }
    #endif
    var path: PathType { monitor.currentPath }

    func onPathUpdate(_ callback: @escaping @Sendable (PathType) -> Void) {
        monitor.pathUpdateHandler = { callback($0) }
    }

    func start(queue: DispatchQueue) {
        monitor.start(queue: queue)
    }

    func cancel() {
        monitor.cancel()
    }
}
