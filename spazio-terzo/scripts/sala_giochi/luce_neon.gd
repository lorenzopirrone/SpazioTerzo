@tool
extends Node2D

## Luce al neon disegnata con il codice (si vede anche nell'editor).
## Scegli forma, colore e dimensioni dall'Inspector.

enum Forma { LINEA, RETTANGOLO, CERCHIO, ZIGZAG, FRECCIA, STELLA, FULMINE, ONDA }

## Forma del neon.
@export var forma: Forma = Forma.LINEA:
	set(value):
		forma = value
		queue_redraw()
## Colore del neon.
@export var colore: Color = Color(1, 0.2, 0.8, 1):
	set(value):
		colore = value
		queue_redraw()
## Larghezza della forma in pixel.
@export var larghezza: float = 300.0:
	set(value):
		larghezza = value
		queue_redraw()
## Altezza della forma in pixel (per linea e onda conta poco).
@export var altezza: float = 120.0:
	set(value):
		altezza = value
		queue_redraw()
## Spessore del tubo al neon.
@export var spessore: float = 6.0:
	set(value):
		spessore = value
		queue_redraw()
## Quanto è grande e forte l'alone luminoso (0 = niente alone).
@export_range(0.0, 1.0) var alone: float = 0.6:
	set(value):
		alone = value
		queue_redraw()

@export_group("Animazione")
## Se attivo la luce "respira" lentamente.
@export var pulsazione: bool = true
## Velocità della pulsazione.
@export var velocita_pulsazione: float = 1.2
## Se attivo ogni tanto la luce si spegne per un attimo, come un neon vecchio.
@export var sfarfallio: bool = false
## Sfasa la pulsazione rispetto agli altri neon (così non lampeggiano tutti insieme).
@export var sfasamento: float = 0.0

var _tempo: float = 0.0
var _luminosita: float = 1.0
var _spento_per: float = 0.0


func _process(delta: float) -> void:
	if not pulsazione and not sfarfallio:
		if _luminosita != 1.0:
			_luminosita = 1.0
			queue_redraw()
		return

	_tempo += delta
	var nuova: float = 1.0
	if pulsazione:
		nuova = 0.78 + 0.22 * sin((_tempo + sfasamento) * velocita_pulsazione * TAU * 0.5)

	if sfarfallio:
		if _spento_per > 0.0:
			_spento_per -= delta
			nuova *= 0.15
		elif randf() < delta * 0.6:
			_spento_per = randf_range(0.04, 0.18)

	if absf(nuova - _luminosita) > 0.01:
		_luminosita = nuova
		queue_redraw()


func _draw() -> void:
	var punti := _punti()
	if punti.size() < 2:
		return

	var b := _luminosita
	if alone > 0.0:
		for i in range(4):
			var w: float = spessore * (1.0 + (4.0 - float(i)) * 2.2 * alone)
			draw_polyline(punti, Color(colore, 0.06 * b * (1.0 + float(i) * 0.6)), w, true)
	draw_polyline(punti, Color(colore, b), spessore, true)
	draw_polyline(punti, Color(colore.lerp(Color.WHITE, 0.75), b), maxf(spessore * 0.35, 1.0), true)


func _punti() -> PackedVector2Array:
	var w := larghezza * 0.5
	var h := altezza * 0.5
	var p := PackedVector2Array()

	match forma:
		Forma.LINEA:
			p = PackedVector2Array([Vector2(-w, 0), Vector2(w, 0)])
		Forma.RETTANGOLO:
			p = PackedVector2Array([Vector2(-w, -h), Vector2(w, -h), Vector2(w, h), Vector2(-w, h), Vector2(-w, -h)])
		Forma.CERCHIO:
			for i in range(49):
				var a := TAU * float(i) / 48.0
				p.append(Vector2(cos(a) * w, sin(a) * h))
		Forma.ZIGZAG:
			var n := 8
			for i in range(n + 1):
				p.append(Vector2(-w + larghezza * float(i) / float(n), -h if i % 2 == 0 else h))
		Forma.FRECCIA:
			p = PackedVector2Array([
				Vector2(-w, -h * 0.35), Vector2(w * 0.3, -h * 0.35), Vector2(w * 0.3, -h),
				Vector2(w, 0), Vector2(w * 0.3, h), Vector2(w * 0.3, h * 0.35),
				Vector2(-w, h * 0.35), Vector2(-w, -h * 0.35)
			])
		Forma.STELLA:
			for i in range(11):
				var a := -PI * 0.5 + TAU * float(i) / 10.0
				var r := 1.0 if i % 2 == 0 else 0.45
				p.append(Vector2(cos(a) * w * r, sin(a) * h * r))
		Forma.FULMINE:
			p = PackedVector2Array([
				Vector2(w * 0.2, -h), Vector2(-w * 0.5, h * 0.1), Vector2(0, h * 0.1),
				Vector2(-w * 0.2, h), Vector2(w * 0.5, -h * 0.1), Vector2(0, -h * 0.1), Vector2(w * 0.2, -h)
			])
		Forma.ONDA:
			for i in range(41):
				var x := -w + larghezza * float(i) / 40.0
				p.append(Vector2(x, sin(float(i) / 40.0 * TAU * 2.0) * h))
	return p
