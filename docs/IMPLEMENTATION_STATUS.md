# Estado de implementação — WYZEN KILLER

## Esta entrega: cinco frentes trabalhadas em conjunto
O script principal foi refeito para ligar cinco sistemas ao protótipo.

1. **Integração na cena principal:** `scripts/main.gd` instancia o controlador de armas, vidas, códigos e carteira.
2. **Munições e efeitos:** disparos usam os perfis de `weapon_controller.gd`; projéteis têm velocidade, dano, perfuração, área de impacto, tiros triplos e perseguição; efeitos de congelamento e dano contínuo têm tratamento inicial.
3. **Vidas e checkpoints:** três vidas por nível, reaparecimento no último checkpoint, invulnerabilidade temporária e Game Over ao esgotar as vidas.
4. **Códigos e finalizador:** sequências são recebidas pelo controlador; poderes de força, cura/armadura, velocidade, munição reforçada e finalizador em área foram ligados.
5. **Chefes:** encontros especiais nos níveis 7, 14 e 20, com mais vida, tamanho, dano e barra de vida.

## Requisitos confirmados
- Jogo offline, sem IA dentro do jogo.
- Android prioritário, ação lateral.
- 3 secções e 20 níveis.
- 20 munições disponíveis desde o nível 1.
- Três vidas por nível.
- Moedas infinitas.
- Protagonista inspirado na foto fornecida.
- Armadilhas, códigos secretos, chefes e dificuldade crescente.

## O que falta para a próxima entrega conjunta
- Produzir os 20 níveis completos, missões, cenários e variedade de inimigos.
- Produzir arte final 2.5D, sprites, animações, efeitos e som.
- Melhorar a implementação física/visual das armadilhas e a lógica de combate dos chefes.
- Integrar HUD final e controlos táteis acessíveis.
- Executar validação de sintaxe no Godot, testes de jogo e testes em Android físico.
- Configurar/exportar APK Release e validar instalação.

## Limitação de validação
A atualização de código foi gravada no GitHub, mas não foi executado o motor Godot nem um dispositivo Android nesta sessão. Portanto, estes cinco sistemas estão ligados no código do protótipo, mas ainda não devem ser considerados testados ou aprovados para lançamento.
