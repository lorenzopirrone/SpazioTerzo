@tool
extends Node2D

## Scritta al neon (es. "ARCADE", "INSERT COIN").
## Cambia testo, colore e grandezza dall'Inspector: si aggiorna anche nell'editor.

## Testo dell'insegna.
@export var testo: String = "ARCADE":
	set(value):
		testo = value
		_aggiorna()
## Colore del neon.
@export var colore: Color = Color(0.2, 0.95, 1, 1):
	set(value):
		colore = value
		_aggiorna()
## Grandezza delle lettere.
@export var dimensione: int = 64:
	set(value):
		dimensione = value
		_aggiorna()

@export_group("Animazione")
## Se attivo la scritta "respira" lentamente.
@export var pulsazione: bool = true
## Se attivo ogni tanto la scritta si spegne per un attimo.
@export var sfarfallio: bool = false
## Sfasa la pulsazione rispetto alle altre insegne.
@export var sfasamento: float = 0.0

var _tempo: float = 0.0
var _spento_per: float = 0.0


func _ready() -> void:
	_aggiorna()


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return

	_tempo += delta
	var b: float = 1.0
	if pulsazione:
		b = 0.8 + 0.2 * sin((_tempo + sfasamento) * 2.0)
	if sfarfallio:
		if _spento_per > 0.0:
			_spento_per -= delta
			b *= 0.2
		elif randf() < delta * 0.5:
			_spento_per = randf_range(0.05, 0.2)
	modulate.a = b


func _aggiorna() -> void:
	if not is_inside_tree():
		return

	var alone := get_node_or_null("Alone") as Label
	var scritta := get_node_or_null("Scritta") as Label

	for label in [alone, scritta]:
		if label == null:
			continue
		label.text = testo
		label.add_theme_font_size_override("font_size", dimensione)
		label.size = Vector2(dimensione * 0.95 * maxf(float(testo.length()), 1.0) + 40.0, dimensione * 1.6)
		label.position = -label.size * 0.5

	if alone:
		alone.add_theme_color_override("font_color", Color(colore, 0.35))
		alone.add_theme_color_override("font_outline_color", Color(colore, 0.25))
		alone.add_theme_constant_override("outline_size", int(dimensione * 0.5))
	if scritta:
		scritta.add_theme_color_override("font_color", colore.lerp(Color.WHITE, 0.6))
		scritta.add_theme_color_override("font_outline_color", colore)
		scritta.add_theme_constant_override("outline_size", maxi(int(dimensione * 0.12), 2))
