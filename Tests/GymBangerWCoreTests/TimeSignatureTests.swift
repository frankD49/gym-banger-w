import XCTest
@testable import GymBangerWCore

final class TimeSignatureTests: XCTestCase {

    // MARK: - Initialization

    func testDefaultInitialization() {
        let ts = TimeSignature(beatsPerMeasure: 4, noteValue: 4)
        XCTAssertEqual(ts.beatsPerMeasure, 4)
        XCTAssertEqual(ts.noteValue, 4)
    }

    func testBeatsPerMeasureClampsToMinimum() {
        let ts = TimeSignature(beatsPerMeasure: 0, noteValue: 4)
        XCTAssertEqual(ts.beatsPerMeasure, 1)
    }

    func testBeatsPerMeasureClampsToMaximum() {
        let ts = TimeSignature(beatsPerMeasure: 20, noteValue: 4)
        XCTAssertEqual(ts.beatsPerMeasure, 16)
    }

    func testInvalidNoteValueDefaultsToQuarter() {
        let ts = TimeSignature(beatsPerMeasure: 4, noteValue: 3)
        XCTAssertEqual(ts.noteValue, 4)
    }

    func testValidNoteValues() {
        let validValues = [1, 2, 4, 8, 16]
        for value in validValues {
            let ts = TimeSignature(beatsPerMeasure: 4, noteValue: value)
            XCTAssertEqual(ts.noteValue, value, "Note value \(value) should be accepted")
        }
    }

    // MARK: - Static Presets

    func testCommonTimeSignature() {
        let ts = TimeSignature.common
        XCTAssertEqual(ts.beatsPerMeasure, 4)
        XCTAssertEqual(ts.noteValue, 4)
    }

    func testWaltzTimeSignature() {
        let ts = TimeSignature.waltz
        XCTAssertEqual(ts.beatsPerMeasure, 3)
        XCTAssertEqual(ts.noteValue, 4)
    }

    func testSixEightTimeSignature() {
        let ts = TimeSignature.sixEight
        XCTAssertEqual(ts.beatsPerMeasure, 6)
        XCTAssertEqual(ts.noteValue, 8)
    }

    // MARK: - Description

    func testDescription() {
        let ts = TimeSignature(beatsPerMeasure: 3, noteValue: 4)
        XCTAssertEqual(ts.description, "3/4")
    }

    // MARK: - Equatable

    func testEquality() {
        let ts1 = TimeSignature(beatsPerMeasure: 4, noteValue: 4)
        let ts2 = TimeSignature(beatsPerMeasure: 4, noteValue: 4)
        XCTAssertEqual(ts1, ts2)
    }

    func testInequality() {
        let ts1 = TimeSignature(beatsPerMeasure: 4, noteValue: 4)
        let ts2 = TimeSignature(beatsPerMeasure: 3, noteValue: 4)
        XCTAssertNotEqual(ts1, ts2)
    }

    // MARK: - Codable

    func testCodableRoundTrip() throws {
        let original = TimeSignature(beatsPerMeasure: 6, noteValue: 8)
        let data = try JSONEncoder().encode(original)
        let decoded = try JSONDecoder().decode(TimeSignature.self, from: data)
        XCTAssertEqual(original, decoded)
    }
}
