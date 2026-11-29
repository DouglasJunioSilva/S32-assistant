# S32-assistant
Assistente de voz pessoal para iPhone.

## Teste 1 — Botão de Ação → ouvir 10 s → transcrever no iPhone
- Ação "Ouvir com S32" (App Intent) para o Botão de Ação / app Atalhos. Abre o app e grava 10 s com faixa vermelha "GRAVANDO" na tela.
- Transcrição em pt-BR **no próprio aparelho** (`requiresOnDeviceRecognition`). O áudio é apagado logo depois.
- Sem Siri, sem internet para transcrever, sem custo.

## Compilação
O GitHub Actions (macOS) gera `S32.ipa` **sem assinatura** (aba Actions → execução → Artifacts → `S32-ipa`).
A assinatura é feita no Windows pelo Sideloadly com um ID Apple gratuito (o app vale 7 dias).
