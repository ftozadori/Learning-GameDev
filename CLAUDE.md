# CLAUDE.md

Repositório **Learning GameDev** (https://github.com/ftozadori/Learning-GameDev): projetos de estudo de game dev.
Cada jogo fica numa subpasta própria. Hoje: `neon-flap/` (projeto Godot — os caminhos abaixo são relativos a ela).
O `.gitignore` da raiz ignora `.godot/`, `build/` e `*.exe` em qualquer subpasta. O export gera `neon-flap/NeonFlap.exe`, que vai em Releases, não no repo.

## Projeto: Neon Flap (`neon-flap/`)
Jogo estilo Flappy Bird para celular, feito em **Godot 4.7.2** com **GDScript**.
- Orientação retrato, viewport **480x800** (`stretch/mode = canvas_items`, renderer `mobile`).
- Ação de input `jump` definida em `project.godot`.

## Sobre o usuário
Está aprendendo Godot e já programa em **C#**. Ao explicar algo, vale fazer paralelos com C#
(ex.: `signal` ≈ `event`, `@onready` ≈ inicialização no `_Ready`, `preload` ≈ carregar recurso em tempo de compilação).

## Estrutura
- `bird.tscn` / `bird.gd` — o pássaro (`CharacterBody2D`). Gravidade + pulo; entra no grupo `"bird"` no `_ready`.
- `pipe_pair.tscn` / `pipe_pair.gd` — par de canos (`Node2D`) com `TopPipe`, `BottomPipe` e `ScoreZone` (todos `Area2D`, vão de 200 px).
  Move-se para a esquerda, se remove ao sair da tela e emite os sinais `hit` e `scored`.
- `main.tscn` / `main.gd` — cena principal. Contém o `Bird`, o `SpawnTimer` e o `ScoreLabel`.
  Spawna canos, conta pontos e reinicia a cena no game over (colisão ou pássaro fora da tela).
  Máquina de estados `State { PLAYING, PAUSED, COUNTDOWN, GAME_OVER }`.
  - Esc (`ui_cancel`) pausa: `get_tree().paused = true`, toca `PauseSound`, mostra `UI/PauseMenu` com o recorde.
    "Voltar ao jogo" faz contagem de 3 s (`UI/CountdownLabel`) antes de despausar.
  - Game over: pausa a árvore, toca `DefeatSound`, mostra `UI/GameOverMenu` com pontuação/recorde e espera
    o clique em "Jogar novamente" para recarregar a cena.
  - O nó `UI` (CanvasLayer) e os sons de pausa/derrota têm `process_mode = Always` para funcionar com a árvore pausada.
  - Menu de pausa tem `VolumeSlider` (0–100) que ajusta o bus `Master` via `AudioServer` (som de teste ao mudar).
  - Save em `user://save.cfg` via `ConfigFile`: `score/high_score` e `settings/volume`. Sempre gravar os dois juntos (`_save()`).
- `Img/Avatar/` — imagens do personagem. O `bird.tscn` usa `avatar_sem_asas_128.png` (128x128, escala 0.4)
  com hitbox `CapsuleShape2D` (ajustada pelo usuário no editor — não sobrescrever).
  Asas: nó `Wings` (antes do `Sprite2D` na árvore, pra ficar atrás) com `WingsOpen`/`WingsClosed`
  (`asas_abertas_sem_fundo.png` / `asas_fechadas_sem_fundo.png`, escala 0.07, `offset` ancorado na raiz da asa).
  Asa aberta por padrão; fecha por `FLAP_DURATION` (0.3 s) a cada pulo.
- `Img/BackGround/kizuna_background_seamless_960x1600.png` — fundo seamless (bordas esquerda/direita se encaixam).
  Nó `Background` (primeiro filho da Main, script `background.gd`) com 2 `Sprite2D` (escala 0.5) rolando a 40 px/s
  e voltando a cada 480 px. A imagem antiga (`Metrópole Neon sob a Lua.png`) não é mais usada.
- `Img/Pipes/cano_cyberpunk_pixel_art_transparente.png` (416x1528, boca em cima) — usado no `pipe_pair.tscn`:
  cada cano tem `Visual/Pipe` (escala 0.25) + `Visual/Extension` (região só do corpo, pra cobrir até a borda da tela);
  o `TopPipe/Visual` tem `scale.y = -1` (espelhado). Hitbox: `CapShape` (94x52) + `BodyShape` (66x742).
- `sounds/` — efeitos gerados por script: `jump.wav`, `coin.wav` (ponto), `defeat.wav` (game over),
  `bonus.wav` (toca no lugar do pulo normal no primeiro pulo depois de cada 10 pontos), `pause.wav`,
  `countdown_tick.wav` (cada número da contagem) e `countdown_go.wav` (quando o jogo volta).

## Convenções
- GDScript com tipagem estática (`: float`, `:=`, `-> void`).
- Indentação com tabs (padrão do Godot).
- Sinais conectados por código (no `_ready`), não pelo editor.
- Detecção de colisão com o pássaro via grupo `"bird"` (`body.is_in_group("bird")`).
- Arquivos `.tscn` podem ser editados à mão, mas a pasta `.godot/` é gerada e não deve ser versionada.
