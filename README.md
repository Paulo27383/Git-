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
