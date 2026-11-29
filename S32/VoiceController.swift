import ActivityKit
import AVFoundation
import Foundation
import Speech

/// Liga/desliga a escuta (um toque liga, outro toque desliga), com aviso visível
/// na tela bloqueada, transcreve no próprio iPhone em pt-BR e apaga o áudio.
@MainActor
final class VoiceController: ObservableObject {
    static let shared = VoiceController()

    @Published var status = "Pronto. Toque em Gravar ou use o Botão de Ação."
    @Published var transcript = ""
    @Published var isRecording = false
    @Published var isBusy = false
    @Published var startedAt: Date?
    @Published var log: [String] = []

    /// Segurança: para sozinho depois deste tempo, caso você esqueça ligado.
    let maxDuration: TimeInterval = 5 * 60

    private var recorder: AVAudioRecorder?
    private var recognizer: SFSpeechRecognizer?
    private var activity: Activity<GravacaoAttributes>?
    private var autoStopTask: Task<Void, Never>?
    private let defaults = UserDefaults.standard
    private let url = FileManager.default.temporaryDirectory.appendingPathComponent("s32-gravacao.m4a")

    init() {
        transcript = defaults.string(forKey: "ultimoTexto") ?? ""
        log = defaults.stringArray(forKey: "ultimoLog") ?? []
    }

    // MARK: - Liga / desliga

    /// Se não está gravando, começa. Se está gravando, para e transcreve.
    func alternar(origem: String, liveActivity: Bool) async {
        if isRecording {
            addLog("Parar pedido por: \(origem)")
            await pararETranscrever()
        } else if isBusy {
            addLog("Ainda transcrevendo; ignorado (\(origem)).")
        } else {
            addLog("Início pedido por: \(origem)")
            await iniciar(liveActivity: liveActivity)
        }
    }

    private func iniciar(liveActivity: Bool) async {
        isBusy = true
        transcript = ""

        // 1) Permissões
        let micOK = await AVAudioApplication.requestRecordPermission()
        guard micOK else {
            falhar("Microfone não permitido. Vá em Ajustes > S32 e ligue o Microfone.")
            return
        }
        let speechStatus = await withCheckedContinuation { (c: CheckedContinuation<SFSpeechRecognizerAuthorizationStatus, Never>) in
            SFSpeechRecognizer.requestAuthorization { c.resume(returning: $0) }
        }
        guard speechStatus == .authorized else {
            falhar("Reconhecimento de fala não permitido. Vá em Ajustes > S32.")
            return
        }
        guard let rec = SFSpeechRecognizer(locale: Locale(identifier: "pt-BR")), rec.supportsOnDeviceRecognition else {
            falhar("Transcrição pt-BR no aparelho indisponível.")
            return
        }
        recognizer = rec

        // 2) Aviso visível ANTES de ligar o microfone (exigência do AudioRecordingIntent)
        if liveActivity { iniciarAviso() }

        // 3) Gravação, baixa qualidade (AAC mono 16 kHz)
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
                falhar("Não consegui começar a gravar.")
                return
            }
        } catch {
            falhar("Erro ao preparar gravação: \(error.localizedDescription)")
            return
        }

        isRecording = true
        startedAt = Date()
        status = "🔴 Gravando… toque de novo para parar."
        addLog("Gravando (para sozinho em \(Int(maxDuration / 60)) min)")
        salvar()

        autoStopTask?.cancel()
        autoStopTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(self?.maxDuration ?? 300))
            guard let self, !Task.isCancelled, self.isRecording else { return }
            self.addLog("Tempo máximo atingido")
            await self.pararETranscrever()
        }
    }

    private func pararETranscrever() async {
        autoStopTask?.cancel()
        autoStopTask = nil
        let segundos = Int(Date().timeIntervalSince(startedAt ?? Date()))
        recorder?.stop()
        recorder = nil
        isRecording = false
        startedAt = nil
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        addLog("Gravação parada (\(segundos) s)")

        status = "Transcrevendo no iPhone…"
        await atualizarAviso(fase: "Transcrevendo")
        let inicio = Date()
        if let recognizer {
            do {
                let text = try await transcribe(url: url, recognizer: recognizer)
                transcript = text.isEmpty ? "(nada reconhecido)" : text
                status = "Pronto. Transcrito em \(String(format: "%.1f", Date().timeIntervalSince(inicio))) s."
                addLog("Transcrição OK (\(text.count) caracteres)")
            } catch {
                status = "Erro na transcrição: \(error.localizedDescription)"
                addLog("Erro transcrição: \(error)")
            }
        }
        try? FileManager.default.removeItem(at: url)
        addLog("Áudio apagado")
        await encerrarAviso()
        isBusy = false
        salvar()
    }

    private func falhar(_ mensagem: String) {
        status = mensagem
        addLog(mensagem)
        isBusy = false
        isRecording = false
        Task { await encerrarAviso() }
        salvar()
    }

    // MARK: - Aviso na tela bloqueada (Live Activity)

    private func iniciarAviso() {
        let auth = ActivityAuthorizationInfo()
        addLog("Live Activities permitidas: \(auth.areActivitiesEnabled ? "SIM" : "NÃO")")
        let agora = Date()
        let estado = GravacaoAttributes.ContentState(fase: "Gravando", inicio: agora, fim: agora.addingTimeInterval(maxDuration), texto: "Toque o botão de novo para parar.")
        do {
            activity = try Activity.request(attributes: GravacaoAttributes(), content: .init(state: estado, staleDate: nil), pushType: nil)
            addLog("Aviso na tela bloqueada: ligado")
        } catch {
            addLog("Erro ao ligar aviso: \(error.localizedDescription)")
        }
    }

    private func atualizarAviso(fase: String, texto: String = "") async {
        guard let activity else { return }
        let agora = Date()
        let estado = GravacaoAttributes.ContentState(fase: fase, inicio: agora, fim: agora, texto: texto)
        await activity.update(.init(state: estado, staleDate: nil))
    }

    private func encerrarAviso() async {
        guard let activity else { return }
        let agora = Date()
        let texto = transcript.isEmpty ? status : transcript
        let estado = GravacaoAttributes.ContentState(fase: "Pronto", inicio: agora, fim: agora, texto: texto)
        await activity.end(.init(state: estado, staleDate: nil), dismissalPolicy: .after(agora.addingTimeInterval(120)))
        self.activity = nil
    }

    // MARK: - Transcrição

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

    private func salvar() {
        defaults.set(transcript, forKey: "ultimoTexto")
        defaults.set(log, forKey: "ultimoLog")
    }

    private func addLog(_ text: String) {
        let f = DateFormatter()
        f.dateFormat = "HH:mm:ss"
        log.insert("\(f.string(from: Date()))  \(text)", at: 0)
        if log.count > 40 { log.removeLast() }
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
