import XCTest
@testable import GymBangerWCore

final class BeatPatternTests: XCTestCase {

    // MARK: - Initialization

    func testInitWithAccents() {
        let pattern = BeatPattern(accents: [.strong, .weak, .medium, .weak])
        XCTAssertEqual(pattern.accents, [.strong, .weak, .medium, .weak])
    }

    func testEmptyAccentsDefaultsToStrongBeat() {
        let pattern = BeatPattern(accents: [])
        XCTAssertEqual(pattern.accents, [.strong])
    }

    // MARK: - Standard Pattern

    func testStandardPatternForCommonTime() {
        let pattern = BeatPattern.standard(for: .common)
        XCTAssertEqual(pattern.count, 4)
        XCTAssertEqual(pattern.accents[0], .strong)
        XCTAssertEqual(pattern.accents[1], .weak)
        XCTAssertEqual(pattern.accents[2], .weak)
        XCTAssertEqual(pattern.accents[3], .weak)
    }

    func testStandardPatternForWaltz() {
        let pattern = BeatPattern.standard(for: .waltz)
        XCTAssertEqual(pattern.count, 3)
        XCTAssertEqual(pattern.accents[0], .strong)
        XCTAssertEqual(pattern.accents[1], .weak)
        XCTAssertEqual(pattern.accents[2], .weak)
    }

    func testStandardPatternForSixEight() {
        let pattern = BeatPattern.standard(for: .sixEight)
        XCTAssertEqual(pattern.count, 6)
        XCTAssertEqual(pattern.accents[0], .strong)
        for i in 1..<6 {
            XCTAssertEqual(pattern.accents[i], .weak)
        }
    }

    // MARK: - Alternating Pattern

    func testAlternatingPatternForCommonTime() {
        let pattern = BeatPattern.alternating(for: .common)
        XCTAssertEqual(pattern.count, 4)
        XCTAssertEqual(pattern.accents[0], .strong)
        XCTAssertEqual(pattern.accents[1], .medium)
        XCTAssertEqual(pattern.accents[2], .strong)
        XCTAssertEqual(pattern.accents[3], .medium)
    }

    func testAlternatingPatternForWaltz() {
        let pattern = BeatPattern.alternating(for: .waltz)
        XCTAssertEqual(pattern.count, 3)
        XCTAssertEqual(pattern.accents[0], .strong)
        XCTAssertEqual(pattern.accents[1], .medium)
        XCTAssertEqual(pattern.accents[2], .strong)
    }

    // MARK: - Count

    func testCount() {
        let pattern = BeatPattern(accents: [.strong, .weak, .weak])
        XCTAssertEqual(pattern.count, 3)
    }

    // MARK: - Accent at Index

    func testAccentAtValidIndex() {
        let pattern = BeatPattern(accents: [.strong, .weak, .medium])
        XCTAssertEqual(pattern.accent(at: 0), .strong)
        XCTAssertEqual(pattern.accent(at: 1), .weak)
        XCTAssertEqual(pattern.accent(at: 2), .medium)
    }

    func testAccentAtIndexWrapsAround() {
        let pattern = BeatPattern(accents: [.strong, .weak])
        XCTAssertEqual(pattern.accent(at: 2), .strong)
        XCTAssertEqual(pattern.accent(at: 3), .weak)
        XCTAssertEqual(pattern.accent(at: 4), .strong)
    }

    // MARK: - BeatAccent

    func testBeatAccentRawValues() {
        XCTAssertEqual(BeatAccent.silent.rawValue, 0)
        XCTAssertEqual(BeatAccent.weak.rawValue, 1)
        XCTAssertEqual(BeatAccent.medium.rawValue, 2)
        XCTAssertEqual(BeatAccent.strong.rawValue, 3)
    }

    func testBeatAccentCaseIterable() {
        XCTAssertEqual(BeatAccent.allCases.count, 4)
    }

    // MARK: - Equatable

    func testEquality() {
        let p1 = BeatPattern(accents: [.strong, .weak])
        let p2 = BeatPattern(accents: [.strong, .weak])
        XCTAssertEqual(p1, p2)
    }

    func testInequality() {
        let p1 = BeatPattern(accents: [.strong, .weak])
        let p2 = BeatPattern(accents: [.strong, .medium])
        XCTAssertNotEqual(p1, p2)
    }

    // MARK: - Codable

    func testCodableRoundTrip() throws {
        let original = BeatPattern(accents: [.strong, .medium, .weak, .silent])
        let data = try JSONEncoder().encode(original)
        let decoded = try JSONDecoder().decode(BeatPattern.self, from: data)
        XCTAssertEqual(original, decoded)
    }
}
