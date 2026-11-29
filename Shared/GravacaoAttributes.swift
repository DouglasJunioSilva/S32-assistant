import ActivityKit
import Foundation

/// Dados do aviso "S32 gravando" que aparece na tela bloqueada e na Dynamic Island.
struct GravacaoAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var fase: String      // "Gravando", "Transcrevendo", "Pronto", "Erro"
        var inicio: Date
        var fim: Date
        var texto: String
    }
}
