extends Node2D

## Cutscene all'inizio del livello 2:
## il player gioca a un cabinato con la ragazza, il diavoletto esce da un altro
## cabinato, rapisce la ragazza e scappa; dopo qualche secondo il player se ne
## accorge ("!") e parte all'inseguimento.
## Se il player parte lontano (per esempio da un PlayerSpawnPoint di prova)
## la cutscene viene saltata.

@export_group("Riferimenti")
@export var player: PlayerRunner
@export var ragazza: Node2D
@export var diavoletto: Node2D
## Cabinato da cui esce il diavoletto.
@export var cabinato_diavoletto: Node2D
## Punto (Marker2D) verso cui scappa il diavoletto con la ragazza.
@export var punto_fuga: Node2D
## Scritta "!" che compare sopra il player quando si accorge del rapimento.
@export var esclamazione: Label
## Punto (Marker2D) su cui resta ferma la camera durante la cutscene.
## Lascia vuoto per lasciare la camera normale.
@export var centro_inquadratura: Node2D

@export_group("Tempi")
## Secondi in cui il player gioca tranquillo prima che succeda qualcosa.
@export var attesa_iniziale: float = 1.5
## Secondi per uscire dallo schermo del cabinato.
@export var durata_uscita_diavoletto: float = 0.6
## Secondi per volare fino alla ragazza.
@export var durata_volo_verso_ragazza: float = 0.9
## Secondi della fuga con la ragazza.
@export var durata_fuga: float = 1.6
## Secondi dopo l'inizio della fuga in cui il player si accorge del rapimento.
@export var attesa_prima_di_accorgersi: float = 2.0
## Secondi in cui resta visibile il "!".
@export var durata_esclamazione: float = 0.9
## Se il player parte più lontano di così dalla ragazza la cutscene viene saltata.
@export var distanza_massima_player: float = 1500.0

## Emesso quando la cutscene finisce e il player parte.
signal finita


func _ready() -> void:
	if esclamazione:
		esclamazione.visible = false
	_avvia.call_deferred()


func _avvia() -> void:
	# Aspettiamo un frame: il livello deve prima applicare l'eventuale PlayerSpawnPoint.
	await get_tree().physics_frame

	if player == null or ragazza == null or diavoletto == null:
		push_warning("CutsceneIniziale: assegna Player, Ragazza e Diavoletto nell'Inspector.")
		return

	if player.global_position.distance_to(ragazza.global_position) > distanza_massima_player:
		ragazza.visible = false
		diavoletto.visible = false
		finita.emit()
		return

	# Camera ferma sulla scena.
	var camera := get_viewport().get_camera_2d()
	if camera and centro_inquadratura:
		camera.set("controllo_esterno", true)
		camera.global_position = centro_inquadratura.global_position
		camera.reset_smoothing()

	# 1) Il player gioca al cabinato (fermo).
	player.begin_scripted_motion()
	if player.animation_player:
		player.animation_player.pause()
	await _aspetta(attesa_iniziale)

	# 2) Il diavoletto salta fuori da un cabinato.
	var uscita: Vector2 = cabinato_diavoletto.global_position if cabinato_diavoletto else diavoletto.global_position
	if cabinato_diavoletto and cabinato_diavoletto.has_method("get_rettangolo_schermo"):
		uscita = cabinato_diavoletto.get_rettangolo_schermo().get_center()
	await diavoletto.appari_da(uscita, durata_uscita_diavoletto)

	# 3) Vola fino alla ragazza e la afferra.
	var sopra_ragazza: Vector2 = ragazza.global_position + Vector2(0, -150)
	await diavoletto.vola(diavoletto.global_position, sopra_ragazza, durata_volo_verso_ragazza, -120.0, false, false)
	diavoletto.afferra(ragazza)
	await _aspetta(0.3)

	# 4) Scappa con la ragazza (non aspettiamo la fine del volo).
	if punto_fuga:
		diavoletto.vola(diavoletto.global_position, punto_fuga.global_position, durata_fuga, -100.0, false, true)
	await _aspetta(attesa_prima_di_accorgersi)

	# 5) Il player si accorge del rapimento.
	if esclamazione:
		esclamazione.global_position = player.global_position + Vector2(-esclamazione.size.x * 0.5, -230)
		esclamazione.pivot_offset = esclamazione.size * 0.5
		esclamazione.scale = Vector2.ZERO
		esclamazione.visible = true
		var pop := create_tween()
		pop.tween_property(esclamazione, "scale", Vector2.ONE * 1.2, 0.15)
		pop.tween_property(esclamazione, "scale", Vector2.ONE, 0.1)
	await _aspetta(durata_esclamazione)
	if esclamazione:
		esclamazione.visible = false

	# 6) Inseguimento! La camera torna a seguire il player.
	if camera and centro_inquadratura:
		camera.set("controllo_esterno", false)
	if player.animation_player:
		player.animation_player.play()
	player.end_scripted_motion()
	finita.emit()


func _aspetta(secondi: float) -> void:
	if secondi > 0.0:
		await get_tree().create_timer(secondi, false).timeout
