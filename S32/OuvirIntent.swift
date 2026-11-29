import AppIntents

/// Ação que aparece no app Atalhos e no Botão de Ação (Ajustes > Botão de Ação > Atalho).
/// Abre o S32 e começa a ouvir por 10 segundos, com aviso visível na tela.
struct OuvirIntent: AppIntent {
    static var title: LocalizedStringResource = "Ouvir com S32"
    static var description = IntentDescription("Abre o S32 e grava 10 segundos para transcrever no iPhone.")
    static var openAppWhenRun: Bool = true

    @MainActor
    func perform() async throws -> some IntentResult {
        VoiceController.shared.start(origem: "Botão de Ação / Atalho")
        return .result()
    }
}

struct S32Shortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: OuvirIntent(),
            phrases: ["Ouvir com \(.applicationName)"],
            shortTitle: "Ouvir",
            systemImageName: "mic.fill"
        )
    }
}
