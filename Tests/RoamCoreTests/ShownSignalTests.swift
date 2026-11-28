import XCTest
@testable import RoamCore

final class ShownSignalTests: XCTestCase {
    private let seen = ["Upstairs": -34, "Downstairs": -60]

    /// The last scan can be minutes old; the live reading is not.
    func testConnectedNetworkShowsTheLiveReading() {
        XCTAssertEqual(shownSignal(of: "Upstairs", connectedTo: "Upstairs", liveRSSI: -81, seen: seen), -81)
    }

    func testOtherNetworksShowTheirLastScan() {
        XCTAssertEqual(shownSignal(of: "Downstairs", connectedTo: "Upstairs", liveRSSI: -81, seen: seen), -60)
    }

    func testConnectedNetworkNeverScannedStillShowsTheLiveReading() {
        XCTAssertEqual(shownSignal(of: "Attic", connectedTo: "Attic", liveRSSI: -50, seen: seen), -50)
    }

    func testUnscannedNetworkShowsNothing() {
        XCTAssertNil(shownSignal(of: "Attic", connectedTo: "Upstairs", liveRSSI: -81, seen: seen))
    }

    func testNotConnectedShowsTheLastScan() {
        XCTAssertEqual(shownSignal(of: "Upstairs", connectedTo: nil, liveRSSI: 0, seen: seen), -34)
    }
}
