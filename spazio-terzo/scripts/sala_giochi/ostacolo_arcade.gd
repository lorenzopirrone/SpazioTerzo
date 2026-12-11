extends Area2D

## Ostacolo semplice: se il player lo tocca prende danno.
## Se "distruttibile" è attivo, il pugno o la coppa di gelato lo eliminano.

## Se attivo, pugno e gelato lo distruggono e danno punti.
@export var distruttibile: bool = false
@export var punti: int = 150
@export var progresso_moltiplicatore: float = 15.0

var _distrutto: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)


func _on_body_entered(body: Node2D) -> void:
	if _distrutto:
		return
	if body.has_method("take_hit"):
		body.take_hit()


func _on_area_entered(area: Area2D) -> void:
	if not distruttibile or _distrutto:
		return
	if area.name != "PunchArea" and not area.is_in_group("player_attack"):
		return

	_distrutto = true
	set_deferred("monitoring", false)
	set_deferred("monitorable", false)

	var player: Node = area.get_parent()
	if area.has_method("get_shooter"):
		player = area.get_shooter()
	if player and player.has_method("add_interaction_score"):
		player.add_interaction_score(punti, progresso_moltiplicatore)

	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "position", position + Vector2(400, -300), 0.6)
	tween.tween_property(self, "rotation", TAU * 1.5, 0.6)
	tween.tween_property(self, "modulate:a", 0.0, 0.6)
	tween.set_parallel(false)
	tween.tween_callback(queue_free)
