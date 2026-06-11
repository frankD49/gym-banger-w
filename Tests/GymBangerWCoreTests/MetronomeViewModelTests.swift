import XCTest
@testable import GymBangerWCore

final class MetronomeViewModelTests: XCTestCase {

    var viewModel: MetronomeViewModel!
    var mockHaptic: MockHapticProvider!

    override func setUp() {
        super.setUp()
        mockHaptic = MockHapticProvider()
        viewModel = MetronomeViewModel(bpm: 120, timeSignature: .common, hapticProvider: mockHaptic)
    }

    override func tearDown() {
        viewModel.stopPlayback()
        viewModel = nil
        mockHaptic = nil
        super.tearDown()
    }

    // MARK: - Initial State

    func testInitialBPM() {
        XCTAssertEqual(viewModel.bpm, 120)
    }

    func testInitialPlayingState() {
        XCTAssertFalse(viewModel.isPlaying)
    }

    func testInitialCurrentBeat() {
        XCTAssertEqual(viewModel.currentBeat, 0)
    }

    func testInitialTimeSignature() {
        XCTAssertEqual(viewModel.timeSignature, .common)
    }

    func testInitialBeatPattern() {
        XCTAssertEqual(viewModel.beatPattern, BeatPattern.standard(for: .common))
    }

    // MARK: - Computed Properties

    func testBeatsPerMeasure() {
        XCTAssertEqual(viewModel.beatsPerMeasure, 4)
    }

    func testBeatInterval() {
        XCTAssertEqual(viewModel.beatInterval, 0.5, accuracy: 0.001)
    }

    func testFormattedBPM() {
        XCTAssertEqual(viewModel.formattedBPM, "120 BPM")
    }

    func testTimeSignatureDescription() {
        XCTAssertEqual(viewModel.timeSignatureDescription, "4/4")
    }

    // MARK: - BPM Control

    func testIncreaseBPM() {
        viewModel.increaseBPM(by: 10)
        XCTAssertEqual(viewModel.bpm, 130)
    }

    func testDecreaseBPM() {
        viewModel.decreaseBPM(by: 10)
        XCTAssertEqual(viewModel.bpm, 110)
    }

    func testIncreaseBPMClampsToMax() {
        viewModel.increaseBPM(by: 500)
        XCTAssertEqual(viewModel.bpm, Metronome.maxBPM)
    }

    func testDecreaseBPMClampsToMin() {
        viewModel.decreaseBPM(by: 500)
        XCTAssertEqual(viewModel.bpm, Metronome.minBPM)
    }

    func testSetBPM() {
        viewModel.setBPM(90)
        XCTAssertEqual(viewModel.bpm, 90)
    }

    func testSetBPMClamps() {
        viewModel.setBPM(0)
        XCTAssertEqual(viewModel.bpm, Metronome.minBPM)
        viewModel.setBPM(999)
        XCTAssertEqual(viewModel.bpm, Metronome.maxBPM)
    }

    func testIncreaseBPMDefaultStep() {
        viewModel.increaseBPM()
        XCTAssertEqual(viewModel.bpm, 121)
    }

    func testDecreaseBPMDefaultStep() {
        viewModel.decreaseBPM()
        XCTAssertEqual(viewModel.bpm, 119)
    }

    // MARK: - Time Signature

    func testSetTimeSignature() {
        viewModel.setTimeSignature(.waltz)
        XCTAssertEqual(viewModel.timeSignature, .waltz)
        XCTAssertEqual(viewModel.beatsPerMeasure, 3)
    }

    func testSetTimeSignatureUpdatesBeatPattern() {
        viewModel.setTimeSignature(.waltz)
        XCTAssertEqual(viewModel.beatPattern, BeatPattern.standard(for: .waltz))
    }

    func testSetTimeSignatureToSixEight() {
        viewModel.setTimeSignature(.sixEight)
        XCTAssertEqual(viewModel.timeSignature, .sixEight)
        XCTAssertEqual(viewModel.beatsPerMeasure, 6)
    }

    // MARK: - Beat Pattern

    func testSetBeatPattern() {
        let pattern = BeatPattern(accents: [.strong, .medium, .medium, .weak])
        viewModel.setBeatPattern(pattern)
        XCTAssertEqual(viewModel.beatPattern, pattern)
    }

    // MARK: - Custom Initialization

    func testCustomBPMInitialization() {
        let vm = MetronomeViewModel(bpm: 80)
        XCTAssertEqual(vm.bpm, 80)
        XCTAssertEqual(vm.formattedBPM, "80 BPM")
    }

    func testCustomTimeSignatureInitialization() {
        let vm = MetronomeViewModel(timeSignature: .waltz)
        XCTAssertEqual(vm.timeSignature, .waltz)
        XCTAssertEqual(vm.beatsPerMeasure, 3)
        XCTAssertEqual(vm.timeSignatureDescription, "3/4")
    }

    func testFormattedBPMUpdatesAfterChange() {
        viewModel.setBPM(60)
        XCTAssertEqual(viewModel.formattedBPM, "60 BPM")
    }

    func testBeatIntervalUpdatesAfterBPMChange() {
        viewModel.setBPM(60)
        XCTAssertEqual(viewModel.beatInterval, 1.0, accuracy: 0.001)
    }
}
