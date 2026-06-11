import SwiftUI
import GymBangerWCore

struct MetronomeView: View {
    @StateObject private var viewModel = MetronomeViewModel(
        hapticProvider: HapticManager()
    )

    var body: some View {
        VStack(spacing: 12) {
            Text(viewModel.formattedBPM)
                .font(.system(size: 36, weight: .bold, design: .rounded))
                .foregroundColor(.primary)

            Text(viewModel.timeSignatureDescription)
                .font(.caption)
                .foregroundColor(.secondary)

            BeatIndicatorView(
                currentBeat: viewModel.currentBeat,
                totalBeats: viewModel.beatsPerMeasure,
                beatPattern: viewModel.beatPattern,
                isPlaying: viewModel.isPlaying
            )

            HStack(spacing: 20) {
                Button(action: { viewModel.decreaseBPM(by: 5) }) {
                    Image(systemName: "minus.circle.fill")
                        .font(.title2)
                }
                .buttonStyle(.plain)

                Button(action: { viewModel.togglePlayback() }) {
                    Image(systemName: viewModel.isPlaying ? "stop.fill" : "play.fill")
                        .font(.title)
                        .foregroundColor(viewModel.isPlaying ? .red : .green)
                }
                .buttonStyle(.plain)

                Button(action: { viewModel.increaseBPM(by: 5) }) {
                    Image(systemName: "plus.circle.fill")
                        .font(.title2)
                }
                .buttonStyle(.plain)
            }

            NavigationLink(destination: SettingsView(viewModel: viewModel)) {
                Image(systemName: "gear")
                    .font(.caption)
            }
        }
        .padding()
    }
}

struct BeatIndicatorView: View {
    let currentBeat: Int
    let totalBeats: Int
    let beatPattern: BeatPattern
    let isPlaying: Bool

    var body: some View {
        HStack(spacing: 6) {
            ForEach(0..<totalBeats, id: \.self) { index in
                Circle()
                    .fill(fillColor(for: index))
                    .frame(width: dotSize(for: index), height: dotSize(for: index))
            }
        }
    }

    private func fillColor(for index: Int) -> Color {
        guard isPlaying else { return .gray.opacity(0.3) }
        if index == currentBeat {
            switch beatPattern.accent(at: index) {
            case .silent: return .gray
            case .weak: return .blue
            case .medium: return .yellow
            case .strong: return .red
            }
        }
        return .gray.opacity(0.3)
    }

    private func dotSize(for index: Int) -> CGFloat {
        switch beatPattern.accent(at: index) {
        case .silent: return 6
        case .weak: return 8
        case .medium: return 10
        case .strong: return 12
        }
    }
}

#Preview {
    MetronomeView()
}
