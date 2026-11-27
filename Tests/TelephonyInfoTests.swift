#if os(iOS)
import Testing
import CoreTelephony
@testable import SwiftReachability

struct TelephonyInfoTests {
    @Test func currentRadioAccessTechnologies_whenServiceTechnologyAreMissing_shouldReturnEmptySet() {
        let info = MockTelephonyInfo()
        let technologies = info.currentRadioAccessTechnologies
        #expect(technologies.isEmpty)
    }

    @Test func currentRadioAccessTechnologies_whenServiceTechnologyArePresent_shouldReturnCorrectValues() {
        let info = MockTelephonyInfo(technologies: [
            "4G": CTRadioAccessTechnologyLTE,
            "3G": CTRadioAccessTechnologyeHRPD
        ])
        let technologies = info.currentRadioAccessTechnologies
        #expect(technologies == [
            CTRadioAccessTechnologyLTE,
            CTRadioAccessTechnologyeHRPD
        ])
    }

    @Test func cellularConnectionType_when5GIsSupported_shouldReturn5G() {
        let info = MockTelephonyInfo(technologies: [
            "5G": CTRadioAccessTechnologyNR,
            "4G": CTRadioAccessTechnologyLTE,
            "3G": CTRadioAccessTechnologyWCDMA,
            "2G": CTRadioAccessTechnologyGPRS
        ])
        let cellularConnectionType = info.cellularConnectionType
        #expect(cellularConnectionType == .cellular5G)
    }

    @Test func cellularConnectionType_when4GIsSupported_shouldReturn4G() {
        let info = MockTelephonyInfo(technologies: [
            "4G": CTRadioAccessTechnologyLTE,
            "3G": CTRadioAccessTechnologyWCDMA,
            "2G": CTRadioAccessTechnologyGPRS
        ])
        let cellularConnectionType = info.cellularConnectionType
        #expect(cellularConnectionType == .cellular4G)
    }

    @Test func cellularConnectionType_when3GIsSupported_shouldReturn3G() {
        let info = MockTelephonyInfo(technologies: [
            "3G": CTRadioAccessTechnologyWCDMA,
            "2G": CTRadioAccessTechnologyGPRS
        ])
        let cellularConnectionType = info.cellularConnectionType
        #expect(cellularConnectionType == .cellular3G)
    }

    @Test func cellularConnectionType_when2GIsSupported_shouldReturn2G() {
        let info = MockTelephonyInfo(technologies: [
            "2G": CTRadioAccessTechnologyGPRS
        ])
        let cellularConnectionType = info.cellularConnectionType
        #expect(cellularConnectionType == .cellular2G)
    }

    @Test func cellularConnectionType_whenNoneIsSupported_shouldReturnOther() {
        let info = MockTelephonyInfo(technologies: [:])
        let cellularConnectionType = info.cellularConnectionType
        #expect(cellularConnectionType == .other)
    }
}
#endif
