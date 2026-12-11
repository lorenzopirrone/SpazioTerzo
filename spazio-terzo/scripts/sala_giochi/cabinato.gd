@tool
extends Node2D

## Cabinato della sala giochi (solo grafica, nessuna collisione).
## Puoi cambiare nome e colori dall'Inspector: si aggiornano anche nell'editor.

## Scritta sull'insegna in alto.
@export var nome: String = "ARCADE":
	set(value):
		nome = value
		_aggiorna()
## Colore del mobile.
@export var colore_mobile: Color = Color(0.18, 0.12, 0.35, 1):
	set(value):
		colore_mobile = value
		_aggiorna()
## Colore dello schermo.
@export var colore_schermo: Color = Color(0.2, 0.9, 1, 1):
	set(value):
		colore_schermo = value
		_aggiorna()
## Colore dell'insegna.
@export var colore_insegna: Color = Color(1, 0.3, 0.7, 1):
	set(value):
		colore_insegna = value
		_aggiorna()


func _ready() -> void:
	_aggiorna()


func _aggiorna() -> void:
	if not is_inside_tree():
		return

	var mobile := get_node_or_null("Mobile") as Polygon2D
	var schermo := get_node_or_null("Schermo") as Polygon2D
	var insegna := get_node_or_null("Insegna") as Polygon2D
	var scritta := get_node_or_null("Scritta") as Label

	if mobile:
		mobile.color = colore_mobile
	if schermo:
		schermo.color = colore_schermo
	if insegna:
		insegna.color = colore_insegna
	if scritta:
		scritta.text = nome
		# Più il nome è lungo, più la scritta diventa piccola per stare nell'insegna.
		var dimensione: int = clampi(int(165.0 / maxf(float(nome.length()), 1.0)), 12, 24)
		scritta.add_theme_font_size_override("font_size", dimensione)


## Rettangolo dello schermo in coordinate del mondo (usato per "entrare" nel cabinato).
func get_rettangolo_schermo() -> Rect2:
	var schermo := get_node_or_null("Schermo") as Polygon2D
	if schermo == null or schermo.polygon.is_empty():
		return Rect2(global_position + Vector2(-80, -360) * global_scale, Vector2(160, 146) * global_scale)

	var minimo := schermo.to_global(schermo.polygon[0])
	var massimo := minimo
	for punto in schermo.polygon:
		var p := schermo.to_global(punto)
		minimo = minimo.min(p)
		massimo = massimo.max(p)
	return Rect2(minimo, massimo - minimo)
