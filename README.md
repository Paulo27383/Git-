# WYZEN KILLER

Jogo de ação 2D lateral, offline, com Android como plataforma prioritária. Construído em Godot 4 / GDScript, sem serviços online e sem IA dentro do jogo.

## Conteúdo de campanha
- 20 níveis em 3 secções: Sobrevivência (1–7), Guerra (8–14) e Destruição (15–20).
- Chefes nos níveis 7, 14 e 20.
- Missões e objetivos definidos por nível em `data/campaign_levels.json`.
- Dificuldade escalada com vida e velocidade dos inimigos.

## Sistemas de jogo
- 20 munições disponíveis desde o nível 1.
- Três vidas por nível, checkpoints e invulnerabilidade temporária após dano.
- Moedas infinitas.
- Códigos de combinação offline.
- Armadilhas com temporização, projéteis com efeitos, partículas e chefes.
- Progresso gravado localmente em `user://wyzen_killer_save.json`.
- Música ambiente sintetizada e efeitos sonoros gerados localmente.
- Arte vetorial SVG original para protagonista, inimigo, chefe, ícone e ecrã inicial.

## Jogar conectados (dois telefones)
- O menu de multijogador é aberto pela tecla `M` ou pelo botão no topo do HUD em dispositivos táteis.
- A ligação Wi-Fi local usa ENet/UDP: um aparelho cria a sala e o segundo entra pelo IPv4 do anfitrião, na mesma rede local. Não é necessário servidor externo nem dados móveis.
- A sala aceita um anfitrião e um convidado. O anfitrião recebe os comandos do segundo jogador e envia atualizações de posição, vida, inimigos, projéteis e pontuação.
- O convidado pode usar o convite textual `WYZENKILLER://join` ou introduzir o IPv4 manualmente. O botão de copiar convite permite partilhar o texto.
- O workflow Android ativa a permissão de rede necessária à comunicação local.
- **QR Code ainda não está operacional:** o menu já reserva o fluxo de convite, mas falta incluir um plugin Android compatível com Godot 4.3 para gerar e ler QR pela câmara. O plugin comunitário encontrado indica requisito Godot 4.7 e estado instável, por isso não foi integrado numa versão 4.3 sem testes.
- **Bluetooth ainda não está operacional:** exige um transporte Android nativo (plugin Kotlin/Java) e testes de emparelhamento em aparelhos reais. Não é simulado pela ligação Wi-Fi.
- Antes de publicar o APK, é obrigatório testar a ligação em dois telefones na mesma rede e confirmar a sincronização e estabilidade em jogo.

## Controlos
| Ação | Teclado | Ecrã tátil |
|---|---|---|
| Mover | A/D ou setas | ◀ / ▶ |
| Saltar | Espaço / W | SALTO |
| Disparar | J | FOGO |
| Esquiva | K | ESQ |
| Munição anterior/seguinte | Q / E | − / + |
| Continuar ou repetir | Enter / R | — |

## Códigos secretos
- Poder WYZEN: esquerda, direita, esquerda, direita, fogo.
- Recuperação total: cima, cima, baixo, baixo, salto.
- Velocidade extrema: direita, direita, esquerda, esquerda, esquiva.
- Mestre das munições: fogo, salto, fogo, salto, cima.
- Finalizador: baixo, direita, baixo, direita, fogo.

## Abrir o projeto
1. Instala Godot 4.3 ou compatível.
2. Abre a pasta do repositório no Godot.
3. Executa `scenes/main.tscn`.

## Testes
O GitHub Actions valida o JSON da campanha, importa o projeto e executa testes de lógica:
`godot --headless --path . --script tests/test_campaign.gd`.

## Estado visual
A cena gera um ambiente urbano em camadas, edifícios, iluminação de janelas, armadilhas, partículas, HUD e personagens desenhados por código. É uma melhoria do protótipo, mas ainda não equivale a arte final realista 2.5D com sprites de produção, animações cinematográficas ou cenários exclusivos pintados para cada bioma. Os sprites atuais são arte vetorial original de protótipo; o protagonista ainda precisa de uma versão final fiel à fotografia de referência.

## APK Android Release
O workflow `.github/workflows/android-release.yml` prepara uma exportação assinada. Para o executar, o proprietário tem de configurar no GitHub os segredos `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD` e `ANDROID_KEY_ALIAS`. Sem uma keystore válida não é possível produzir um APK Release assinado. Nunca coloques a keystore ou palavras-passe no repositório.
