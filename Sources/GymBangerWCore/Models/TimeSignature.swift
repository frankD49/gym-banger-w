import Foundation

/// Represents a musical time signature (e.g., 4/4, 3/4, 6/8).
public struct TimeSignature: Equatable, Codable {
    /// Number of beats per measure.
    public let beatsPerMeasure: Int
    /// Note value that represents one beat (e.g., 4 = quarter note).
    public let noteValue: Int

    public init(beatsPerMeasure: Int, noteValue: Int) {
        self.beatsPerMeasure = max(1, min(beatsPerMeasure, 16))
        self.noteValue = [1, 2, 4, 8, 16].contains(noteValue) ? noteValue : 4
    }

    public static let common = TimeSignature(beatsPerMeasure: 4, noteValue: 4)
    public static let waltz = TimeSignature(beatsPerMeasure: 3, noteValue: 4)
    public static let sixEight = TimeSignature(beatsPerMeasure: 6, noteValue: 8)

    public var description: String {
        "\(beatsPerMeasure)/\(noteValue)"
    }
}
