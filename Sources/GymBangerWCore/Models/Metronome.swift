import Foundation

/// Core metronome configuration and state.
public struct Metronome: Equatable, Codable {
    /// Beats per minute. Clamped to 20...300.
    public var bpm: Int {
        didSet { bpm = Self.clampBPM(bpm) }
    }

    public var timeSignature: TimeSignature
    public var beatPattern: BeatPattern
    public var isPlaying: Bool

    /// The current beat index within the measure (0-based).
    public private(set) var currentBeat: Int

    public static let minBPM = 20
    public static let maxBPM = 300
    public static let defaultBPM = 120

    public init(
        bpm: Int = defaultBPM,
        timeSignature: TimeSignature = .common,
        beatPattern: BeatPattern? = nil,
        isPlaying: Bool = false
    ) {
        self.bpm = Self.clampBPM(bpm)
        self.timeSignature = timeSignature
        self.beatPattern = beatPattern ?? BeatPattern.standard(for: timeSignature)
        self.isPlaying = isPlaying
        self.currentBeat = 0
    }

    /// Advances to the next beat, wrapping around at the end of the measure.
    public mutating func advanceBeat() {
        currentBeat = (currentBeat + 1) % timeSignature.beatsPerMeasure
    }

    /// Resets the beat counter to the beginning of the measure.
    public mutating func resetBeat() {
        currentBeat = 0
    }

    /// The interval between beats in seconds.
    public var beatInterval: TimeInterval {
        60.0 / Double(bpm)
    }

    /// Whether the current beat is the downbeat (first beat of the measure).
    public var isOnDownbeat: Bool {
        currentBeat == 0
    }

    /// The accent for the current beat.
    public var currentAccent: BeatAccent {
        beatPattern.accent(at: currentBeat)
    }

    /// Increments BPM by the given amount, clamped to valid range.
    public mutating func incrementBPM(by amount: Int = 1) {
        bpm = Self.clampBPM(bpm + amount)
    }

    /// Decrements BPM by the given amount, clamped to valid range.
    public mutating func decrementBPM(by amount: Int = 1) {
        bpm = Self.clampBPM(bpm - amount)
    }

    private static func clampBPM(_ value: Int) -> Int {
        max(minBPM, min(value, maxBPM))
    }
}
