import Foundation

/// Observable view model that bridges the MetronomeEngine to SwiftUI views.
public final class MetronomeViewModel: ObservableObject {
    @Published public var bpm: Int
    @Published public var isPlaying: Bool = false
    @Published public var currentBeat: Int = 0
    @Published public var timeSignature: TimeSignature
    @Published public var beatPattern: BeatPattern

    private let engine: MetronomeEngine
    private let hapticProvider: HapticFeedbackProvider?

    public var beatsPerMeasure: Int {
        timeSignature.beatsPerMeasure
    }

    public var beatInterval: TimeInterval {
        60.0 / Double(bpm)
    }

    public var formattedBPM: String {
        "\(bpm) BPM"
    }

    public var timeSignatureDescription: String {
        timeSignature.description
    }

    public init(
        bpm: Int = Metronome.defaultBPM,
        timeSignature: TimeSignature = .common,
        hapticProvider: HapticFeedbackProvider? = nil
    ) {
        self.bpm = bpm
        self.timeSignature = timeSignature
        self.beatPattern = BeatPattern.standard(for: timeSignature)
        self.hapticProvider = hapticProvider

        let metronome = Metronome(bpm: bpm, timeSignature: timeSignature)
        self.engine = MetronomeEngine(metronome: metronome)
        self.engine.delegate = self
    }

    public func togglePlayback() {
        engine.toggle()
    }

    public func startPlayback() {
        engine.start()
    }

    public func stopPlayback() {
        engine.stop()
    }

    public func increaseBPM(by amount: Int = 1) {
        let newBPM = min(bpm + amount, Metronome.maxBPM)
        bpm = newBPM
        engine.updateBPM(newBPM)
    }

    public func decreaseBPM(by amount: Int = 1) {
        let newBPM = max(bpm - amount, Metronome.minBPM)
        bpm = newBPM
        engine.updateBPM(newBPM)
    }

    public func setBPM(_ newBPM: Int) {
        let clamped = max(Metronome.minBPM, min(newBPM, Metronome.maxBPM))
        bpm = clamped
        engine.updateBPM(clamped)
    }

    public func setTimeSignature(_ newTimeSignature: TimeSignature) {
        timeSignature = newTimeSignature
        beatPattern = BeatPattern.standard(for: newTimeSignature)
        engine.timeSignature = newTimeSignature
    }

    public func setBeatPattern(_ newPattern: BeatPattern) {
        beatPattern = newPattern
        engine.beatPattern = newPattern
    }
}

extension MetronomeViewModel: MetronomeEngineDelegate {
    public func metronomeEngine(_ engine: MetronomeEngine, didTickBeat beat: Int, accent: BeatAccent) {
        DispatchQueue.main.async { [weak self] in
            self?.currentBeat = beat
        }
        hapticProvider?.playHaptic(for: accent)
    }

    public func metronomeEngineDidStart(_ engine: MetronomeEngine) {
        DispatchQueue.main.async { [weak self] in
            self?.isPlaying = true
            self?.currentBeat = 0
        }
    }

    public func metronomeEngineDidStop(_ engine: MetronomeEngine) {
        DispatchQueue.main.async { [weak self] in
            self?.isPlaying = false
            self?.currentBeat = 0
        }
    }
}
