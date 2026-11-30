# 🎮 Learning GameDev

Minha jornada aprendendo desenvolvimento de jogos com **Godot 4** e **GDScript**, vindo do C#.

## 🌃 Projeto 1 — Neon Flap

📁 Pasta: [`neon-flap/`](neon-flap)

Um jogo estilo Flappy Bird para celular (retrato, 480x800), ambientado numa metrópole cyberpunk em pixel art.
Desvie das torres neon, acumule pontos e tente bater o seu recorde.

<!-- Coloque um print ou GIF do jogo aqui, por exemplo:
![Gameplay](docs/gameplay.gif)
-->

### ⬇️ Jogar

Baixe o executável para Windows na página de [**Releases**](../../releases/latest) e é só abrir. Não precisa instalar nada.

> O Windows pode mostrar "O Windows protegeu o computador" porque o executável não tem assinatura digital.
> Clique em **Mais informações → Executar assim mesmo**.

### 🕹️ Controles

| Tecla | Ação |
|-------|------|
| `Espaço` | Pular / bater as asas |
| `Esc` | Pausar |

### ✨ Funcionalidades

- Personagem com asas que batem a cada pulo
- Canos cyberpunk com hitbox ajustada (boca + corpo), gerados em alturas aleatórias
- Fundo seamless rolando em loop (efeito parallax)
- Efeitos sonoros retrô: pulo, moeda, bônus a cada 10 pontos, derrota, pausa e contagem regressiva
- Menu de pausa com recorde pessoal, controle de volume e contagem de 3 s antes de voltar
- Tela de fim de jogo com pontuação e recorde salvo entre sessões

### 🧠 O que eu aprendi

- **Cenas e nós**: montar o jogo como uma árvore de cenas reutilizáveis (`bird`, `pipe_pair`, `main`)
- **Física 2D**: `CharacterBody2D` com gravidade e `Area2D` para detectar colisões e pontuação
- **Sinais** (o equivalente aos `event` do C#) para comunicar canos → cena principal
- **Pausa** com `get_tree().paused` e `process_mode` para manter a UI funcionando
- **`await`** com sinais e timers para a contagem regressiva
- **Salvar dados** com `ConfigFile` em `user://`
- **Áudio** com `AudioStreamPlayer` e o bus `Master` do `AudioServer`
- **Exportar** o jogo para Windows

### 🛠️ Rodando o projeto

1. Instale o [Godot 4.7](https://godotengine.org/download)
2. Clone o repositório e, no Godot, importe o `neon-flap/project.godot`
3. Aperte `F5`

### 📁 Estrutura

```
neon-flap/
├── main.tscn / main.gd           # Cena principal: spawn, pontos, pausa, game over, recorde
├── bird.tscn / bird.gd           # Personagem: gravidade, pulo, asas e sons
├── pipe_pair.tscn / pipe_pair.gd # Par de canos: movimento, colisão e pontuação
├── background.gd                 # Fundo rolando em loop
├── Img/                          # Sprites (avatar, canos, fundo)
└── sounds/                       # Efeitos sonoros
```

---

Feito com 💜 e [Godot Engine](https://godotengine.org).
