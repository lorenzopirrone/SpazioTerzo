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
