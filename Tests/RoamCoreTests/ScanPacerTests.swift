import XCTest
@testable import RoamCore

final class ScanPacerTests: XCTestCase {
    private let t0 = Date(timeIntervalSince1970: 1_000_000)
    private func at(_ seconds: TimeInterval) -> Date { t0.addingTimeInterval(seconds) }

    func testFirstScanNeedsNoWait() {
        XCTAssertEqual(ScanPacer().delay(now: at(0)), 0)
    }

    func testScanRightAfterAnotherWaitsTheFullGap() {
        var p = ScanPacer()
        p.noteScanned(at: at(0))
        XCTAssertEqual(p.delay(now: at(0)), ScanPacer.minimumGap)
    }

    func testWaitShrinksAsTimePasses() {
        var p = ScanPacer()
        p.noteScanned(at: at(0))
        XCTAssertEqual(p.delay(now: at(4)), ScanPacer.minimumGap - 4, accuracy: 0.001)
    }

    func testNoWaitOnceTheGapHasPassed() {
        var p = ScanPacer()
        p.noteScanned(at: at(0))
        XCTAssertEqual(p.delay(now: at(ScanPacer.minimumGap)), 0)
        XCTAssertEqual(p.delay(now: at(60)), 0)
    }

    /// macOS answers a scan asked for within 10 seconds of the previous one
    /// from its cache, which held only the first network.
    func testGapIsLongerThanTheSystemThrottle() {
        XCTAssertGreaterThan(ScanPacer.minimumGap, 10)
    }
}
