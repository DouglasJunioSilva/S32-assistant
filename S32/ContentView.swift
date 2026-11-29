import SwiftUI

struct ContentView: View {
    @ObservedObject private var voice = VoiceController.shared

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    if voice.isRecording {
                        HStack {
                            Image(systemName: "mic.fill")
                            Text("GRAVANDO — \(voice.secondsLeft) s")
                                .font(.headline)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.red)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }

                    Button {
                        voice.start(origem: "botão na tela")
                    } label: {
                        Label("Ouvir 10 segundos", systemImage: "mic.circle.fill")
                            .font(.title2.bold())
                            .frame(maxWidth: .infinity)
                            .padding()
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(voice.isBusy)

                    Text(voice.status)

                    GroupBox("Texto transcrito") {
                        Text(voice.transcript.isEmpty ? "—" : voice.transcript)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .textSelection(.enabled)
                    }

                    GroupBox("Registro do teste") {
                        VStack(alignment: .leading, spacing: 4) {
                            ForEach(Array(voice.log.enumerated()), id: \.offset) { _, line in
                                Text(line).font(.caption.monospaced())
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .padding()
            }
            .navigationTitle("S32 — teste")
        }
    }
}
