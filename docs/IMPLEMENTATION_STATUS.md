# WYZEN KILLER — estado real do projeto

## Sistemas presentes no repositório
- Campanha estruturada com 20 níveis e 3 secções, missões, biomas e chefes nos níveis 7, 14 e 20.
- Cena principal integrada com catálogo, missão, gravação local, vidas, carteira, arsenal e códigos.
- 20 munições disponíveis desde o nível 1; perfis de projéteis, perfuração, área, tiros triplos e perseguição.
- Três vidas por nível, checkpoints, armadura e reaparecimento.
- Códigos secretos: Poder WYZEN, recuperação total, velocidade extrema, Mestre das munições e Finalizador.
- Armadilhas de espinhos, laser, mina, barril explosivo e torreta; efeitos visuais e partículas.
- Música ambiente e efeitos sonoros sintetizados offline.
- Arte vetorial SVG integrada para protagonista, inimigos e chefe; ícone e splash screen próprios.
- Controlos de teclado e áreas táteis multi-toque.
- Cenário urbano em camadas com três paletas visuais para as secções e HUD de campanha.
- Progresso e pontuação gravados localmente; moedas infinitas.

## Ficheiros centrais
- `scripts/main.gd`
- `scripts/campaign_catalog.gd`
- `scripts/mission_tracker.gd`
- `scripts/local_save.gd`
- `scripts/weapon_controller.gd`
- `scripts/level_lives.gd`
- `scripts/combo_codes.gd`
- `scripts/infinite_wallet.gd`
- `scripts/procedural_audio.gd`
- `data/campaign_levels.json`
- `tests/test_campaign.gd`

## Validação automática
A execução GitHub Actions #11 do workflow **WYZEN KILLER - Godot validation** terminou com sucesso no commit `8d310b37e7679345a36e38f4f567ebecb7329907`. Passaram: verificação dos ficheiros, JSON dos 20 níveis, importação/análise do projeto Godot e testes de lógica do catálogo, arsenal, vidas e carteira.

Nota: esse resultado valida o commit indicado. As alterações visuais e documentação gravadas depois dele ainda aguardam nova execução automática.

## O que ainda não está ao nível de lançamento
- Arte final realista 2.5D com animações profissionais e protagonista fiel à fotografia de referência; os SVG atuais são assets vetoriais originais de protótipo.
- Cenários artísticos exclusivos por bioma; neste momento há ambientes desenhados proceduralmente e paletas diferentes.
- Implementação final e balanceamento dos efeitos especiais de cada uma das 20 munições.
- Testes de jogabilidade completos em todos os níveis e em Android físico.
- APK Release assinado e testado.

## APK Release
Foi criado `.github/workflows/android-release.yml`. O workflow é manual e exige os segredos GitHub `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD` e `ANDROID_KEY_ALIAS`. Não foram fornecidos nem criados segredos ou keystore, por isso ainda não foi exportado APK Release. Nunca colocar esses dados no código.
