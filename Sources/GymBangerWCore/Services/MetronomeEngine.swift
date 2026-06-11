import Foundation

/// Delegate protocol for receiving metronome tick events.
public protocol MetronomeEngineDelegate: AnyObject {
    func metronomeEngine(_ engine: MetronomeEngine, didTickBeat beat: Int, accent: BeatAccent)
    func metronomeEngineDidStart(_ engine: MetronomeEngine)
    func metronomeEngineDidStop(_ engine: MetronomeEngine)
}

/// Drives the metronome timing loop and emits beat events.
public final class MetronomeEngine {
    public weak var delegate: MetronomeEngineDelegate?
    public private(set) var metronome: Metronome
    private var timer: Timer?
    private var tickCount: Int = 0

    public var isRunning: Bool {
        metronome.isPlaying
    }

    public var bpm: Int {
        get { metronome.bpm }
        set { metronome.bpm = newValue }
    }

    public var timeSignature: TimeSignature {
        get { metronome.timeSignature }
        set {
            metronome.timeSignature = newValue
            metronome.beatPattern = BeatPattern.standard(for: newValue)
        }
    }

    public var beatPattern: BeatPattern {
        get { metronome.beatPattern }
        set { metronome.beatPattern = newValue }
    }

    public var currentBeat: Int {
        metronome.currentBeat
    }

    public var totalTickCount: Int {
        tickCount
    }

    public init(metronome: Metronome = Metronome()) {
        self.metronome = metronome
    }

    public func start() {
        guard !metronome.isPlaying else { return }
        metronome.isPlaying = true
        metronome.resetBeat()
        tickCount = 0
        delegate?.metronomeEngineDidStart(self)
        fireTick()
        scheduleTimer()
    }

    public func stop() {
        guard metronome.isPlaying else { return }
        timer?.invalidate()
        timer = nil
        metronome.isPlaying = false
        metronome.resetBeat()
        delegate?.metronomeEngineDidStop(self)
    }

    public func toggle() {
        if metronome.isPlaying {
            stop()
        } else {
            start()
        }
    }

    /// Updates BPM while running, rescheduling the timer if needed.
    public func updateBPM(_ newBPM: Int) {
        let wasRunning = metronome.isPlaying
        metronome.bpm = newBPM
        if wasRunning {
            timer?.invalidate()
            scheduleTimer()
        }
    }

    /// Calculates the expected beat index after a given number of ticks
    /// for the current time signature.
    public func expectedBeat(afterTicks ticks: Int) -> Int {
        ticks % metronome.timeSignature.beatsPerMeasure
    }

    private func scheduleTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(
            withTimeInterval: metronome.beatInterval,
            repeats: true
        ) { [weak self] _ in
            self?.tick()
        }
    }

    private func tick() {
        metronome.advanceBeat()
        fireTick()
    }

    private func fireTick() {
        tickCount += 1
        let accent = metronome.currentAccent
        delegate?.metronomeEngine(self, didTickBeat: metronome.currentBeat, accent: accent)
    }
}
