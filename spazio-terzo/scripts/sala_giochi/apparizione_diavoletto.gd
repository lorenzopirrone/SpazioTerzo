extends Area2D

## Quando il player attraversa quest'area, il diavoletto (con la ragazza)
## vola dal punto di partenza al punto di arrivo.
## Se l'arrivo è un cabinato, alla fine si tuffa dentro il suo schermo.

## Il diavoletto da far volare (un'istanza di diavoletto.tscn, nascosta all'inizio).
@export var diavoletto: Node2D
## Da dove parte il volo (un Marker2D).
@export var partenza: Node2D
## Dove arriva: un Marker2D oppure un cabinato (in quel caso si tuffa nello schermo).
@export var arrivo: Node2D
## Durata del volo in secondi.
@export var durata: float = 1.6
## Quanto è curvo il volo (negativo = passa più in alto).
@export var curvatura: float = -260.0
## Secondi di attesa prima di partire.
@export var ritardo: float = 0.0

var _usato: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	if diavoletto:
		diavoletto.visible = false


func _on_body_entered(body: Node2D) -> void:
	if _usato or not body is PlayerRunner:
		return
	if diavoletto == null or partenza == null or arrivo == null:
		push_warning("ApparizioneDiavoletto: assegna Diavoletto, Partenza e Arrivo nell'Inspector.")
		return

	_usato = true
	if ritardo > 0.0:
		await get_tree().create_timer(ritardo, false).timeout

	var destinazione: Vector2 = arrivo.global_position
	var entra: bool = false
	if arrivo.has_method("get_rettangolo_schermo"):
		destinazione = arrivo.get_rettangolo_schermo().get_center()
		entra = true

	diavoletto.vola(partenza.global_position, destinazione, durata, curvatura, entra, true)
