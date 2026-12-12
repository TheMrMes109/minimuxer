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
        let wireGuard = ReachableTunnelEndpoint(interfaceName: "utun4", ip: "10.7.0.1")
        let secondTunnel = ReachableTunnelEndpoint(interfaceName: "utun5", ip: "10.7.0.1")

        XCTAssertNil(ReachableTunnelEndpoint.unique(from: [wireGuard, secondTunnel]))
    }

    func testRejectsMultipleReachablePeersOnOneTunnel() {
        let firstPeer = ReachableTunnelEndpoint(interfaceName: "utun4", ip: "10.7.0.1")
        let secondPeer = ReachableTunnelEndpoint(interfaceName: "utun4", ip: "10.7.0.2")

        XCTAssertNil(ReachableTunnelEndpoint.unique(from: [firstPeer, secondPeer]))
    }

    func testRejectsEmptyCandidateSet() {
        XCTAssertNil(ReachableTunnelEndpoint.unique(from: []))
    }
}
