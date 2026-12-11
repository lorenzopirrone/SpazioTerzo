class_name PlayerRunner
extends CharacterBody2D

signal died
signal punch_started(power: float)
signal punch_finished
signal petal_collected(total_petals: int)
signal score_changed(new_score: int)
signal multiplier_progress_changed
signal multiplier_reset
signal multiplier_changed(new_multiplier: float)


const ANIMATION_RUN: StringName = &"Vespro_Run"
const ANIMATION_JUMP: StringName = &"Vespro Jump"
const ANIMATION_FALL: StringName = &"Vespro_Fall"
const ANIMATION_DAMAGE: StringName = &"Vespro_Damage"
const ANIMATION_PUNCH_START: StringName = &"Punch_Start"
const ANIMATION_PUNCH_CHARGE: StringName = &"Punch_Charge"
const ANIMATION_PUNCH_RELEASE: StringName = &"Punch_Release"


@export_group("Movement")
## Velocità orizzontale costante con cui il player avanza.
@export var run_speed: float = 300.0
## Spinta verticale del salto base: più è negativa, più il salto è alto.
@export var jump_velocity: float = -560.0
## Accelerazione di gravità applicata quando il player è in aria.
@export var gravity: float = 1500.0
## Limite massimo della velocità di caduta.
@export var max_fall_speed: float = 1100.0

@export_group("Grind")
@export var grind_hook_front: Node2D
@export var grind_hook_back: Node2D
@export var grind_visual: Sprite2D
@export var grind_spark_particles: GPUParticles2D
@export var grind_audio: AudioStreamPlayer

@export_group("Punch")
## Tempo minimo necessario per iniziare a caricare il cazzotto.
@export var min_charge_time: float = 0.18
## Tempo massimo di carica prima che il colpo raggiunga il suo pieno potere.
@export var max_charge_time: float = 1.0
## Durata dell'animazione/stato del cazzotto una volta rilasciato.
@export var punch_duration: float = 0.18
## Distanza orizzontale del cazzotto rispetto al player.
@export var punch_reach: float = 86.0
## Potenza minima accettata del cazzotto caricato.
@export var punch_min_power: float = 0.35


@export_group("Punch Visuals")
## Sprite del corpo del player (nodo "Vespro"): serve a rimettere dritto il corpo
## quando un'animazione del pugno viene interrotta (es. salto o danno).
@export var body_sprite: Sprite2D
@export var punch_sprite: Sprite2D
@export var punch_charge_sparkle: AnimatedSprite2D
@export var punch_reference: Node2D
@export var punch_charge_reference: Node2D
@export var punch_texture_small: Texture2D
@export var punch_texture_medium: Texture2D
@export var punch_texture_large: Texture2D
@export var punch_release_max_scale: float = 1.5
@export var punch_charge_scale: float = 0.862

var _punch_base_scale: Vector2


@export_group("Punch Rotation")
@export var punch_animation_player: AnimationPlayer
@export var punch_rotation_animation: String = "Punch Rotation"
@export var punch_rotation_min_speed: float = 1.0
@export var punch_rotation_max_speed: float = 5.0

@export var punch_speed_effect: AnimatedSprite2D

@export var effect_min_opacity := 0.0
@export var effect_max_opacity := 1.0
@export var effect_min_speed := 0.5
@export var effect_max_speed := 3.0
@export var effect_color_small: Color = Color.WHITE
@export var effect_color_medium: Color = Color.YELLOW
@export var effect_color_large: Color = Color.RED


@export_group("Runner Feel")
## Finestra di tolleranza dopo aver lasciato una piattaforma per poter ancora saltare.
@export var coyote_time: float = 0.08
## Tempo entro cui un salto premuto poco prima di toccare terra viene eseguito.
@export var jump_buffer_time: float = 0.12
## Percentuale di schermo usata per separare tap salto e hold cazzotto.
@export var punch_screen_split: float = 0.5
## Numero di petali iniziali del player.
@export var start_petals: int = 3


@export_group("Petals / Health")
## Quantità massima di petali che il player può avere.
@export var max_petals: int = 20
## Quantità di petali necessaria per sbloccare i pugni.
@export var punch_unlock_petals: int = 15
## Quantità di petali persa quando il player subisce danno.
@export var damage_petals: int = 3
## Durata dell'immortalità dopo aver ricevuto danno.
@export var invulnerability_time: float = 2.0
## Frequenza con cui il player lampeggia durante l'immortalità.
@export var invulnerability_flash_interval: float = 0.085
## Distanza orizzontale che il player arretra quando subisce danno.
@export var knockback_distance: float = 96.0
## Spinta verticale iniziale del rimbalzo dopo il danno.
@export var knockback_lift_velocity: float = -460.0
## Tempo entro cui il player raggiunge la posizione di knockback.
@export var knockback_duration: float = 0.32


@export_group("Audio")
@export var damage_sounds: Array[AudioStream] = []
@export var jump_audio: AudioStreamPlayer
@export var release_audio: AudioStreamPlayer


@export_group("Score")
@export var distance_score_multiplier: float = 1.0
@export var petal_score_value: int = 100




@export_group("Score Multiplier")
## Quanto serve per riempire completamente la barra.
@export var multiplier_bar_max: float = 100.0
## Percentuale inizio barra nuova (40%).
@export var multiplier_bar_start: float = 0.4
## Quanto velocemente la barra scende col tempo.
@export var multiplier_decay_speed: float = 10.0
## Velocità di caricamento della barra mentre il player è sul grind.
@export var grind_multiplier_progress_per_second: float = 15.0


@onready var punch_area: Area2D = $PunchArea
@onready var punch_collision: CollisionShape2D = $PunchArea/CollisionShape2D
@onready var punch_shape: RectangleShape2D = punch_collision.shape as RectangleShape2D
@onready var charge_bar: Node2D = $ChargeBar
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var damage_audio: AudioStreamPlayer = $DamageAudio
@onready var music_player: AudioStreamPlayer = $"../Guaglio_Theme"
@onready var score_text: Label = $ScoreText

var _charge_time: float = 0.0
var _is_charging: bool = false
var _punch_timer: float = 0.0

var _press_duration: float = 0.0
var _press_active: bool = false
var _press_started_on_punch: bool = false

@export_group("Touch Controls")
## Tempo di pressione necessario per iniziare a caricare il pugno.
@export var punch_hold_threshold: float = 0.18

@export_group("Flappy Mode")
## Gravità usata nella modalità volo (sezione stile Flappy Bird).
@export var flappy_gravity: float = 1300.0
## Spinta verso l'alto di ogni battito d'ali (più è negativa, più sale).
@export var flappy_flap_velocity: float = -520.0
## Velocità massima di caduta nella modalità volo.
@export var flappy_max_fall_speed: float = 750.0

## Se true il salto diventa un "battito d'ali" utilizzabile anche in aria.
var flappy_mode: bool = false
var _scripted_motion: bool = false

var _coyote_timer: float = 0.0
var _jump_buffer_timer: float = 0.0
var _punch_touch_index: int = -1
var _dead: bool = false
var _petals: int = 0
var _invulnerability_timer: float = 0.0
var _knockback_timer: float = 0.0
var _triangle_obstacles: Array[Area2D] = []
var _knockback_start_x: float = 0.0
var _music_waiting_for_return: bool = false
var _trampoline_boost_timer: float = 0.0
var _trampoline_boost_speed: float = 0.0
var _knockback_target_x: float = 0.0
var _flash_timer: float = 0.0
var _base_modulate: Color = Color.WHITE
var _grind_active: bool = false
var _current_animation: StringName = &""
var _damage_animation_timer: float = 0.0
var _is_punch_releasing: bool = false
var _score: int = 0
var _coins_collected: int = 0
var _score_distance: float = 0.0
var _super_petals_collected: Array[int] = []
var _last_score_x: float = 0.0
var _last_punch_charge_stage: int = -1
var _multiplier_bar: float = 0.0
var _score_multiplier: float = 1.0


func _ready() -> void:
	_base_modulate = modulate
	_petals = clampi(start_petals, 0, max_petals)
	_set_punch_active(false)
	_update_charge_bar(0.0)
	_update_damage_flash(0.0)
	_punch_base_scale = punch_sprite.scale
	_last_score_x = global_position.x
	score_text.visible = false
	if grind_visual != null:
		grind_visual.visible = false

	_multiplier_bar = multiplier_bar_max * multiplier_bar_start

	if punch_speed_effect:
		punch_speed_effect.visible = false
		punch_speed_effect.stop()
		punch_speed_effect.modulate.a = 0.0

	play_animation(ANIMATION_RUN)

func play_animation(animation_name: StringName) -> void:
	if _current_animation == animation_name:
		return

	if not animation_player.has_animation(animation_name):
		return

	# Se un'altra animazione interrompe il rilascio del pugno, lo stato di
	# rilascio va chiuso, altrimenti il player resta bloccato su un frame.
	if animation_name != ANIMATION_PUNCH_RELEASE:
		_is_punch_releasing = false

	# Le animazioni di salto/caduta/danno non hanno una traccia di rotazione:
	# rimettiamo dritto il corpo nel caso il pugno l'avesse lasciato inclinato.
	if body_sprite != null and not _is_punch_animation(animation_name):
		body_sprite.rotation = 0.0

	_current_animation = animation_name
	animation_player.play(animation_name)
	_update_animation_speed()


func play_damage_sound() -> void:
	if damage_sounds.is_empty():
		return

	damage_audio.stream = damage_sounds.pick_random()
	damage_audio.play()


func _process(_delta: float) -> void:
	_update_animation_speed()


func _physics_process(delta: float) -> void:
	if _dead:
		return

	if _multiplier_bar > 0.0:
		_multiplier_bar = maxf(
			_multiplier_bar - multiplier_decay_speed * delta,
			0.0
		)

	if _multiplier_bar <= 0.0:
		reset_multiplier()

	if _damage_animation_timer > 0.0:
		_damage_animation_timer = maxf(_damage_animation_timer - delta, 0.0)

	if _invulnerability_timer > 0.0:
		if _triangle_obstacles.is_empty():
			_invulnerability_timer = maxf(
					_invulnerability_timer - delta,
				0.0
			)

	# Movimento guidato da un altro nodo (es. giro della morte):
	# la posizione la decide lui, qui aggiorniamo solo punteggio ed effetti.
	if _scripted_motion:
		_update_damage_flash(delta)
		_update_distance_score()
		return

	if _grind_active:
		velocity = Vector2.ZERO
		_update_damage_flash(delta)
		move_and_slide()
		_update_distance_score()
		add_multiplier_progress(grind_multiplier_progress_per_second * delta)
		return

	if _knockback_timer > 0.0:
		_knockback_timer = maxf(_knockback_timer - delta, 0.0)

		if knockback_duration > 0.0:
			var knockback_progress: float = 1.0 - (_knockback_timer / knockback_duration)
			knockback_progress = clampf(knockback_progress, 0.0, 1.0)

			var eased_progress: float = 1.0 - pow(1.0 - knockback_progress, 2.0)
			var desired_x: float = lerpf(
				_knockback_start_x,
				_knockback_target_x,
				eased_progress
			)

			velocity.x = (desired_x - global_position.x) / maxf(delta, 0.0001)
		else:
			global_position.x = _knockback_target_x
			velocity.x = 0.0
	else:
		if _trampoline_boost_timer > 0.0:
			_trampoline_boost_timer = maxf(
				_trampoline_boost_timer - delta,
				0.0
			)
			velocity.x = maxf(run_speed, _trampoline_boost_speed)
		else:
			velocity.x = run_speed

	if is_on_floor():
		_coyote_timer = coyote_time
	else:
		_coyote_timer = maxf(_coyote_timer - delta, 0.0)
		var current_gravity: float = flappy_gravity if flappy_mode else gravity
		var current_max_fall: float = flappy_max_fall_speed if flappy_mode else max_fall_speed
		velocity.y = minf(
			velocity.y + current_gravity * delta,
			current_max_fall
		)

	if _jump_buffer_timer > 0.0:
		_jump_buffer_timer -= delta

		if _coyote_timer > 0.0:
			_jump()



	if _press_active and not _press_started_on_punch:
		_press_duration += delta

	if _press_active \
	and not _press_started_on_punch \
	and _press_duration >= punch_hold_threshold \
	and _petals >= punch_unlock_petals:
		_press_started_on_punch = true
		_begin_punch_charge()

	if _is_charging:
		_charge_time = minf(_charge_time + delta, max_charge_time)
		print("CHARGING: ", _is_charging, " | Carica: ", _charge_time)
		_update_charge_bar(_charge_time / max_charge_time)
		_update_punch_rotation()
		_update_punch_texture()

	if _punch_timer > 0.0:
		_punch_timer -= delta

	if _punch_timer <= 0.0 and not _is_charging:
		_punch_timer = 0.0
		_set_punch_active(false)
		punch_finished.emit()
		punch_sprite.visible = false

	_update_damage_flash(delta)
	move_and_slide()
	if _music_waiting_for_return and _knockback_timer <= 0.0 and global_position.x >= _knockback_start_x:
		_music_waiting_for_return = false
		music_player.stream_paused = false
	_update_distance_score()
	_update_movement_animation()



func _input(event: InputEvent) -> void:
	if _dead:
		return

	# Tastiera: Spazio = salto, F = carica/rilascio pugno.
	if event.is_action("runner_jump"):
		if event.is_pressed() and not event.is_echo():
			_on_jump_key_pressed()
		return

	if event.is_action("runner_punch"):
		if event.is_echo():
			return
		if event.is_pressed():
			_on_punch_key_pressed()
		else:
			_on_punch_key_released()
		return

	if event is InputEventScreenTouch:
		_handle_unified_press(event.pressed, event.index)

	elif event is InputEventMouseButton \
	and event.button_index == MOUSE_BUTTON_LEFT:
		_handle_unified_press(event.pressed, -1)



func take_hit() -> void:
	if _dead or _invulnerability_timer > 0.0 or _scripted_motion:
		return

	reset_multiplier()
	_end_grind()

	_is_charging = false
	_is_punch_releasing = false
	_charge_time = 0.0
	_update_charge_bar(0.0)
	punch_sprite.visible = false
	if punch_animation_player != null:
		punch_animation_player.stop()

	if punch_charge_sparkle:
		punch_charge_sparkle.visible = false
		punch_charge_sparkle.stop()

	if punch_speed_effect:
		punch_speed_effect.visible = false
		punch_speed_effect.stop()
		punch_speed_effect.modulate.a = 0.0

	# Perdiamo i petali in base al danno ricevuto.
	_petals = max(_petals - damage_petals, 0)
	petal_collected.emit(_petals)

	# Se i petali arrivano a zero, il player muore.
	if _petals <= 0:
		_dead = true
		velocity = Vector2.ZERO
		died.emit()
		return

	_invulnerability_timer = invulnerability_time
	_knockback_timer = knockback_duration
	_damage_animation_timer = knockback_duration
	_knockback_start_x = global_position.x
	_music_waiting_for_return = true
	_knockback_target_x = _knockback_start_x - knockback_distance
	_flash_timer = 0.0
	velocity.x = 0.0
	velocity.y = knockback_lift_velocity

	music_player.stream_paused = true
	play_damage_sound()
	play_animation(ANIMATION_DAMAGE)


func apply_jump_impulse(
	vertical_velocity: float,
	horizontal_boost: float = 0.0
) -> void:
	if _dead:
		return

	_end_grind()
	velocity.y = vertical_velocity

	if horizontal_boost > 0.0:
		_trampoline_boost_speed = run_speed + horizontal_boost
		_trampoline_boost_timer = 0.8

	velocity.x = maxf(velocity.x, run_speed + horizontal_boost)

	_coyote_timer = 0.0
	_jump_buffer_timer = 0.0


func collect_petal(value: int = 1) -> void:
	if _dead:
		return

	_petals = clampi(_petals + max(value, 0), 0, max_petals)
	petal_collected.emit(_petals)

	var score_gained: int = int(value * petal_score_value * _score_multiplier)

	_score += score_gained
	score_changed.emit(_score)

	_show_floating_score(score_gained)

	add_multiplier_progress(15.0)


func get_petals() -> int:
	return _petals


func get_score_distance() -> float:
	return _score_distance


func is_knockback_active() -> bool:
	return _knockback_timer > 0.0

func enter_triangle_obstacle(obstacle: Area2D) -> void:
	if not _triangle_obstacles.has(obstacle):
		_triangle_obstacles.append(obstacle)

	_invulnerability_timer = maxf(_invulnerability_timer, invulnerability_time)
	_flash_timer = 0.0

func exit_triangle_obstacle(obstacle: Area2D) -> void:
	_triangle_obstacles.erase(obstacle)


func begin_grind() -> void:
	if _dead:
		return 
	if grind_spark_particles != null:
		grind_spark_particles.emitting = true

	_grind_active = true
	velocity = Vector2.ZERO
	_coyote_timer = 0.0
	_jump_buffer_timer = 0.0
	if grind_visual != null:
		grind_visual.visible = true
	if grind_audio != null and not grind_audio.playing:
		grind_audio.play()


func end_grind() -> void:
	_grind_active = false
	global_rotation = 0.0
	if grind_visual != null:
		grind_visual.visible = false
	print("STOCAZZO")
	
	if grind_spark_particles != null:
		grind_spark_particles.emitting = false
	
	if grind_audio != null:
		grind_audio.stop()

func is_grinding() -> bool:
	return _grind_active


func _update_damage_flash(delta: float) -> void:
	if _invulnerability_timer > 0.0:
		_flash_timer += delta
		var blink_phase := fmod(_flash_timer, invulnerability_flash_interval)
		var alpha := 1.0 if blink_phase < invulnerability_flash_interval * 0.5 else 0.2

		modulate = Color(
			_base_modulate.r,
			_base_modulate.g,
			_base_modulate.b,
			alpha
		)
	else:
		modulate = _base_modulate



func _handle_unified_press(pressed: bool, touch_index: int) -> void:
	if pressed:
		if _press_active:
			return

		_press_active = true
		_press_duration = 0.0
		_press_started_on_punch = false
		_punch_touch_index = touch_index

	else:
		if not _press_active:
			return

		if touch_index != _punch_touch_index:
			return

		_press_active = false

		if _press_started_on_punch and _is_charging:
			_release_punch()
		elif not _press_started_on_punch:
			if _grind_active:
				_end_grind()
				_jump()
			else: 
				_buffer_jump()

		_press_duration = 0.0
		_press_started_on_punch = false
		_punch_touch_index = -1



func _buffer_jump() -> void:
	if _dead or _scripted_motion:
		return

	# In modalità volo ogni pressione è un battito d'ali, anche in aria.
	if flappy_mode:
		_flap()
		return

	_jump_buffer_timer = jump_buffer_time


func _on_jump_key_pressed() -> void:
	if _scripted_motion:
		return

	if _grind_active:
		_end_grind()
		_jump()
	else:
		_buffer_jump()


func _on_punch_key_pressed() -> void:
	if _is_charging:
		return

	# _begin_punch_charge controlla da solo se il pugno è sbloccato.
	_begin_punch_charge()


func _on_punch_key_released() -> void:
	if _is_charging:
		_release_punch()


func _flap() -> void:
	velocity.y = flappy_flap_velocity
	_coyote_timer = 0.0
	_jump_buffer_timer = 0.0

	if not _is_charging and not _is_punch_releasing:
		play_animation(ANIMATION_JUMP)

	if jump_audio != null:
		jump_audio.play()


## Attiva/disattiva la modalità volo (sezione stile Flappy Bird).
func set_flappy_mode(enabled: bool) -> void:
	flappy_mode = enabled
	_jump_buffer_timer = 0.0


## Un altro nodo (es. giro della morte) prende il controllo della posizione.
func begin_scripted_motion() -> void:
	if _dead:
		return

	_end_grind()
	_scripted_motion = true
	velocity = Vector2.ZERO
	_coyote_timer = 0.0
	_jump_buffer_timer = 0.0
	_knockback_timer = 0.0
	play_animation(ANIMATION_RUN)


## Restituisce il controllo al player alla fine del movimento guidato.
func end_scripted_motion() -> void:
	_scripted_motion = false
	global_rotation = 0.0
	velocity = Vector2(run_speed, 0.0)


func is_in_scripted_motion() -> bool:
	return _scripted_motion


## Sposta subito il player (es. entrando in un cabinato) senza regalare
## punti distanza per lo spostamento.
func teleport_to(new_position: Vector2) -> void:
	_end_grind()

	# Annulla un eventuale rinculo da danno, altrimenti riporterebbe
	# il player indietro verso il punto in cui è stato colpito.
	_knockback_timer = 0.0
	if _music_waiting_for_return:
		_music_waiting_for_return = false
		if music_player != null:
			music_player.stream_paused = false

	global_position = new_position
	velocity.y = 0.0
	_last_score_x = new_position.x


func _begin_punch_charge() -> void:
	if _dead:
		return

	if _petals < punch_unlock_petals:
		return

	_is_charging = true
	_is_punch_releasing = false
	_charge_time = 0.0
	_last_punch_charge_stage = -1
	
	_set_punch_active(false)

	if punch_charge_sparkle:
		punch_charge_sparkle.visible = false
		punch_charge_sparkle.stop()
		punch_charge_sparkle.frame = 0

	if punch_charge_reference:
		punch_sprite.global_position = punch_charge_reference.global_position

	play_animation(ANIMATION_PUNCH_START)

	if punch_charge_reference:
		punch_sprite.global_position = punch_charge_reference.global_position

	punch_sprite.visible = true
	punch_sprite.scale = Vector2.ONE * punch_charge_scale
	punch_animation_player.play(punch_rotation_animation)

	_update_charge_bar(0.0)

	if punch_speed_effect:
		punch_speed_effect.visible = true
		punch_speed_effect.play()


func _release_punch() -> void:
	if not _is_charging or _dead:
		return

	_is_charging = false
	punch_animation_player.stop()

	if punch_speed_effect:
		punch_speed_effect.stop()
		punch_speed_effect.visible = false
		punch_speed_effect.modulate.a = 0.0

	if punch_charge_sparkle:
		punch_charge_sparkle.visible = false
		punch_charge_sparkle.stop()
		punch_charge_sparkle.frame = 0

	# Se la carica è troppo breve, annulliamo il pugno.
	if _charge_time < min_charge_time:
		_charge_time = 0.0
		_update_charge_bar(0.0)
		_is_punch_releasing = false
		punch_sprite.visible = false
		return

	# Da qui in poi il pugno è valido.
	_is_punch_releasing = true

	if punch_reference:
		punch_sprite.global_position = punch_reference.global_position

	play_animation(ANIMATION_PUNCH_RELEASE)
	
	if release_audio != null:
		release_audio.play()

	var power := clampf(
		_charge_time / max_charge_time,
		punch_min_power,
		1.0
	)

	_update_charge_bar(0.0)
	_start_punch(power)

	var charge_progress := _charge_time / max_charge_time

	punch_sprite.scale = _punch_base_scale * lerpf(
		1.0,
		punch_release_max_scale,
		charge_progress
	)


func _jump() -> void:
	velocity.y = jump_velocity

	# Se stiamo caricando o rilasciando il pugno, il salto non deve
	# interrompere l'animazione del pugno.
	if not _is_charging and not _is_punch_releasing:
		play_animation(ANIMATION_JUMP)
	_coyote_timer = 0.0
	_jump_buffer_timer = 0.0
	if grind_visual != null:
		grind_visual.visible = false
	
	if jump_audio != null:
		jump_audio.play()


func _start_punch(power: float) -> void:
	# Portata della hitbox proporzionale alla carica.
	punch_shape.size.x = punch_reach * power
	punch_collision.position.x = 24.0 + (punch_shape.size.x * 0.5)

	# Il pugno parte dalla posizione normale.
	punch_sprite.visible = true

	_punch_timer = punch_duration
	_set_punch_active(true)
	punch_started.emit(power)


func _set_punch_active(active: bool) -> void:
	punch_area.monitoring = active
	punch_area.visible = active
	punch_collision.disabled = not active


func _update_charge_bar(amount: float) -> void:
	charge_bar.scale.x = clampf(amount, 0.0, 1.0)


func _update_movement_animation() -> void:
	if _damage_animation_timer > 0.0:
		return

	if _is_punch_releasing:
		return

	# Durante la carica teniamo la posa del pugno anche in aria:
	# prima in aria partivano salto/caduta e il pugno restava "staccato" dal corpo.
	if _is_charging:
		play_animation(ANIMATION_PUNCH_CHARGE)
		return

	if is_on_floor():
		play_animation(ANIMATION_RUN)
	elif velocity.y < 0.0:
		play_animation(ANIMATION_JUMP)
	else:
		play_animation(ANIMATION_FALL)


func _is_punch_animation(animation_name: StringName) -> bool:
	return animation_name == ANIMATION_PUNCH_START \
		or animation_name == ANIMATION_PUNCH_CHARGE \
		or animation_name == ANIMATION_PUNCH_RELEASE


func _update_animation_speed() -> void:
	if _current_animation == ANIMATION_RUN:
		animation_player.speed_scale = run_speed / 300.0
	else:
		animation_player.speed_scale = 1.0


func _end_grind() -> void:
	if _grind_active:
		_grind_active = false

	if grind_spark_particles != null:
		grind_spark_particles.emitting = false

	if grind_visual != null:
		grind_visual.visible = false
	
	if grind_audio != null:
		grind_audio.stop()

func _find_node_in_group_recursive(root: Node, group_name: StringName) -> Node:
	if root.is_in_group(group_name):
		return root

	for child in root.get_children():
		var found := _find_node_in_group_recursive(child, group_name)

		if found != null:
			return found

	return null


func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name == ANIMATION_PUNCH_START and _is_charging:
		play_animation(ANIMATION_PUNCH_CHARGE)

	elif anim_name == ANIMATION_PUNCH_RELEASE:
		_is_punch_releasing = false


func _update_punch_rotation() -> void:
	var charge_ratio := _charge_time / max_charge_time
	charge_ratio = clamp(charge_ratio, 0.0, 1.0)

	# Velocità rotazione del pugno.
	var current_speed : float = lerp(
		punch_rotation_min_speed,
		punch_rotation_max_speed,
		charge_ratio
	)

	punch_animation_player.speed_scale = current_speed

	# Effetto velocità.
	if punch_speed_effect:
		punch_speed_effect.speed_scale = lerp(
			effect_min_speed,
			effect_max_speed,
			charge_ratio
		)

		var alpha : float = lerp(
			effect_min_opacity,
			effect_max_opacity,
			charge_ratio
		)

		punch_speed_effect.modulate.a = alpha


func _update_punch_texture() -> void:
	if not punch_sprite:
		return

	var charge_ratio := _charge_time / max_charge_time
	charge_ratio = clampf(charge_ratio, 0.0, 1.0)

	var current_stage: int

	if charge_ratio < 0.33:
		current_stage = 0
	elif charge_ratio < 0.66:
		current_stage = 1
	else:
		current_stage = 2

	if current_stage != _last_punch_charge_stage:
		_last_punch_charge_stage = current_stage

		if punch_charge_sparkle and current_stage > 0:
			punch_charge_sparkle.visible = true
			punch_charge_sparkle.frame = 0
			punch_charge_sparkle.play()

	if punch_speed_effect:
		if current_stage == 0:
			punch_speed_effect.modulate = effect_color_small
		elif current_stage == 1:
			punch_speed_effect.modulate = effect_color_medium
		else:
			punch_speed_effect.modulate = effect_color_large

	if current_stage == 0:
		punch_sprite.texture = punch_texture_small
	elif current_stage == 1:
		punch_sprite.texture = punch_texture_medium
	else:
		punch_sprite.texture = punch_texture_large


func _update_distance_score() -> void:
	var distance_moved := global_position.x - _last_score_x

	if distance_moved > 0.0:
		_score_distance += distance_moved
		_score += int(distance_moved * distance_score_multiplier)
		score_changed.emit(_score)

	_last_score_x = global_position.x


func get_score() -> int:
	return _score

func register_super_petal(petal_id: int) -> void:
	if petal_id < 1 or petal_id > 3:
		return

	if _super_petals_collected.has(petal_id):
		return

	_super_petals_collected.append(petal_id)


func has_super_petal(petal_id: int) -> bool:
	return _super_petals_collected.has(petal_id)

func register_coin() -> void:
	_coins_collected += 1


func get_coins_collected() -> int:
	return _coins_collected

func _show_floating_score(value: int) -> void:
	var floating_text: Label = score_text.duplicate()

	floating_text.text = str(value)
	floating_text.visible = true
	floating_text.top_level = true
	floating_text.z_index = 1000

	add_child(floating_text)

	floating_text.global_position = score_text.global_position

	# Stato iniziale
	floating_text.modulate.a = 0.0
	floating_text.scale = Vector2.ONE * 0.7

	# Posizione finale
	var target_position: Vector2 = floating_text.global_position + Vector2(0.0, -40.0)

	# Tween
	var tween: Tween = create_tween()

	# Entrata + pop
	tween.set_parallel(true)
	tween.tween_property(
		floating_text,
		"modulate:a",
		1.0,
		0.1
	)
	tween.tween_property(
		floating_text,
		"scale",
		Vector2.ONE * 1.15,
		0.1
	)

	# Movimento verso l'alto
	tween.tween_property(
		floating_text,
		"global_position",
		target_position,
		0.7
	)

	# Torna alla scala normale
	tween.set_parallel(false)
	tween.tween_property(
		floating_text,
		"scale",
		Vector2.ONE,
		0.1
	)

	# Aspetta prima di scomparire
	tween.tween_interval(0.4)

	# Fade out
	tween.tween_property(
		floating_text,
		"modulate:a",
		0.0,
		0.2
	)

	# Elimina la copia
	tween.tween_callback(floating_text.queue_free)



func add_multiplier_progress(value: float) -> void:
	_multiplier_bar += value


	if _multiplier_bar >= multiplier_bar_max:
		_multiplier_bar = multiplier_bar_max * multiplier_bar_start

		if _score_multiplier < 2.0:
			_score_multiplier += 0.25
			multiplier_changed.emit(_score_multiplier)

	multiplier_progress_changed.emit()


func get_multiplier_bar_progress() -> float:
	return clampf(_multiplier_bar / multiplier_bar_max, 0.0, 1.0)


func get_score_multiplier() -> float:
	return _score_multiplier


func reset_multiplier() -> void:
	_score_multiplier = 1.0
	_multiplier_bar = multiplier_bar_max * multiplier_bar_start

	multiplier_reset.emit()
	multiplier_changed.emit(_score_multiplier)



func add_interaction_score(value: int, multiplier_progress: float) -> void:
	var score_gained: int = int(value * _score_multiplier)

	_score += score_gained
	score_changed.emit(_score)

	_show_floating_score(score_gained)
	add_multiplier_progress(multiplier_progress)
