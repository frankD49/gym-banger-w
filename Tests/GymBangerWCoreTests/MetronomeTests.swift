import XCTest
@testable import GymBangerWCore

final class MetronomeTests: XCTestCase {

    // MARK: - Initialization

    func testDefaultInitialization() {
        let m = Metronome()
        XCTAssertEqual(m.bpm, 120)
        XCTAssertEqual(m.timeSignature, .common)
        XCTAssertFalse(m.isPlaying)
        XCTAssertEqual(m.currentBeat, 0)
    }

    func testCustomInitialization() {
        let m = Metronome(bpm: 80, timeSignature: .waltz, isPlaying: true)
        XCTAssertEqual(m.bpm, 80)
        XCTAssertEqual(m.timeSignature, .waltz)
        XCTAssertTrue(m.isPlaying)
    }

    func testCustomBeatPattern() {
        let pattern = BeatPattern(accents: [.strong, .medium, .weak])
        let m = Metronome(bpm: 100, timeSignature: .waltz, beatPattern: pattern)
        XCTAssertEqual(m.beatPattern, pattern)
    }

    // MARK: - BPM Clamping

    func testBPMClampedToMinimum() {
        let m = Metronome(bpm: 5)
        XCTAssertEqual(m.bpm, Metronome.minBPM)
    }

    func testBPMClampedToMaximum() {
        let m = Metronome(bpm: 500)
        XCTAssertEqual(m.bpm, Metronome.maxBPM)
    }

    func testBPMSetterClampsValue() {
        var m = Metronome(bpm: 100)
        m.bpm = 0
        XCTAssertEqual(m.bpm, Metronome.minBPM)
        m.bpm = 999
        XCTAssertEqual(m.bpm, Metronome.maxBPM)
    }

    // MARK: - Beat Advancement

    func testAdvanceBeat() {
        var m = Metronome()
        XCTAssertEqual(m.currentBeat, 0)
        m.advanceBeat()
        XCTAssertEqual(m.currentBeat, 1)
        m.advanceBeat()
        XCTAssertEqual(m.currentBeat, 2)
        m.advanceBeat()
        XCTAssertEqual(m.currentBeat, 3)
    }

    func testAdvanceBeatWrapsAround() {
        var m = Metronome(timeSignature: .common) // 4 beats
        m.advanceBeat() // 1
        m.advanceBeat() // 2
        m.advanceBeat() // 3
        m.advanceBeat() // wraps to 0
        XCTAssertEqual(m.currentBeat, 0)
    }

    func testAdvanceBeatWrapsForWaltz() {
        var m = Metronome(timeSignature: .waltz) // 3 beats
        m.advanceBeat() // 1
        m.advanceBeat() // 2
        m.advanceBeat() // wraps to 0
        XCTAssertEqual(m.currentBeat, 0)
    }

    func testResetBeat() {
        var m = Metronome()
        m.advanceBeat()
        m.advanceBeat()
        XCTAssertEqual(m.currentBeat, 2)
        m.resetBeat()
        XCTAssertEqual(m.currentBeat, 0)
    }

    // MARK: - Beat Interval

    func testBeatIntervalAt120BPM() {
        let m = Metronome(bpm: 120)
        XCTAssertEqual(m.beatInterval, 0.5, accuracy: 0.001)
    }

    func testBeatIntervalAt60BPM() {
        let m = Metronome(bpm: 60)
        XCTAssertEqual(m.beatInterval, 1.0, accuracy: 0.001)
    }

    func testBeatIntervalAt180BPM() {
        let m = Metronome(bpm: 180)
        XCTAssertEqual(m.beatInterval, 1.0 / 3.0, accuracy: 0.001)
    }

    // MARK: - Downbeat

    func testIsOnDownbeatInitially() {
        let m = Metronome()
        XCTAssertTrue(m.isOnDownbeat)
    }

    func testIsNotOnDownbeatAfterAdvance() {
        var m = Metronome()
        m.advanceBeat()
        XCTAssertFalse(m.isOnDownbeat)
    }

    func testIsOnDownbeatAfterFullMeasure() {
        var m = Metronome(timeSignature: .waltz) // 3 beats
        m.advanceBeat()
        m.advanceBeat()
        m.advanceBeat()
        XCTAssertTrue(m.isOnDownbeat)
    }

    // MARK: - Current Accent

    func testCurrentAccentOnDownbeat() {
        let m = Metronome()
        XCTAssertEqual(m.currentAccent, .strong)
    }

    func testCurrentAccentOnWeakBeat() {
        var m = Metronome()
        m.advanceBeat()
        XCTAssertEqual(m.currentAccent, .weak)
    }

    // MARK: - Increment / Decrement BPM

    func testIncrementBPM() {
        var m = Metronome(bpm: 100)
        m.incrementBPM(by: 5)
        XCTAssertEqual(m.bpm, 105)
    }

    func testDecrementBPM() {
        var m = Metronome(bpm: 100)
        m.decrementBPM(by: 10)
        XCTAssertEqual(m.bpm, 90)
    }

    func testIncrementBPMClampsToMax() {
        var m = Metronome(bpm: 298)
        m.incrementBPM(by: 10)
        XCTAssertEqual(m.bpm, Metronome.maxBPM)
    }

    func testDecrementBPMClampsToMin() {
        var m = Metronome(bpm: 25)
        m.decrementBPM(by: 10)
        XCTAssertEqual(m.bpm, Metronome.minBPM)
    }

    func testIncrementByDefaultIsOne() {
        var m = Metronome(bpm: 100)
        m.incrementBPM()
        XCTAssertEqual(m.bpm, 101)
    }

    func testDecrementByDefaultIsOne() {
        var m = Metronome(bpm: 100)
        m.decrementBPM()
        XCTAssertEqual(m.bpm, 99)
    }

    // MARK: - Codable

    func testCodableRoundTrip() throws {
        let original = Metronome(bpm: 140, timeSignature: .waltz)
        let data = try JSONEncoder().encode(original)
        let decoded = try JSONDecoder().decode(Metronome.self, from: data)
        XCTAssertEqual(decoded.bpm, 140)
        XCTAssertEqual(decoded.timeSignature, .waltz)
    }
}
