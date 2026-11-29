import AVFoundation
import Foundation
import Speech

/// Grava 10 s (só quando pedido, com aviso na tela), transcreve no próprio iPhone em pt-BR
/// e apaga o áudio logo depois.
@MainActor
final class VoiceController: ObservableObject {
    static let shared = VoiceController()

    @Published var status = "Pronto. Toque em Ouvir ou use o Botão de Ação."
    @Published var transcript = ""
    @Published var secondsLeft = 0
    @Published var isRecording = false
    @Published var isBusy = false
    @Published var log: [String] = []

    let duration = 10
    private var recorder: AVAudioRecorder?

    func start(origem: String) {
        guard !isBusy else {
            addLog("Já está ouvindo; ignorado (\(origem)).")
            return
        }
        isBusy = true
        addLog("Início pedido por: \(origem)")
        Task {
            await run()
            isBusy = false
        }
    }

    private func run() async {
        transcript = ""

        // 1) Permissões
        let micOK = await AVAudioApplication.requestRecordPermission()
        guard micOK else {
            status = "Microfone não permitido. Vá em Ajustes > S32 e ligue o Microfone."
            addLog("Microfone negado")
            return
        }
        let speechStatus = await withCheckedContinuation { (c: CheckedContinuation<SFSpeechRecognizerAuthorizationStatus, Never>) in
            SFSpeechRecognizer.requestAuthorization { c.resume(returning: $0) }
        }
        guard speechStatus == .authorized else {
            status = "Reconhecimento de fala não permitido. Vá em Ajustes > S32."
            addLog("Fala negada (status \(speechStatus.rawValue))")
            return
        }
        guard let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "pt-BR")) else {
            status = "Este iPhone não tem reconhecedor para pt-BR."
            addLog("SFSpeechRecognizer(pt-BR) = nil")
            return
        }
        addLog("pt-BR no aparelho (sem internet): \(recognizer.supportsOnDeviceRecognition ? "SIM" : "NÃO")")
        guard recognizer.supportsOnDeviceRecognition else {
            status = "Transcrição pt-BR no aparelho indisponível. Veja Ajustes > Geral > Teclado > Ditado."
            return
        }

        // 2) Gravação curta, baixa qualidade (AAC mono 16 kHz)
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("s32-teste.m4a")
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.record, mode: .default)
            try session.setActive(true)
            let settings: [String: Any] = [
                AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
                AVSampleRateKey: 16_000,
                AVNumberOfChannelsKey: 1,
                AVEncoderAudioQualityKey: AVAudioQuality.medium.rawValue,
            ]
            let r = try AVAudioRecorder(url: url, settings: settings)
            recorder = r
            guard r.record() else {
                status = "Não consegui começar a gravar."
                addLog("record() = false")
                return
            }
        } catch {
            status = "Erro ao preparar gravação: \(error.localizedDescription)"
            addLog("Erro sessão/gravador: \(error)")
            return
        }

        isRecording = true
        status = "🔴 Ouvindo… fale agora."
        addLog("Gravando \(duration) s")
        for s in stride(from: duration, to: 0, by: -1) {
            secondsLeft = s
            try? await Task.sleep(for: .seconds(1))
        }
        recorder?.stop()
        recorder = nil
        isRecording = false
        secondsLeft = 0
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)

        // 3) Transcrição no aparelho
        status = "Transcrevendo no iPhone…"
        let started = Date()
        do {
            let text = try await transcribe(url: url, recognizer: recognizer)
            transcript = text.isEmpty ? "(nada reconhecido)" : text
            status = "Pronto. Transcrito em \(String(format: "%.1f", Date().timeIntervalSince(started))) s."
            addLog("Transcrição OK (\(text.count) caracteres)")
        } catch {
            status = "Erro na transcrição: \(error.localizedDescription)"
            addLog("Erro transcrição: \(error)")
        }

        // 4) Apaga o áudio
        try? FileManager.default.removeItem(at: url)
        addLog("Áudio apagado")
    }

    private func transcribe(url: URL, recognizer: SFSpeechRecognizer) async throws -> String {
        let request = SFSpeechURLRecognitionRequest(url: url)
        request.requiresOnDeviceRecognition = true
        request.shouldReportPartialResults = false
        request.addsPunctuation = true

        let once = Once()
        return try await withCheckedThrowingContinuation { c in
            recognizer.recognitionTask(with: request) { result, error in
                if let error {
                    if once.claim() { c.resume(throwing: error) }
                    return
                }
                if let result, result.isFinal {
                    if once.claim() { c.resume(returning: result.bestTranscription.formattedString) }
                }
            }
        }
    }

    private func addLog(_ text: String) {
        let f = DateFormatter()
        f.dateFormat = "HH:mm:ss"
        log.insert("\(f.string(from: Date()))  \(text)", at: 0)
        if log.count > 30 { log.removeLast() }
    }
}

/// Garante que a continuação seja retomada uma vez só.
private final class Once: @unchecked Sendable {
    private let lock = NSLock()
    private var done = false
    func claim() -> Bool {
        lock.lock()
        defer { lock.unlock() }
        if done { return false }
        done = true
        return true
    }
}
