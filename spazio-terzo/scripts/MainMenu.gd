extends Control

## Livello 1.
@export var level_to_load: PackedScene
## Livello 2 - Sala giochi.
@export var level_2_to_load: PackedScene

@export_group("Riferimenti")
## Contenitore con il tasto Gioca.
@export var menu_principale: Control
## Pannello con la scelta dei livelli.
@export var selezione_livelli: Control


func _ready() -> void:
	if menu_principale != null:
		menu_principale.visible = true
	if selezione_livelli != null:
		selezione_livelli.visible = false


func _on_play_button_pressed() -> void:
	# Il tasto Gioca ora apre la scelta dei livelli.
	if selezione_livelli == null:
		_carica_livello(level_to_load)
		return

	if menu_principale != null:
		menu_principale.visible = false
	selezione_livelli.visible = true


func _on_livello_1_button_pressed() -> void:
	_carica_livello(level_to_load)


func _on_livello_2_button_pressed() -> void:
	_carica_livello(level_2_to_load)


func _on_indietro_button_pressed() -> void:
	if selezione_livelli != null:
		selezione_livelli.visible = false
	if menu_principale != null:
		menu_principale.visible = true


func _carica_livello(livello: PackedScene) -> void:
	if livello == null:
		push_error("Nessun livello assegnato!")
		return

	get_tree().change_scene_to_packed(livello)
