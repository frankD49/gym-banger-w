import Foundation

/// The intensity level of a single beat within a pattern.
public enum BeatAccent: Int, Codable, CaseIterable {
    case silent = 0
    case weak = 1
    case medium = 2
    case strong = 3
}

/// A pattern of beat accents for a single measure.
public struct BeatPattern: Equatable, Codable {
    public let accents: [BeatAccent]

    public init(accents: [BeatAccent]) {
        self.accents = accents.isEmpty ? [.strong] : accents
    }

    /// Creates a standard pattern for the given time signature
    /// with a strong downbeat and weak remaining beats.
    public static func standard(for timeSignature: TimeSignature) -> BeatPattern {
        var accents: [BeatAccent] = [.strong]
        for _ in 1..<timeSignature.beatsPerMeasure {
            accents.append(.weak)
        }
        return BeatPattern(accents: accents)
    }

    /// Creates a pattern with alternating strong and medium accents.
    public static func alternating(for timeSignature: TimeSignature) -> BeatPattern {
        var accents: [BeatAccent] = []
        for i in 0..<timeSignature.beatsPerMeasure {
            accents.append(i % 2 == 0 ? .strong : .medium)
        }
        return BeatPattern(accents: accents)
    }

    /// The number of beats in this pattern.
    public var count: Int {
        accents.count
    }

    /// Returns the accent for a given beat index (wraps if index exceeds pattern length).
    public func accent(at index: Int) -> BeatAccent {
        guard !accents.isEmpty else { return .strong }
        return accents[index % accents.count]
    }
}
