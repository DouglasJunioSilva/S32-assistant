import AppIntents

/// Um toque liga, outro toque desliga. Não abre o app e funciona com a tela bloqueada.
/// AudioRecordingIntent exige uma Live Activity visível durante a gravação
/// (https://developer.apple.com/documentation/appintents/audiorecordingintent).
/// authenticationPolicy .alwaysAllowed = pode rodar com o iPhone bloqueado
/// (https://developer.apple.com/documentation/appintents/intentauthenticationpolicy).
struct GravarIntent: AudioRecordingIntent {
    static var title: LocalizedStringResource = "Gravar ou parar S32"
    static var description = IntentDescription("Um toque começa a gravar (com aviso na tela bloqueada); outro toque para e transcreve no iPhone.")
    static var openAppWhenRun: Bool = false
    static var authenticationPolicy: IntentAuthenticationPolicy = .alwaysAllowed

    @MainActor
    func perform() async throws -> some IntentResult {
        await VoiceController.shared.alternar(origem: "Botão de Ação / Atalho", liveActivity: true)
        return .result()
    }
}

/// Mesma coisa, mas abre o app (para ver o texto na hora).
struct OuvirIntent: AppIntent {
    static var title: LocalizedStringResource = "Gravar ou parar S32 (abrindo o app)"
    static var description = IntentDescription("Abre o S32 e liga ou desliga a gravação.")
    static var openAppWhenRun: Bool = true

    @MainActor
    func perform() async throws -> some IntentResult {
        await VoiceController.shared.alternar(origem: "Atalho (abrindo o app)", liveActivity: true)
        return .result()
    }
}

struct S32Shortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: GravarIntent(),
            phrases: ["Gravar com \(.applicationName)"],
            shortTitle: "Gravar / parar",
            systemImageName: "mic.badge.plus"
        )
        AppShortcut(
            intent: OuvirIntent(),
            phrases: ["Abrir e gravar com \(.applicationName)"],
            shortTitle: "Gravar (abre o app)",
            systemImageName: "mic.fill"
        )
    }
}
