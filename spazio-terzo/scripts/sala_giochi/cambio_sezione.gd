extends Area2D

## Trigger che fa entrare/uscire il player da un cabinato.
## Quando il player lo attraversa: schermo nero, cambio di velocità e di
## modalità (normale o volo), titolo della sezione, poi lo schermo torna visibile.

enum Modalita { SALA_GIOCHI, FUNGHI, TURBO, VOLO }

## Che tipo di sezione inizia da qui.
## SALA_GIOCHI = corsa normale, FUNGHI = stile Mario, TURBO = stile Sonic, VOLO = stile Flappy Bird.
@export var modalita: Modalita = Modalita.SALA_GIOCHI
## Velocità di corsa del player in questa sezione.
@export var velocita_corsa: float = 300.0
## Testo grande mostrato durante il cambio (lascia vuoto per non mostrarlo).
@export var titolo_sezione: String = ""

@export_group("Riferimenti")
## Dove viene spostato il player mentre lo schermo è nero (un Marker2D).
## Lascia vuoto per non spostarlo.
@export var destinazione: Node2D
## Il rettangolo nero a schermo intero (nodo "Dissolvenza/Nero" del livello).
@export var dissolvenza: ColorRect
## La scritta al centro dello schermo (nodo "Dissolvenza/Titolo" del livello).
@export var etichetta_titolo: Label

@export_group("Tempi")
## Secondi per diventare nero (e altrettanti per tornare visibile).
@export var durata_dissolvenza: float = 0.25
## Secondi in cui il titolo resta visibile.
@export var durata_titolo: float = 1.4

var _usato: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if _usato:
		return

	var player := body as PlayerRunner
	if player == null:
		return

	_usato = true

	if dissolvenza == null:
		_applica(player)
		_mostra_titolo()
		return

	var tween := create_tween()
	tween.tween_property(dissolvenza, "color:a", 1.0, durata_dissolvenza)
	tween.tween_callback(_applica.bind(player))
	tween.tween_callback(_mostra_titolo)
	tween.tween_property(dissolvenza, "color:a", 0.0, durata_dissolvenza)


func _applica(player: PlayerRunner) -> void:
	player.run_speed = velocita_corsa
	player.set_flappy_mode(modalita == Modalita.VOLO)

	if destinazione != null:
		player.teleport_to(destinazione.global_position)
		_aggancia_camera()


func _aggancia_camera() -> void:
	var camera := get_viewport().get_camera_2d()
	if camera == null:
		return
	if camera.has_method("snap_to_target"):
		camera.snap_to_target()
	camera.reset_smoothing()


func _mostra_titolo() -> void:
	if etichetta_titolo == null or titolo_sezione.is_empty():
		return

	etichetta_titolo.text = titolo_sezione
	etichetta_titolo.modulate.a = 1.0

	var tween := etichetta_titolo.create_tween()
	tween.tween_interval(durata_titolo)
	tween.tween_property(etichetta_titolo, "modulate:a", 0.0, 0.4)
