# S32 — Onde paramos (29/11/2026)

Cole este arquivo na conversa para continuar exatamente daqui.

## Objetivo
Assistente de voz "S32" no iPhone 17 Pro (iOS 27.2.1), sem Siri, acionado pelo Botão de Ação, funcionando com a tela bloqueada, transcrevendo em português no próprio iPhone, sem custo.

## O que já funciona (testado por você)
- **Instalação sem Mac:** GitHub compila o app (grátis) → Sideloadly no notebook Windows instala no iPhone com ID Apple gratuito. App vale 7 dias, depois reinstala.
- **Teste 1 (versão 0.1): OK.** Botão dentro do app → grava 10 s → transcreve em pt-BR **sem internet** em 0,2 s, texto correto, áudio apagado.
- **Botão de Ação (versão 0.1):** funciona, mas **só depois do Face ID**, porque essa versão abre o app.

## Seus pedidos ainda em aberto
1. Gravar **com a tela bloqueada**, sem precisar do Face ID.
2. **Um toque liga, outro toque desliga** (sem limite de 10 s).

## Versão 0.2 (já pronta, AINDA NÃO ESTÁ NO iPhone)
- Grava **sem abrir o app**, com aviso vermelho "S32 — Gravando" na tela bloqueada (exigência da Apple).
- **Liga/desliga** com o Botão de Ação. Para sozinho em 5 min por segurança.
- Atalho novo no Botão de Ação: **"Gravar ou parar S32"**.

## Por que o teste de hoje à tarde ainda gravou 10 s
Conferi o registro do Sideloadly: ele instalou de novo a **versão antiga** (o código do arquivo instalado é o da 0.1). A 0.2 não chegou ao iPhone. Por isso gravou 10 s e não funcionou bloqueado. **Não é defeito da versão nova; ela ainda não foi testada.**

## Próximo passo (quando voltar)
1. Ligar o iPhone no cabo e desbloquear.
2. Eu (Claude) carrego de novo o arquivo **S32.ipa** da Área de Trabalho no Sideloadly, confirmo que é a versão 0.2 e clico em Start. Talvez peça senha e código do ID Apple (você digita).
3. No iPhone: **Ajustes > Botão de Ação > Atalho > S32 > "Gravar ou parar S32"**.
4. Bloquear o iPhone, apertar o Botão de Ação, falar, apertar de novo. Mandar foto da tela bloqueada.
5. Depois: toque duplo nas costas do iPhone (Toque Atrás) como alternativa só de toque.

## Dados técnicos (para o Claude)
- Repositório: DouglasJunioSilva/S32-assistant, PR #1, branch `claude/project-thread-nwoqjo`.
- Arquivo mais recente sempre em: https://github.com/DouglasJunioSilva/S32-assistant/releases/download/teste-latest/S32.ipa
- Versão 0.2: MD5 começa com `9fbdee0b` (a 0.1 começa com `cd0abde7`). O Sideloadly mostra esse código no registro ("Using IPA file: ... : <md5>").
- Na hora de instalar: **escolher o IPA de novo** no Sideloadly antes do Start (ele não recarrega o arquivo sozinho).
- Notebook: Sideloadly v0.72, iTunes/iCloud versão web. O iPhone só aparece com cabo + "Confiar".
