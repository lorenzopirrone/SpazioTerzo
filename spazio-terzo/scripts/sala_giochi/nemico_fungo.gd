extends Area2D

## Nemico a fungo (stile Goomba): cammina verso sinistra sul terreno.
## - Se il player gli salta sopra: il nemico viene schiacciato e il player rimbalza.
## - Se il player lo tocca di lato: il player prende danno.
## - Pugno o coppa di gelato lo eliminano.

## Velocità di camminata verso sinistra.
@export var velocita: float = 90.0
## Il nemico inizia a camminare quando il player è più vicino di così (in pixel).
@export var distanza_attivazione: float = 1600.0
## Quanto più in alto del nemico deve essere il centro del player per schiacciarlo.
@export var soglia_schiacciata: float = 55.0
## Rimbalzo del player dopo averlo schiacciato (negativo = verso l'alto).
@export var rimbalzo: float = -560.0

@export_group("Score")
@export var punti: int = 200
@export var progresso_moltiplicatore: float = 15.0

var _morto: bool = false
var _attivo: bool = false
var _player: Node2D


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)


func _physics_process(delta: float) -> void:
	if _morto:
		return

	if not _attivo:
		if _player == null:
			_player = get_tree().get_first_node_in_group("player") as Node2D
		if _player and absf(_player.global_position.x - global_position.x) < distanza_attivazione:
			_attivo = true
		return

	position.x -= velocita * delta


func _on_body_entered(body: Node2D) -> void:
	if _morto:
		return

	var player := body as PlayerRunner
	if player == null:
		return

	var sopra: bool = player.global_position.y < global_position.y - soglia_schiacciata
	if sopra and player.velocity.y >= 0.0:
		player.apply_jump_impulse(rimbalzo)
		player.add_interaction_score(punti, progresso_moltiplicatore)
		_muori(true)
	else:
		player.take_hit()


func _on_area_entered(area: Area2D) -> void:
	if _morto:
		return
	if area.name != "PunchArea" and not area.is_in_group("player_attack"):
		return

	var player: Node = area.get_parent()
	if area.has_method("get_shooter"):
		player = area.get_shooter()
	if player and player.has_method("add_interaction_score"):
		player.add_interaction_score(punti, progresso_moltiplicatore)

	_muori(false)


func _muori(schiacciato: bool) -> void:
	_morto = true
	set_deferred("monitoring", false)
	set_deferred("monitorable", false)

	var tween := create_tween()
	if schiacciato:
		# Si appiattisce verso il basso.
		tween.tween_property(self, "scale", Vector2(scale.x * 1.3, scale.y * 0.25), 0.12)
		tween.tween_interval(0.35)
		tween.tween_property(self, "modulate:a", 0.0, 0.2)
	else:
		# Vola via ruotando.
		tween.set_parallel(true)
		tween.tween_property(self, "position", position + Vector2(260, -320), 0.5)
		tween.tween_property(self, "rotation", TAU, 0.5)
		tween.tween_property(self, "modulate:a", 0.0, 0.5)
		tween.set_parallel(false)
	tween.tween_callback(queue_free)
