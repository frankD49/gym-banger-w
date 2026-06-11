import SwiftUI
import GymBangerWCore

struct SettingsView: View {
    @ObservedObject var viewModel: MetronomeViewModel

    private let timeSignatures: [(String, TimeSignature)] = [
        ("4/4", .common),
        ("3/4", .waltz),
        ("6/8", .sixEight)
    ]

    var body: some View {
        List {
            Section("Tempo") {
                Stepper(
                    "\(viewModel.bpm) BPM",
                    value: Binding(
                        get: { viewModel.bpm },
                        set: { viewModel.setBPM($0) }
                    ),
                    in: Metronome.minBPM...Metronome.maxBPM,
                    step: 1
                )
            }

            Section("Time Signature") {
                ForEach(timeSignatures, id: \.0) { name, sig in
                    Button(action: { viewModel.setTimeSignature(sig) }) {
                        HStack {
                            Text(name)
                            Spacer()
                            if viewModel.timeSignature == sig {
                                Image(systemName: "checkmark")
                                    .foregroundColor(.accentColor)
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle("Settings")
    }
}

#Preview {
    NavigationStack {
        SettingsView(viewModel: MetronomeViewModel())
    }
}
