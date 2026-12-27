# O Lotador – Godot (2.5D)

Jogo arcade sobre os lotadores e candongueiros de Luanda. Corre · Chama · Lota · Ganha.

## Versão 2.5D (nova)

A cena principal passou a ser **`scenes/game_3d.tscn`**: um mundo 3D (Godot 4.8, Jolt Physics)
com **sprites billboard** — o estilo visual do jogo 2D mantém-se, mas agora com profundidade real,
câmera elevada em ângulo de 3/4, sombras e cenário construído em 3D (terra, estrada, calçada,
paragens e prédios ao fundo).

### Ficheiros da migração

| Ficheiro | Papel |
| --- | --- |
| `scenes/game_3d.tscn` | Cena principal 2.5D (jogador, táxi, passageiro, NPCs, controlos móveis) |
| `scripts/game_manager_3d.gd` | Ronda: HUD, cronómetro, Kz, XP, energia + cenário 3D procedural |
| `scripts/player_3d.gd` | Nelo: `CharacterBody3D`, movimento no plano XZ, sprint e energia |
| `scripts/camera_rig_3d.gd` | Câmera 2.5D que segue o jogador com suavização |
| `scripts/taxi_3d.gd` | Candongueiro: entra, para na paragem, lota e parte |
| `scripts/passenger_3d.gd` | Passageiro: espera, é chamado e caminha até ao `BoardingZone` |
| `scripts/npc_3d.gd` | Peões que passeiam na calçada |
| `scripts/destination_label_3d.gd` | Rótulo billboard (destino + barra de lotação) |
| `scenes/player_3d.tscn`, `scenes/taxi_3d.tscn`, `scenes/passenger_3d.tscn`, `scenes/npc_3d.tscn` | Cenas 2.5D |

### O que se mantém

- Todas as mecânicas do jogo 2D: chamar (`Espaço`/botão CHAMAR), correr (`Shift`/botão CORRER),
  joystick virtual, energia, cronómetro, Kz, XP e níveis.
- As cenas 2D originais (`scenes/game.tscn` etc.) continuam no projeto para referência;
  para voltar a elas, basta apontar `run/main_scene` no `project.godot`.

### Ajustes finos no editor

- **Tamanho do táxi**: o `TaxiSprite` usa `pixel_size = 0.003`; ajusta conforme a resolução de
  `taxix_up.png` para casar com a caixa de colisão (2.4 × 1.7 unidades).
- **Câmera**: ângulo e distância em `camera_rig_3d.gd` (`offset`).
- **Escala do mundo**: 1 unidade 3D ≈ 100 px do jogo 2D.

## Controlos

- **Mover**: WASD / setas / joystick virtual
- **CHAMAR**: Espaço (chama o passageiro próximo)
- **CORRER**: Shift (gasta energia)
