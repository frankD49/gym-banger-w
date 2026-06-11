import XCTest
@testable import GymBangerWCore

final class MockEngineDelegate: MetronomeEngineDelegate {
    var tickedBeats: [(beat: Int, accent: BeatAccent)] = []
    var startCount = 0
    var stopCount = 0

    func metronomeEngine(_ engine: MetronomeEngine, didTickBeat beat: Int, accent: BeatAccent) {
        tickedBeats.append((beat: beat, accent: accent))
    }

    func metronomeEngineDidStart(_ engine: MetronomeEngine) {
        startCount += 1
    }

    func metronomeEngineDidStop(_ engine: MetronomeEngine) {
        stopCount += 1
    }
}

final class MetronomeEngineTests: XCTestCase {

    var engine: MetronomeEngine!
    var delegate: MockEngineDelegate!

    override func setUp() {
        super.setUp()
        engine = MetronomeEngine(metronome: Metronome(bpm: 120))
        delegate = MockEngineDelegate()
        engine.delegate = delegate
    }

    override func tearDown() {
        engine.stop()
        engine = nil
        delegate = nil
        super.tearDown()
    }

    // MARK: - Initial State

    func testInitialState() {
        XCTAssertFalse(engine.isRunning)
        XCTAssertEqual(engine.bpm, 120)
        XCTAssertEqual(engine.currentBeat, 0)
        XCTAssertEqual(engine.totalTickCount, 0)
    }

    // MARK: - Start / Stop

    func testStartSetsRunningState() {
        engine.start()
        XCTAssertTrue(engine.isRunning)
        XCTAssertEqual(delegate.startCount, 1)
    }

    func testStartFiresInitialTick() {
        engine.start()
        XCTAssertEqual(delegate.tickedBeats.count, 1)
        XCTAssertEqual(delegate.tickedBeats.first?.beat, 0)
        XCTAssertEqual(delegate.tickedBeats.first?.accent, .strong)
    }

    func testStartWhenAlreadyRunningDoesNothing() {
        engine.start()
        engine.start()
        XCTAssertEqual(delegate.startCount, 1)
        XCTAssertEqual(delegate.tickedBeats.count, 1)
    }

    func testStopClearsRunningState() {
        engine.start()
        engine.stop()
        XCTAssertFalse(engine.isRunning)
        XCTAssertEqual(delegate.stopCount, 1)
    }

    func testStopResetsCurrentBeat() {
        engine.start()
        engine.stop()
        XCTAssertEqual(engine.currentBeat, 0)
    }

    func testStopWhenNotRunningDoesNothing() {
        engine.stop()
        XCTAssertEqual(delegate.stopCount, 0)
    }

    // MARK: - Toggle

    func testToggleStartsWhenStopped() {
        engine.toggle()
        XCTAssertTrue(engine.isRunning)
        XCTAssertEqual(delegate.startCount, 1)
    }

    func testToggleStopsWhenRunning() {
        engine.start()
        engine.toggle()
        XCTAssertFalse(engine.isRunning)
        XCTAssertEqual(delegate.stopCount, 1)
    }

    // MARK: - BPM

    func testBPMGetterAndSetter() {
        engine.bpm = 90
        XCTAssertEqual(engine.bpm, 90)
    }

    func testUpdateBPMWhileStopped() {
        engine.updateBPM(140)
        XCTAssertEqual(engine.bpm, 140)
    }

    func testUpdateBPMWhileRunning() {
        engine.start()
        engine.updateBPM(180)
        XCTAssertEqual(engine.bpm, 180)
        XCTAssertTrue(engine.isRunning)
    }

    // MARK: - Time Signature

    func testTimeSignatureGetterAndSetter() {
        engine.timeSignature = .waltz
        XCTAssertEqual(engine.timeSignature, .waltz)
    }

    func testSettingTimeSignatureUpdatesBeatPattern() {
        engine.timeSignature = .waltz
        XCTAssertEqual(engine.beatPattern.count, 3)
    }

    // MARK: - Beat Pattern

    func testBeatPatternGetterAndSetter() {
        let pattern = BeatPattern(accents: [.strong, .medium, .weak, .silent])
        engine.beatPattern = pattern
        XCTAssertEqual(engine.beatPattern, pattern)
    }

    // MARK: - Expected Beat Calculation

    func testExpectedBeatAfterTicks() {
        // 4/4 time: beats cycle 0, 1, 2, 3, 0, 1, ...
        XCTAssertEqual(engine.expectedBeat(afterTicks: 0), 0)
        XCTAssertEqual(engine.expectedBeat(afterTicks: 1), 1)
        XCTAssertEqual(engine.expectedBeat(afterTicks: 4), 0)
        XCTAssertEqual(engine.expectedBeat(afterTicks: 7), 3)
    }

    func testExpectedBeatForWaltz() {
        engine.timeSignature = .waltz
        XCTAssertEqual(engine.expectedBeat(afterTicks: 0), 0)
        XCTAssertEqual(engine.expectedBeat(afterTicks: 3), 0)
        XCTAssertEqual(engine.expectedBeat(afterTicks: 5), 2)
    }

    // MARK: - Tick Count

    func testTickCountIncreasesOnStart() {
        engine.start()
        XCTAssertEqual(engine.totalTickCount, 1)
    }
}
