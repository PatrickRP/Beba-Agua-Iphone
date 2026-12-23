# Beba Água (iPhone)

Lembrete de água com notificação, vibração e aviso animado. iOS 17 ou mais novo.

## Gerar o IPA
Suba o projeto num repositório próprio no GitHub. O workflow "Gerar IPA" roda no push; baixe em Actions > execução > Artifacts e extraia o `BebaAgua.ipa`. Ele sai **sem assinatura**, e quem assina é a ferramenta de instalação.

Com um Mac: `brew install xcodegen && xcodegen generate`, abra o `.xcodeproj`, escolha seu Team e rode.

## Vibração
Ajustes > Sons e Tato: confira se a vibração está ativa no modo que você usa (toque ou silencioso). Um Foco ativo, como Não Perturbe, silencia o lembrete, a menos que o app esteja liberado nele.
