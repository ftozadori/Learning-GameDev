class_name Bird
extends CharacterBody2D

const GRAVITY := 1200.0
const JUMP_FORCE := -400.0
## Quanto tempo (em segundos) a asa fica fechada depois de cada pulo.
const FLAP_DURATION := 0.3

## Quando true, o próximo pulo toca o som de bônus em vez do som normal.
var bonus_jump_pending := false
## Tempo restante da batida de asa. Enquanto for > 0, a asa fica fechada.
var flap_time_left := 0.0

@onready var jump_sound: AudioStreamPlayer = $JumpSound
@onready var bonus_sound: AudioStreamPlayer = $BonusSound
@onready var wings_open: Sprite2D = $Wings/WingsOpen
@onready var wings_closed: Sprite2D = $Wings/WingsClosed

func _ready() -> void:
	add_to_group("bird")

func _physics_process(delta: float) -> void:
	velocity.y += GRAVITY * delta
	if Input.is_action_just_pressed("jump"):
		velocity.y = JUMP_FORCE
		flap_time_left = FLAP_DURATION
		_play_jump_sound()
	move_and_slide()

	flap_time_left = maxf(flap_time_left - delta, 0.0)
	_update_wings()

## Asa aberta planando; fecha rapidinho a cada pulo (a "batida" da asa).
func _update_wings() -> void:
	var flapping := flap_time_left > 0.0
	wings_closed.visible = flapping
	wings_open.visible = not flapping

## Chamado pela Main a cada 10 canos: o próximo pulo vira um pulo de bônus.
func queue_bonus_jump() -> void:
	bonus_jump_pending = true

func _play_jump_sound() -> void:
	if bonus_jump_pending:
		bonus_jump_pending = false
		bonus_sound.play()
	else:
		jump_sound.play()
