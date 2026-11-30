extends Node2D

## Fundo rolando em loop infinito para a esquerda.
## A imagem é "seamless": a borda direita se encaixa perfeitamente na esquerda.
## Os filhos são 2 cópias lado a lado. Quando o nó anda 1 tela inteira para a
## esquerda, ele volta para o início — a tela mostra exatamente a mesma coisa,
## então o jogador não percebe o "pulo".

## Mais lento que os canos (150 px/s), pra dar sensação de profundidade (parallax).
const SPEED := 40.0
const TILE_WIDTH := 480.0

func _process(delta: float) -> void:
	position.x -= SPEED * delta
	if position.x <= -TILE_WIDTH:
		position.x += TILE_WIDTH
