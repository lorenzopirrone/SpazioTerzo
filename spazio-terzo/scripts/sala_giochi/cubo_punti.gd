extends StaticBody2D

## Cubo giallo solido (stile blocco "?").
## Quando il player lo colpisce di testa saltando da sotto, dà punti,
## fa un piccolo salto e diventa marrone (usato).

## Punti dati per ogni colpo.
@export var punti: int = 300
## Quante volte si può colpire prima che diventi "usato".
@export var colpi_disponibili: int = 1
## Riempimento della barra moltiplicatore per ogni colpo.
@export var progresso_moltiplicatore: float = 10.0
## Colore del cubo dopo l'ultimo colpo.
@export var colore_usato: Color = Color(0.55, 0.35, 0.2, 1)

@export_group("Riferimenti")
## Nodo grafico del cubo (si muove su e giù quando viene colpito).
@export var grafica: Node2D
## Poligono colorato del cubo (cambia colore quando è usato).
@export var colore_cubo: Polygon2D
## Scritta sul cubo (sparisce quando è usato).
@export var simbolo: Label
## Area sottile sotto il cubo che sente la testa del player.
@export var sensore: Area2D
## Piccola moneta che salta fuori dal cubo.
@export var moneta_effetto: Node2D

var _colpi_rimasti: int = 0


func _ready() -> void:
	_colpi_rimasti = colpi_disponibili
	if sensore:
		sensore.body_entered.connect(_on_sensore_body_entered)
	if moneta_effetto:
		moneta_effetto.visible = false


func _on_sensore_body_entered(body: Node2D) -> void:
	if _colpi_rimasti <= 0:
		return

	var player := body as PlayerRunner
	if player == null:
		return

	# Conta solo se il player arriva da sotto mentre sta salendo.
	if player.global_position.y < global_position.y or player.velocity.y > 0.0:
		return

	_colpi_rimasti -= 1
	player.add_interaction_score(punti, progresso_moltiplicatore)
	_effetto_colpo()

	if _colpi_rimasti <= 0:
		if colore_cubo:
			colore_cubo.color = colore_usato
		if simbolo:
			simbolo.visible = false


func _effetto_colpo() -> void:
	if grafica:
		var start_y := grafica.position.y
		var tween := create_tween()
		tween.tween_property(grafica, "position:y", start_y - 14.0, 0.07)
		tween.tween_property(grafica, "position:y", start_y, 0.09)

	if moneta_effetto:
		moneta_effetto.visible = true
		moneta_effetto.position = Vector2(0, -40)
		moneta_effetto.modulate.a = 1.0
		var coin_tween := create_tween()
		coin_tween.set_parallel(true)
		coin_tween.tween_property(moneta_effetto, "position:y", -130.0, 0.35)
		coin_tween.tween_property(moneta_effetto, "modulate:a", 0.0, 0.35).set_delay(0.15)
