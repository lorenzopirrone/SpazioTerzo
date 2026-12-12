extends Node2D

## La ragazza che viene rapita dal diavoletto.
## La grafica è dentro il nodo "Grafica": per mettere il tuo sprite, aggiungi uno
## Sprite2D dentro "Grafica" e nascondi (o elimina) i poligoni.
## L'origine del nodo è ai piedi.

## Se attiva si agita (quando il diavoletto la porta via).
@export var spaventata: bool = false
## Velocità dell'agitarsi.
@export var velocita_agitazione: float = 14.0

@onready var _grafica: Node2D = get_node_or_null("Grafica")
@onready var _braccio_sx: Node2D = get_node_or_null("Grafica/BraccioSinistro")
@onready var _braccio_dx: Node2D = get_node_or_null("Grafica/BraccioDestro")

var _tempo: float = 0.0


func _process(delta: float) -> void:
	_tempo += delta
	if _grafica == null:
		return

	if spaventata:
		_grafica.rotation = sin(_tempo * velocita_agitazione) * 0.15
		_grafica.position.y = 0.0
		if _braccio_sx:
			_braccio_sx.rotation = 2.6 + sin(_tempo * velocita_agitazione * 1.3) * 0.4
		if _braccio_dx:
			_braccio_dx.rotation = -2.6 - sin(_tempo * velocita_agitazione * 1.3) * 0.4
	else:
		# Respiro leggero mentre guarda il cabinato.
		_grafica.rotation = 0.0
		_grafica.position.y = sin(_tempo * 2.0) * 1.5
		if _braccio_sx:
			_braccio_sx.rotation = 0.0
		if _braccio_dx:
			_braccio_dx.rotation = 0.0
