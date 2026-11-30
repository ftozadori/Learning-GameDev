extends Node2D

## Emitido quando o pássaro encosta em um dos canos.
signal hit
## Emitido quando o pássaro passa pelo vão entre os canos.
signal scored

const SPEED := 150.0
const OFFSCREEN_X := -100.0

func _ready() -> void:
	$TopPipe.body_entered.connect(_on_pipe_body_entered)
	$BottomPipe.body_entered.connect(_on_pipe_body_entered)
	$ScoreZone.body_entered.connect(_on_score_zone_body_entered)

func _process(delta: float) -> void:
	position.x -= SPEED * delta
	if position.x < OFFSCREEN_X:
		queue_free()

func _on_pipe_body_entered(body: Node2D) -> void:
	if body.is_in_group("bird"):
		hit.emit()

func _on_score_zone_body_entered(body: Node2D) -> void:
	if body.is_in_group("bird"):
		scored.emit()
