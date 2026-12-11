class_name PlayerGelato
extends PlayerRunner

## Copia del player per il livello 2: al posto del pugno lancia coppe di gelato.
## Si sblocca con gli stessi petali del pugno. Tieni premuto F per caricare,
## lascia F per lanciare: più carichi, più la coppa va veloce e lontano.


@export_group("Gelato")
## Scena della coppa di gelato che viene lanciata (gelato_projectile.tscn).
@export var gelato_scene: PackedScene
## Punto da cui parte la coppa (di solito il nodo "Punch Reference").
@export var gelato_spawn_point: Node2D
## Velocità della coppa con la carica minima (si somma alla velocità del player).
@export var gelato_min_speed: float = 650.0
## Velocità della coppa con la carica piena (si somma alla velocità del player).
@export var gelato_max_speed: float = 1400.0
## Spinta verticale iniziale della coppa: negativa = parte un po' verso l'alto.
@export var gelato_lift: float = -60.0
## Gravità della coppa in volo: più è alta, prima cade.
@export var gelato_gravity: float = 450.0
## Dopo quanti secondi la coppa sparisce se non colpisce niente.
@export var gelato_lifetime: float = 1.6


func _start_punch(power: float) -> void:
	# Nessuna hitbox del pugno: la coppa parte dalla mano e vola via.
	_set_punch_active(false)
	punch_sprite.visible = false
	_punch_timer = punch_duration

	_spawn_gelato(power)
	punch_started.emit(power)


func _spawn_gelato(power: float) -> void:
	if gelato_scene == null:
		push_warning("PlayerGelato: assegna 'Gelato Scene' nell'Inspector.")
		return

	var gelato := gelato_scene.instantiate()
	var level := get_parent()
	if level == null:
		return

	level.add_child(gelato)

	var start_position: Vector2 = global_position
	if gelato_spawn_point != null:
		start_position = gelato_spawn_point.global_position
	gelato.global_position = start_position

	var forward_speed: float = maxf(velocity.x, 0.0) + lerpf(gelato_min_speed, gelato_max_speed, power)
	var launch_velocity := Vector2(forward_speed, gelato_lift)

	if gelato.has_method("launch"):
		gelato.launch(self, launch_velocity, gelato_gravity, gelato_lifetime, power)
