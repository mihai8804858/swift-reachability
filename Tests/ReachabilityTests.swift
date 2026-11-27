import Testing
@preconcurrency import Combine
#if os(iOS)
import CoreTelephony
#endif
@testable import SwiftReachability

@Suite(.timeLimit(.minutes(1)))
struct ReachabilityTests {
    // MARK: - Helpers

    private func makeMonitor(path: MockPath) -> MockPathMonitor {
        #if os(iOS)
        MockPathMonitor(telephonyNetworkInfo: MockTelephonyInfo(), path: path)
        #else
        MockPathMonitor(path: path)
        #endif
    }

    /// Monitor whose telephony info reports 4G, so switching to a cellular path yields `expectedChangedStatus`.
    private func makeStatusChangeMonitor(path: MockPath) -> MockPathMonitor {
        #if os(iOS)
        MockPathMonitor(telephonyNetworkInfo: MockTelephonyInfo(type: .cellular4G), path: path)
        #else
        MockPathMonitor(path: path)
        #endif
    }

    private func makeReachability(monitor: MockPathMonitor) async -> Reachability {
        let reachability = Reachability(monitor: monitor)
        await Task.yield()
        return reachability
    }

    /// Waits until the observer is subscribed, then sends the given paths to the monitor.
    private func send(_ paths: MockPath..., to monitor: MockPathMonitor) async throws {
        try await Task.sleep(for: .seconds(1))
        for path in paths {
            monitor.onPathUpdateCheck.argument?(path)
        }
    }

    private var changedPath: MockPath {
        #if os(iOS)
        MockPath(status: .satisfied, availableInterfaceTypes: .cellular)
        #else
        MockPath(status: .satisfied, availableInterfaceTypes: .wiredEthernet)
        #endif
    }

    private var expectedChangedStatus: ConnectionStatus {
        #if os(iOS)
        .connected(.cellular(.cellular4G))
        #else
        .connected(.wiredEthernet)
        #endif
    }

    // MARK: - Current values

    @Test func isExpensive_shouldReturnCorrectValue() async {
        let monitor = makeMonitor(path: MockPath(status: .satisfied, isExpensive: true))
        let reachability = await makeReachability(monitor: monitor)
        #expect(await reachability.isExpensive)
    }

    @Test func isConstrained_shouldReturnCorrectValue() async {
        let monitor = makeMonitor(path: MockPath(status: .satisfied, isConstrained: true))
        let reachability = await makeReachability(monitor: monitor)
        #expect(await reachability.isConstrained)
    }

    @Test func status_shouldReturnConnectionStatus() async {
        let monitor = makeMonitor(path: MockPath(status: .satisfied, availableInterfaceTypes: .wifi))
        let reachability = await makeReachability(monitor: monitor)
        #expect(await reachability.status == ConnectionStatus.connected(.wifi))
    }

    // MARK: - Status changes

    @Test func changes_whenConnectionStatusChanges_shouldNotify() async throws {
        let path = MockPath(status: .satisfied, availableInterfaceTypes: .wifi)
        let monitor = makeStatusChangeMonitor(path: path)
        let reachability = await makeReachability(monitor: monitor)
        let received = Task { await reachability.changes().first { _ in true } }
        try await send(changedPath, to: monitor)
        #expect(await received.value == expectedChangedStatus)
    }

    @Test func changesPublisher_whenConnectionStatusChanges_shouldNotify() async throws {
        let path = MockPath(status: .satisfied, availableInterfaceTypes: .wifi)
        let monitor = makeStatusChangeMonitor(path: path)
        let reachability = await makeReachability(monitor: monitor)
        let received = Task { await reachability.changesPublisher().values.first { _ in true } }
        try await send(changedPath, to: monitor)
        #expect(await received.value == expectedChangedStatus)
    }

    @Test func changes_whenConnectionStatusDidNotChange_shouldNotNotify() async throws {
        let path = MockPath(status: .satisfied, availableInterfaceTypes: .wifi)
        let monitor = makeStatusChangeMonitor(path: path)
        let reachability = await makeReachability(monitor: monitor)
        let received = Task { await reachability.changes().first { _ in true } }
        let unchangedPath = MockPath(status: .satisfied, availableInterfaceTypes: .wifi)
        try await send(unchangedPath, changedPath, to: monitor)
        #expect(await received.value == expectedChangedStatus)
    }

    @Test func changesPublisher_whenConnectionStatusDidNotChange_shouldNotNotify() async throws {
        let path = MockPath(status: .satisfied, availableInterfaceTypes: .wifi)
        let monitor = makeStatusChangeMonitor(path: path)
        let reachability = await makeReachability(monitor: monitor)
        let received = Task { await reachability.changesPublisher().values.first { _ in true } }
        let unchangedPath = MockPath(status: .satisfied, availableInterfaceTypes: .wifi)
        try await send(unchangedPath, changedPath, to: monitor)
        #expect(await received.value == expectedChangedStatus)
    }

    // MARK: - Cost changes

    @Test func expensiveChanges_whenCostChanges_shouldNotify() async throws {
        let monitor = makeMonitor(path: MockPath(status: .satisfied, isExpensive: true))
        let reachability = await makeReachability(monitor: monitor)
        let received = Task { await reachability.expensiveChanges().first { _ in true } }
        try await send(MockPath(status: .satisfied, isExpensive: false), to: monitor)
        #expect(await received.value == false)
    }

    @Test func expensiveChangesPublisher_whenCostChanges_shouldNotify() async throws {
        let monitor = makeMonitor(path: MockPath(status: .satisfied, isExpensive: true))
        let reachability = await makeReachability(monitor: monitor)
        let received = Task { await reachability.expensiveChangesPublisher().values.first { _ in true } }
        try await send(MockPath(status: .satisfied, isExpensive: false), to: monitor)
        #expect(await received.value == false)
    }

    // MARK: - Restriction changes

    @Test func constrainedChanges_whenRestrictionsChanges_shouldNotify() async throws {
        let monitor = makeMonitor(path: MockPath(status: .satisfied, isConstrained: true))
        let reachability = await makeReachability(monitor: monitor)
        let received = Task { await reachability.constrainedChanges().first { _ in true } }
        try await send(MockPath(status: .satisfied, isConstrained: false), to: monitor)
        #expect(await received.value == false)
    }

    @Test func constrainedChangesPublisher_whenRestrictionsChanges_shouldNotify() async throws {
        let monitor = makeMonitor(path: MockPath(status: .satisfied, isConstrained: true))
        let reachability = await makeReachability(monitor: monitor)
        let received = Task { await reachability.constrainedChangesPublisher().values.first { _ in true } }
        try await send(MockPath(status: .satisfied, isConstrained: false), to: monitor)
        #expect(await received.value == false)
    }
}
