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
                            Text("GRAVANDO — ")
                                .font(.headline)
                            if let inicio = voice.startedAt {
                                Text(inicio, style: .timer).font(.headline.monospacedDigit())
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.red)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }

                    Button {
                        Task { await voice.alternar(origem: "botão na tela", liveActivity: true) }
                    } label: {
                        Label(voice.isRecording ? "Parar e transcrever" : "Gravar",
                              systemImage: voice.isRecording ? "stop.circle.fill" : "mic.circle.fill")
                            .font(.title2.bold())
                            .frame(maxWidth: .infinity)
                            .padding()
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(voice.isRecording ? .red : .blue)
                    .disabled(voice.isBusy && !voice.isRecording)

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
