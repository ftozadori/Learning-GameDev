extends Node2D

enum State { PLAYING, PAUSED, COUNTDOWN, GAME_OVER }

const PIPE_SCENE := preload("res://pipe_pair.tscn")
const SPAWN_X := 560.0
const PIPE_MIN_Y := 250.0
const PIPE_MAX_Y := 550.0
const SCREEN_MARGIN := 50.0
const BONUS_EVERY := 10
const COUNTDOWN_SECONDS := 3
## "user://" é uma pasta de dados do jogo que persiste entre execuções
## (no Windows: %APPDATA%\Godot\app_userdata\<nome do projeto>).
const SAVE_PATH := "user://save.cfg"

var score := 0
var high_score := 0
## Volume geral de 0 a 100 (%).
var volume := 100.0
var state := State.PLAYING

@onready var bird: Bird = $Bird
@onready var spawn_timer: Timer = $SpawnTimer
@onready var score_label: Label = $ScoreLabel
@onready var coin_sound: AudioStreamPlayer = $CoinSound
@onready var defeat_sound: AudioStreamPlayer = $DefeatSound
@onready var pause_sound: AudioStreamPlayer = $PauseSound
@onready var countdown_tick_sound: AudioStreamPlayer = $CountdownTickSound
@onready var countdown_go_sound: AudioStreamPlayer = $CountdownGoSound

@onready var pause_menu: Control = $UI/PauseMenu
@onready var record_label: Label = $UI/PauseMenu/VBox/RecordLabel
@onready var resume_button: Button = $UI/PauseMenu/VBox/ResumeButton
@onready var volume_label: Label = $UI/PauseMenu/VBox/VolumeLabel
@onready var volume_slider: HSlider = $UI/PauseMenu/VBox/VolumeSlider
@onready var countdown_label: Label = $UI/CountdownLabel
@onready var game_over_menu: Control = $UI/GameOverMenu
@onready var final_score_label: Label = $UI/GameOverMenu/VBox/FinalScoreLabel
@onready var best_score_label: Label = $UI/GameOverMenu/VBox/BestScoreLabel
@onready var play_again_button: Button = $UI/GameOverMenu/VBox/PlayAgainButton

func _ready() -> void:
	spawn_timer.timeout.connect(_on_spawn_timer_timeout)
	resume_button.pressed.connect(_on_resume_pressed)
	play_again_button.pressed.connect(_on_play_again_pressed)
	_load_save()
	_update_score_label()
	# Ajusta o slider ANTES de conectar o sinal, pra não disparar o som de teste ao iniciar.
	volume_slider.value = volume
	_apply_volume()
	volume_slider.value_changed.connect(_on_volume_changed)

func _unhandled_input(event: InputEvent) -> void:
	# "ui_cancel" já vem mapeado para Esc por padrão no Godot.
	if event.is_action_pressed("ui_cancel") and state == State.PLAYING:
		get_viewport().set_input_as_handled()
		pause_game()

func _process(_delta: float) -> void:
	# Game over se o pássaro sair da tela (por cima ou por baixo).
	var screen_height := get_viewport_rect().size.y
	if bird.position.y < -SCREEN_MARGIN or bird.position.y > screen_height + SCREEN_MARGIN:
		game_over()

func _on_spawn_timer_timeout() -> void:
	var pipe := PIPE_SCENE.instantiate()
	pipe.position = Vector2(SPAWN_X, randf_range(PIPE_MIN_Y, PIPE_MAX_Y))
	pipe.hit.connect(game_over)
	pipe.scored.connect(_on_pipe_scored)
	add_child(pipe)

func _on_pipe_scored() -> void:
	score += 1
	coin_sound.play()
	_update_score_label()
	if score % BONUS_EVERY == 0:
		bird.queue_bonus_jump()

func _update_score_label() -> void:
	score_label.text = str(score)

# --- Pausa -----------------------------------------------------------------
# Main, Bird e canos param quando a árvore pausa. O nó UI e os sons de
# pausa/derrota têm process_mode = Always, então continuam funcionando.

func pause_game() -> void:
	state = State.PAUSED
	get_tree().paused = true
	pause_sound.play()
	record_label.text = "Recorde: %d" % high_score
	pause_menu.show()
	resume_button.grab_focus()

func _on_resume_pressed() -> void:
	pause_menu.hide()
	state = State.COUNTDOWN
	countdown_label.show()
	for i in range(COUNTDOWN_SECONDS, 0, -1):
		countdown_label.text = str(i)
		countdown_tick_sound.play()
		# SceneTreeTimer roda mesmo com a árvore pausada (process_always = true por padrão).
		await get_tree().create_timer(1.0).timeout
	countdown_label.hide()
	countdown_go_sound.play()
	state = State.PLAYING
	get_tree().paused = false

# --- Game over -------------------------------------------------------------

func game_over() -> void:
	if state == State.GAME_OVER:
		return
	state = State.GAME_OVER
	get_tree().paused = true
	defeat_sound.play()

	var is_new_record := score > high_score
	if is_new_record:
		high_score = score
		_save()

	final_score_label.text = "Pontuação: %d" % score
	if is_new_record:
		best_score_label.text = "Novo recorde: %d!" % high_score
	else:
		best_score_label.text = "Recorde: %d" % high_score
	# Sem grab_focus aqui de propósito: se o jogador estiver apertando Espaço
	# quando morrer, o botão focado seria "clicado" e o jogo reiniciaria na hora.
	game_over_menu.show()

func _on_play_again_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

# --- Volume ----------------------------------------------------------------

func _on_volume_changed(value: float) -> void:
	volume = value
	_apply_volume()
	_save()
	# Som de teste pra ouvir o volume novo (só se não estiver tocando, pra não "metralhar" ao arrastar).
	if not countdown_tick_sound.playing:
		countdown_tick_sound.play()

func _apply_volume() -> void:
	# O bus "Master" (índice 0) é a saída final de todos os sons.
	# O Godot trabalha em decibéis, então convertemos de linear (0..1) para dB.
	var master := AudioServer.get_bus_index("Master")
	AudioServer.set_bus_volume_db(master, linear_to_db(volume / 100.0))
	AudioServer.set_bus_mute(master, volume <= 0.0)
	volume_label.text = "Volume: %d%%" % int(volume)

# --- Save (recorde + volume) -----------------------------------------------

func _load_save() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) == OK:
		high_score = config.get_value("score", "high_score", 0)
		volume = config.get_value("settings", "volume", 100.0)

func _save() -> void:
	var config := ConfigFile.new()
	config.set_value("score", "high_score", high_score)
	config.set_value("settings", "volume", volume)
	config.save(SAVE_PATH)
