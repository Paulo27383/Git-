# Estado de implementação — WYZEN KILLER

Atualizado após a confirmação do criador de que todas as 20 munições devem estar disponíveis desde o nível 1.

## Especificações confirmadas
- Ação 2D lateral com acabamento visual 2.5D de alta nitidez.
- Android como plataforma prioritária; jogo offline.
- Sem IA integrada no jogo.
- 3 secções e 20 níveis com dificuldade crescente.
- Protagonista WYZEN inspirado na fotografia fornecida.
- 3 vidas por nível.
- 20 munições disponíveis desde o nível 1.
- Moedas infinitas desde o início.
- Armadilhas, chefes, exploração, veículos, missões e códigos/combos originais.

## Scripts presentes no repositório
- `scripts/ammo_catalog.gd`: catálogo com 20 munições; função de desbloqueio devolve o arsenal completo.
- `scripts/weapon_controller.gd`: seleção circular, disparo e perfis de projéteis para os 20 tipos; tiros triplos para a munição Tripla.
- `scripts/level_lives.gd`: três vidas por nível e sinal de Game Over.
- `scripts/infinite_wallet.gd`: carteira que apresenta ∞ e nunca reduz o saldo.
- `scripts/combo_codes.gd`: reconhecimento de sequências de botões offline.
- `scripts/player_health.gd`: vida, armadura, dano e cura.
- `scripts/trap.gd`: base de armadilhas.
- `scripts/progression.gd`: progressão de níveis e secções.
- `scripts/game_hud_state.gd`: estado de HUD para vida, vidas, armadura, munição, nível, pontos e moedas infinitas.

## Limitações atuais — não declarar como concluído
- O protótipo `scripts/main.gd` ainda usa desenho geométrico simples e não integra ainda todos os novos controladores.
- O controlador de armas, vidas, carteira e HUD precisa de ser ligado à cena principal e aos controlos táteis.
- Os 20 níveis completos, chefes, veículos, missões, arte final e animações ainda precisam de produção.
- Os efeitos especiais dos projéteis precisam de implementação e testes completos; os perfis definem a base de comportamento.
- Não há APK de release validado neste estado.
- Não foi executado teste no Godot nem em dispositivo Android nesta atualização.

## Próxima ordem de trabalho
1. Integrar WeaponController, LevelLives, InfiniteWallet e WyzenHudState na cena principal.
2. Ligar efeitos de cada munição à colisão de projéteis e aos inimigos.
3. Implementar checkpoints, armadilhas e chefes.
4. Produzir a primeira vertical slice com assets nítidos 2.5D.
5. Testar projeto no Godot, exportar APK release e validar num Android físico.
