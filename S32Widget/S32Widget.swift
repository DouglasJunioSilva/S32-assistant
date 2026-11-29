import ActivityKit
import SwiftUI
import WidgetKit

@main
struct S32WidgetBundle: WidgetBundle {
    var body: some Widget {
        GravacaoLiveActivity()
    }
}

struct GravacaoLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: GravacaoAttributes.self) { ctx in
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Image(systemName: ctx.state.fase == "Gravando" ? "mic.fill" : "text.bubble.fill")
                        .foregroundStyle(ctx.state.fase == "Gravando" ? .red : .blue)
                    Text("S32 — \(ctx.state.fase)").font(.headline)
                    Spacer()
                    if ctx.state.fase == "Gravando" {
                        Text(timerInterval: ctx.state.inicio...ctx.state.fim, countsDown: true)
                            .monospacedDigit()
                            .frame(width: 50)
                    }
                }
                if !ctx.state.texto.isEmpty {
                    Text(ctx.state.texto).font(.subheadline).lineLimit(4)
                }
            }
            .padding()
        } dynamicIsland: { ctx in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Image(systemName: "mic.fill").foregroundStyle(.red)
                }
                DynamicIslandExpandedRegion(.center) {
                    Text("S32 — \(ctx.state.fase)")
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text(ctx.state.texto).font(.caption).lineLimit(3)
                }
            } compactLeading: {
                Image(systemName: "mic.fill").foregroundStyle(.red)
            } compactTrailing: {
                Text(ctx.state.fase == "Gravando" ? "REC" : "OK").font(.caption2)
            } minimal: {
                Image(systemName: "mic.fill").foregroundStyle(.red)
            }
        }
    }
}
