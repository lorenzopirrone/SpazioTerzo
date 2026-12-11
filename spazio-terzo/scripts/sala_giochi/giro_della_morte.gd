@tool
extends Node2D

## Giro della morte (stile Sonic).
## Metti il nodo in modo che il fondo del cerchio tocchi il terreno:
## posizione Y del nodo = Y della superficie del terreno - raggio.
## Quando il player tocca l'area "Ingresso" viene portato lungo il cerchio
## alla sua velocità di corsa, poi riprende a correre normalmente.

## Raggio del binario (dove appoggiano i piedi del player).
@export var raggio: float = 320.0:
	set(value):
		raggio = value
		_aggiorna_ingresso()
		queue_redraw()
## Spessore del binario disegnato.
@export var spessore: float = 34.0:
	set(value):
		spessore = value
		queue_redraw()
## Spostamento in avanti tra entrata e uscita. Avviene solo nell'ultimo
## pezzo in basso, così il giro resta un cerchio perfetto.
@export var spostamento_uscita: float = 180.0:
	set(value):
		spostamento_uscita = value
		queue_redraw()
## Distanza tra i piedi e il centro del player (per tenerlo appoggiato al binario).
@export var distanza_centro_player: float = 60.0
## Colore del binario.
@export var colore: Color = Color(0.95, 0.75, 0.15, 1):
	set(value):
		colore = value
		queue_redraw()
## Colore del bordo del binario.
@export var colore_bordo: Color = Color(0.55, 0.3, 0.05, 1):
	set(value):
		colore_bordo = value
		queue_redraw()

var _player: PlayerRunner
var _angolo: float = 0.0
var _attivo: bool = false
var _gia_usato: bool = false


func _ready() -> void:
	_aggiorna_ingresso()
	if Engine.is_editor_hint():
		return

	var ingresso := get_node_or_null("Ingresso") as Area2D
	if ingresso:
		ingresso.body_entered.connect(_on_ingresso_body_entered)


func _draw() -> void:
	var punti := PackedVector2Array()
	var passi := 72
	for i in range(passi + 1):
		var t := TAU * float(i) / float(passi)
		punti.append(_punto_sul_giro(t, raggio + spessore * 0.5))

	draw_polyline(punti, colore_bordo, spessore + 8.0, true)
	draw_polyline(punti, colore, spessore, true)


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint() or not _attivo or _player == null:
		return

	var raggio_percorso: float = maxf(raggio - distanza_centro_player, 10.0)
	_angolo += (maxf(_player.run_speed, 100.0) / raggio_percorso) * delta

	if _angolo >= TAU:
		_angolo = TAU
		_player.global_position = to_global(_punto_sul_giro(TAU, raggio_percorso))
		_player.end_scripted_motion()
		_attivo = false
		return

	_player.global_position = to_global(_punto_sul_giro(_angolo, raggio_percorso))
	# Il player resta "in piedi" sul binario: la testa punta verso il centro.
	_player.global_rotation = -_angolo


func _on_ingresso_body_entered(body: Node2D) -> void:
	if _gia_usato:
		return

	var player := body as PlayerRunner
	if player == null:
		return

	_gia_usato = true
	_player = player
	_angolo = 0.0
	_attivo = true
	_player.begin_scripted_motion()


## Parte finale del giro (da 0 a 1) in cui il binario si sposta verso l'uscita.
@export_range(0.05, 0.5) var tratto_uscita: float = 0.18:
	set(value):
		tratto_uscita = value
		queue_redraw()


## Punto del giro all'angolo t (0 = in basso, poi destra, alto, sinistra).
func _punto_sul_giro(t: float, r: float) -> Vector2:
	var inizio_uscita: float = 1.0 - tratto_uscita
	var avanzamento: float = spostamento_uscita * smoothstep(inizio_uscita, 1.0, t / TAU)
	return Vector2(sin(t) * r + avanzamento, cos(t) * r)


func _aggiorna_ingresso() -> void:
	var ingresso := get_node_or_null("Ingresso") as Node2D
	if ingresso:
		ingresso.position = Vector2(0.0, raggio - distanza_centro_player)
