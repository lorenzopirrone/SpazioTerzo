extends Node2D

## Diavoletto che rapisce la ragazza.
## La grafica è dentro il nodo "Grafica": per mettere il tuo sprite, aggiungi uno
## Sprite2D dentro "Grafica" e nascondi (o elimina) i poligoni.
## La ragazza rapita va messa come figlia del nodo "Presa".

## Se attivo il diavoletto fluttua su e giù.
@export var fluttua: bool = true
## Di quanti pixel sale e scende mentre fluttua.
@export var ampiezza_fluttuazione: float = 6.0
## Velocità del battito d'ali.
@export var velocita_ali: float = 16.0
## Dove sta la ragazza rispetto al nodo "Presa" quando viene portata via.
@export var posizione_ragazza: Vector2 = Vector2(0, 120)

@onready var _grafica: Node2D = get_node_or_null("Grafica")
@onready var _ali: Node2D = get_node_or_null("Grafica/Ali")
@onready var _presa: Node2D = get_node_or_null("Presa")

var _tempo: float = 0.0
var _scala_normale: Vector2 = Vector2.ONE


func _ready() -> void:
	_scala_normale = scale


func _process(delta: float) -> void:
	_tempo += delta
	if _grafica and fluttua:
		_grafica.position.y = sin(_tempo * 3.0) * ampiezza_fluttuazione
	if _ali:
		_ali.scale.y = 0.55 + 0.45 * absf(sin(_tempo * velocita_ali))


## Prende un nodo (la ragazza) e se lo porta dietro.
func afferra(nodo: Node2D) -> void:
	if _presa == null or nodo == null:
		return
	nodo.reparent(_presa, false)
	nodo.position = posizione_ragazza
	if "spaventata" in nodo:
		nodo.spaventata = true


## Esce rimpicciolito dallo schermo di un cabinato e si ingrandisce.
func appari_da(punto: Vector2, durata: float = 0.6) -> void:
	global_position = punto
	scale = _scala_normale * 0.05
	visible = true
	var tween := create_tween().set_parallel(true)
	tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "scale", _scala_normale, durata)
	tween.tween_property(self, "global_position", punto + Vector2(60, -150), durata)
	await tween.finished


## Vola da "da" ad "a" lungo una curva.
## curvatura negativa = la curva passa più in alto.
## entra_nello_schermo = alla fine si rimpicciolisce come se entrasse in un cabinato.
func vola(da: Vector2, a: Vector2, durata: float, curvatura: float = -250.0,
		entra_nello_schermo: bool = false, nascondi_alla_fine: bool = true) -> void:
	global_position = da
	scale = _scala_normale
	visible = true
	if _grafica:
		_grafica.scale.x = -absf(_grafica.scale.x) if a.x < da.x else absf(_grafica.scale.x)

	var controllo: Vector2 = (da + a) * 0.5 + Vector2(0, curvatura)
	var tween := create_tween()
	tween.tween_method(func(t: float) -> void:
		global_position = da.lerp(controllo, t).lerp(controllo.lerp(a, t), t),
		0.0, 1.0, durata).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if entra_nello_schermo:
		tween.parallel().tween_property(self, "scale", _scala_normale * 0.05, durata * 0.35) \
			.set_delay(durata * 0.65)
	await tween.finished

	if nascondi_alla_fine:
		visible = false
		scale = _scala_normale
