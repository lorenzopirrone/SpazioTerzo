extends Area2D

## Trigger che porta il player dentro (o fuori da) un cabinato.
##
## Ingresso: il player si ferma davanti al cabinato, cammina fino allo schermo e
## "entra" rimpicciolendosi, mentre la camera zooma finché lo schermo riempie tutto.
## Uscita: il player viene spostato a destinazione e la camera fa lo zoom indietro;
## se c'è un "Cabinato Uscita" il player esce dal suo schermo e scende a terra.

enum Modalita { SALA_GIOCHI, SUPER, SONICA, FLAPPY_BASS }

## Che tipo di sezione inizia da qui.
## SALA_GIOCHI = corsa normale, SUPER = stile Mario, SONICA = stile Sonic, FLAPPY_BASS = volo.
@export var modalita: Modalita = Modalita.SALA_GIOCHI
## Velocità di corsa del player nella nuova sezione.
@export var velocita_corsa: float = 300.0
## Testo grande mostrato appena si arriva (lascia vuoto per non mostrarlo).
@export var titolo_sezione: String = ""

@export_group("Riferimenti")
## Dove arriva il player (un Marker2D). Lascia vuoto per non spostarlo.
@export var destinazione: Node2D
## Cabinato in cui il player entra qui (lascia vuoto se non c'è: la camera zooma sul player).
@export var cabinato_ingresso: Node2D
## Cabinato da cui il player esce a destinazione (lascia vuoto se non c'è).
@export var cabinato_uscita: Node2D
## Rettangolo a schermo intero che si colora durante il passaggio (nodo "Passaggio/Colore").
## Se lo lasci vuoto viene cercato da solo nel gruppo "passaggio_cabinato".
@export var colore_passaggio_rect: ColorRect
## Scritta al centro dello schermo (nodo "Passaggio/Titolo").
## Se la lasci vuota viene cercata da sola nel gruppo "titolo_sezione".
@export var etichetta_titolo: Label

@export_group("Animazione")
## Colore del passaggio se non c'è un cabinato da cui prenderlo.
@export var colore_passaggio: Color = Color(0.1, 0.05, 0.18, 1)
## Secondi per camminare fino al centro del cabinato.
@export var durata_camminata: float = 0.3
## Secondi dello zoom dentro lo schermo.
@export var durata_entrata: float = 0.75
## Secondi dello zoom indietro all'arrivo.
@export var durata_uscita: float = 0.75
## Quanto zooma la camera quando non c'è un cabinato (zoom normale × questo valore).
@export var zoom_senza_cabinato: float = 6.0
## Grandezza del player quando è "dentro lo schermo" (1 = normale).
@export var scala_dentro_schermo: float = 0.08
## Secondi in cui il titolo resta visibile.
@export var durata_titolo: float = 1.4

var _usato: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)

	if colore_passaggio_rect == null:
		colore_passaggio_rect = get_tree().get_first_node_in_group("passaggio_cabinato") as ColorRect
	if etichetta_titolo == null:
		etichetta_titolo = get_tree().get_first_node_in_group("titolo_sezione") as Label


func _on_body_entered(body: Node2D) -> void:
	if _usato:
		return

	var player := body as PlayerRunner
	if player == null or player.is_in_scripted_motion():
		return

	_usato = true
	_esegui_passaggio(player)


func _esegui_passaggio(player: PlayerRunner) -> void:
	var camera := get_viewport().get_camera_2d()
	var scala_normale: Vector2 = player.scale
	var zoom_normale: Vector2 = camera.zoom if camera else Vector2.ONE
	var smoothing_era_attivo: bool = camera.position_smoothing_enabled if camera else false
	var colore: Color = _scegli_colore()

	player.begin_scripted_motion()
	if camera:
		camera.set("controllo_esterno", true)
		camera.position_smoothing_enabled = false

	# ---------- 1) ENTRATA ----------
	var centro_entrata: Vector2 = player.global_position
	var zoom_entrata: Vector2 = zoom_normale * zoom_senza_cabinato

	if cabinato_ingresso != null and cabinato_ingresso.has_method("get_rettangolo_schermo"):
		var schermo: Rect2 = cabinato_ingresso.get_rettangolo_schermo()
		centro_entrata = schermo.get_center()
		zoom_entrata = _zoom_per_riempire(schermo.size)

		# Il player cammina fino a mettersi davanti allo schermo.
		var camminata := create_tween()
		camminata.tween_property(player, "global_position:x", centro_entrata.x, durata_camminata)
		await camminata.finished

	var entrata := create_tween().set_parallel(true)
	entrata.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	entrata.tween_property(player, "global_position", centro_entrata, durata_entrata)
	entrata.tween_property(player, "scale", scala_normale * scala_dentro_schermo, durata_entrata)
	if camera:
		# La camera si centra subito sullo schermo, poi zooma: così lo schermo
		# resta sempre in mezzo alla vista mentre si ingrandisce.
		entrata.tween_property(camera, "global_position", centro_entrata, durata_entrata * 0.4) \
			.set_ease(Tween.EASE_OUT)
		entrata.tween_property(camera, "zoom", zoom_entrata, durata_entrata)
	if colore_passaggio_rect:
		colore_passaggio_rect.color = Color(colore, 0.0)
		entrata.tween_property(colore_passaggio_rect, "color:a", 1.0, durata_entrata * 0.35) \
			.set_delay(durata_entrata * 0.65)
	await entrata.finished

	# ---------- 2) CAMBIO SEZIONE ----------
	player.run_speed = velocita_corsa
	player.set_flappy_mode(modalita == Modalita.FLAPPY_BASS)
	if destinazione != null:
		player.teleport_to(destinazione.global_position)
	var arrivo: Vector2 = player.global_position
	_mostra_titolo()

	# ---------- 3) USCITA ----------
	var centro_uscita: Vector2 = arrivo
	var zoom_uscita: Vector2 = zoom_normale * zoom_senza_cabinato
	if cabinato_uscita != null and cabinato_uscita.has_method("get_rettangolo_schermo"):
		var schermo_uscita: Rect2 = cabinato_uscita.get_rettangolo_schermo()
		centro_uscita = schermo_uscita.get_center()
		zoom_uscita = _zoom_per_riempire(schermo_uscita.size)
		player.global_position = centro_uscita
		player.scale = scala_normale * scala_dentro_schermo

	var camera_finale: Vector2 = arrivo
	if camera:
		camera_finale += Vector2(
			float(camera.get("horizontal_lookahead")) if camera.get("horizontal_lookahead") != null else 0.0,
			float(camera.get("vertical_offset")) if camera.get("vertical_offset") != null else 0.0
		)
		camera.global_position = centro_uscita
		camera.zoom = zoom_uscita

	var uscita := create_tween().set_parallel(true)
	uscita.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	uscita.tween_property(player, "global_position", arrivo, durata_uscita)
	uscita.tween_property(player, "scale", scala_normale, durata_uscita)
	if camera:
		# Prima si allontana dallo schermo, poi si sposta verso la posizione normale.
		uscita.tween_property(camera, "global_position", camera_finale, durata_uscita * 0.7) \
			.set_delay(durata_uscita * 0.3)
		uscita.tween_property(camera, "zoom", zoom_normale, durata_uscita)
	if colore_passaggio_rect:
		uscita.tween_property(colore_passaggio_rect, "color:a", 0.0, durata_uscita * 0.4)
	await uscita.finished

	# ---------- 4) SI RIPARTE ----------
	player.scale = scala_normale
	player.end_scripted_motion()
	if camera:
		camera.zoom = zoom_normale
		camera.set("controllo_esterno", false)
		if camera.has_method("snap_to_target"):
			camera.snap_to_target()
		camera.position_smoothing_enabled = smoothing_era_attivo
		camera.reset_smoothing()


func _scegli_colore() -> Color:
	if cabinato_ingresso != null and cabinato_ingresso.get("colore_schermo") != null:
		return cabinato_ingresso.get("colore_schermo")
	if cabinato_uscita != null and cabinato_uscita.get("colore_schermo") != null:
		return cabinato_uscita.get("colore_schermo")
	return colore_passaggio


## Zoom necessario perché un rettangolo del mondo riempia tutto lo schermo.
func _zoom_per_riempire(dimensione: Vector2) -> Vector2:
	var vista: Vector2 = get_viewport().get_visible_rect().size
	var z: float = maxf(vista.x / maxf(dimensione.x, 1.0), vista.y / maxf(dimensione.y, 1.0)) * 1.08
	return Vector2(z, z)


func _mostra_titolo() -> void:
	if etichetta_titolo == null or titolo_sezione.is_empty():
		return

	etichetta_titolo.text = titolo_sezione
	etichetta_titolo.modulate.a = 1.0

	var tween := etichetta_titolo.create_tween()
	tween.tween_interval(durata_titolo)
	tween.tween_property(etichetta_titolo, "modulate:a", 0.0, 0.4)
