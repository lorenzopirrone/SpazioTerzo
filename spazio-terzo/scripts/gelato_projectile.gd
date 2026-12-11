class_name GelatoProjectile
extends Area2D

## Coppa di gelato lanciata dal PlayerGelato.
## Gli ostacoli la riconoscono perché è nel gruppo "player_attack"
## (come il pugno, che invece si chiama "PunchArea").


## Velocità di rotazione della coppa in volo (gradi al secondo).
@export var spin_speed: float = 480.0
## Dimensione della coppa con carica minima e con carica piena.
@export var min_scale: float = 0.85
@export var max_scale: float = 1.35
## Durata dell'effetto "splat" quando colpisce qualcosa.
@export var splat_duration: float = 0.18

var _velocity: Vector2 = Vector2.ZERO
var _gravity: float = 0.0
var _life_left: float = 1.5
var _shooter: Node = null
var _used: bool = false


func _ready() -> void:
	add_to_group("player_attack")
	area_entered.connect(_on_area_entered)
	body_entered.connect(_on_body_entered)


## Chiamata dal player subito dopo aver creato la coppa.
func launch(shooter: Node, start_velocity: Vector2, gravity_value: float, lifetime: float, power: float) -> void:
	_shooter = shooter
	_velocity = start_velocity
	_gravity = gravity_value
	_life_left = lifetime
	scale = Vector2.ONE * lerpf(min_scale, max_scale, clampf(power, 0.0, 1.0))


## Usata dagli ostacoli per sapere a chi dare i punti.
func get_shooter() -> Node:
	return _shooter


func _physics_process(delta: float) -> void:
	if _used:
		return

	_velocity.y += _gravity * delta
	global_position += _velocity * delta
	rotation_degrees += spin_speed * delta

	_life_left -= delta
	if _life_left <= 0.0:
		queue_free()


func _on_area_entered(area: Area2D) -> void:
	# Si ferma solo sugli ostacoli (layer 3 = valore 4), non su monete o trigger.
	if (area.collision_layer & 4) == 0:
		return
	_splat()


func _on_body_entered(body: Node2D) -> void:
	if body == _shooter or body is PlayerRunner:
		return
	_splat()


func _splat() -> void:
	if _used:
		return

	_used = true
	set_deferred("monitoring", false)
	set_deferred("monitorable", false)

	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "scale", scale * Vector2(1.8, 0.4), splat_duration)
	tween.tween_property(self, "modulate:a", 0.0, splat_duration)
	tween.set_parallel(false)
	tween.tween_callback(queue_free)
