import XCTest
@testable import Minimuxer

final class VPNEndpointSelectionTests: XCTestCase {
    func testSelectsSingleReachableEndpoint() {
        let endpoint = ReachableTunnelEndpoint(interfaceName: "utun4", ip: "10.7.0.1")
        XCTAssertEqual(ReachableTunnelEndpoint.unique(from: [endpoint]), endpoint)
    }

    func testDeduplicatesRepeatedObservationOfSameEndpoint() {
        let endpoint = ReachableTunnelEndpoint(interfaceName: "utun4", ip: "10.7.0.1")
        XCTAssertEqual(ReachableTunnelEndpoint.unique(from: [endpoint, endpoint]), endpoint)
    }

    func testRejectsSamePeerReachableThroughMultipleTunnels() {
        let first = ReachableTunnelEndpoint(interfaceName: "utun4", ip: "10.7.0.1")
        let second = ReachableTunnelEndpoint(interfaceName: "utun5", ip: "10.7.0.1")
        XCTAssertNil(ReachableTunnelEndpoint.unique(from: [first, second]))
    }

    func testRejectsMultipleReachablePeersOnOneTunnel() {
        let first = ReachableTunnelEndpoint(interfaceName: "utun4", ip: "10.7.0.1")
        let second = ReachableTunnelEndpoint(interfaceName: "utun4", ip: "10.7.0.2")
        XCTAssertNil(ReachableTunnelEndpoint.unique(from: [first, second]))
    }

    func testRejectsEmptyCandidateSet() {
        XCTAssertNil(ReachableTunnelEndpoint.unique(from: []))
    }
}


final class NetworkPathReadinessTests: XCTestCase {
    func testSatisfiedDefaultPathIsAcceptedWithoutInterfaceTypeRequirement() {
        let snapshot = NetworkPathObservation.Snapshot(
            generation: 1,
            observed: true,
            status: "satisfied"
        )

        XCTAssertTrue(snapshot.satisfied)
    }

    func testPathIsNotReadyBeforeFirstObservation() {
        let snapshot = NetworkPathObservation.Snapshot(
            generation: 1,
            observed: false,
            status: "unknown"
        )

        XCTAssertFalse(snapshot.satisfied)
    }

    func testUnsatisfiedSystemPathIsRejected() {
        let snapshot = NetworkPathObservation.Snapshot(
            generation: 1,
            observed: true,
            status: "unsatisfied"
        )

        XCTAssertFalse(snapshot.satisfied)
    }
}
