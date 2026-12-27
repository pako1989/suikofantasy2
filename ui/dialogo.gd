class_name Dialogo
extends Control
## Finestra dei dialoghi: carta di bordo, ritratto, scelte. Un tocco completa la riga, un altro va avanti.

const NOMI := {"nora": "Nora", "lina": "Lina", "ulisse": "Ulisse", "zita": "Zita", "orso": "Orso", "mirta": "Mirta", "tino": "Tino", "": "",
	"sandro": "Sandro", "rocco": "Rocco", "anselmo": "Provveditore", "tecla": "Tecla", "ada": "Ada", "oreste": "Oreste", "teo": "Teo", "latta": "Latta",
	"ufficiale": "Ufficiale", "berto": "Soldato", "soldato": "Soldato", "cala": "???", "usciere": "Usciere", "mercante": "Mercante", "pescivendola": "Pescivendola",
	"cittadino": "Cittadino", "cittadina": "Cittadina", "esattore": "Esattore",
	"iride": "Iride", "marosa": "Marosa", "pepe": "Pepe", "tessitrice": "Tessitrice", "nomade": "Nomade", "dragan": "Dragan", "gemma": "Gemma", "nico": "Nico",
	"profugo": "Dino", "profuga": "Agnese", "dottoressa": "Dottoressa", "falco": "Falco", "capolampista": "Capo lampista",
	"delia": "Delia", "elio": "Elio", "nives": "Nives", "aren": "Uomo con la sciarpa", "milo": "Milo", "pia": "Pia", "brando": "Brando", "riparatore": "Teo", "dragan_la": "L'altro Dragan", "lina_la": "L'altra Lina", "provino": "Provino", "undici": "Undici", "salaia": "Salinara", "marinaio": "Marinaio",
	"nessuna": "?", "diciassette": "Il numero diciassette", "zita_la": "L'altra Zita", "usciere_la": "L'altro usciere", "lampista": "Lampista",
	"iride15": "Iride", "tazio": "Tazio", "nerina": "Nerina", "ottavio": "Ottavio", "palmira": "Palmira", "ivo": "Ivo", "costanzo": "Costanzo",
	"vespera": "Vespera", "oste": "Oste", "guardaporta": "Guardia", "zoe": "Zoe", "fabbra": "Fabbra",
	"fosco": "Fosco", "ersilia": "Ersilia", "maestro": "Maestro", "amabile": "Amabile", "primo": "Primo", "secondo": "Secondo", "bimba": "Bambina",
	"lucetta": "Lucetta", "cerino": "Cerino", "onorina": "Onorina", "ettore": "Ettore", "astolfo": "Astolfo",
	"celeste": "Celeste", "geremia": "Geremia", "assunta": "Assunta", "lello": "Lello",
	"beppe": "Beppe", "pina": "Pina", "bice": "Bice", "nello": "Nello",
	"olimpia": "Olimpia", "olimpia_la": "L'altra Olimpia", "remigio": "Remigio"}
const COLORI := {"nora": "b8701c", "lina": "3f6aa8", "ulisse": "2f4f78", "zita": "7a4a86", "orso": "a04438", "mirta": "3f7f6a", "tino": "b06a20",
	"sandro": "2f6a50", "rocco": "5a6474", "anselmo": "9a7a2a", "tecla": "3a3440", "ada": "a85a2a", "oreste": "2f6280", "teo": "8a6238", "latta": "6a7a86",
	"ufficiale": "2a3358", "berto": "2a3358", "soldato": "2a3358", "cala": "2a3358",
	"iride": "b04a5a", "marosa": "2f7a74", "pepe": "b06a20", "dragan": "8a3a34", "gemma": "5a6490", "nico": "3f6aa8", "dottoressa": "7a5a64", "falco": "4a5a78",
	"delia": "3f6f8a", "elio": "6a5a3a", "nives": "7a5a64", "milo": "9a4a7a", "pia": "a86a2a", "brando": "9a4a30", "riparatore": "5a6a4a", "dragan_la": "5a5a64", "lina_la": "2f4a5a", "provino": "4a7a90", "undici": "2a7aa0", "salaia": "a04a3a", "marinaio": "4a5a78", "capolampista": "9a6a20", "usciere": "7a2f34", "nessuna": "7a6a5a", "diciassette": "6a5a4a", "zita_la": "8a3a5a", "usciere_la": "3a6a5a", "lampista": "9a6a20",
	"iride15": "2a8a80", "tazio": "2c4a78", "nerina": "c0503c", "ottavio": "7a4488", "palmira": "4a7fb0", "ivo": "5a8a62", "costanzo": "8a2f4a",
	"vespera": "5f4a8a", "oste": "8a3a3a", "guardaporta": "a83a34", "zoe": "4a7ab0", "fabbra": "8a5a30",
	"fosco": "4a4f74", "ersilia": "2f7f7a", "maestro": "5f6f40", "amabile": "9a4f70", "primo": "3f5f80", "secondo": "3f5f80", "bimba": "b85a2a",
	"lucetta": "b8862a", "cerino": "a83a2a", "onorina": "4a3f78", "ettore": "2f4a80", "astolfo": "5a3f8a",
	"celeste": "2f7fb0", "geremia": "4a6474", "assunta": "5f7034", "lello": "2f4a8a",
	"beppe": "8a5a30", "pina": "a04a5a", "bice": "8a2f34", "nello": "4a6a8a",
	"olimpia": "2f4f86", "olimpia_la": "5a6474", "remigio": "8a5a30"}
## Le espressioni dei ritratti: arte/ritratti/<chi>_<umore>.png. Se manca, si usa il ritratto normale.
const UMORI := ["sorriso", "triste", "arrabbiato", "sorpreso", "pianto"]
static var storia: Array = []     # ultime battute, per Rileggi
var _carta: PanelContainer
var _palpebre: TextureRect
var _batte := 2.0                 # secondi al prossimo battito di ciglia
var _testo: RichTextLabel
var _nome: PanelContainer
var _nome_l: Label
var _ritratto: TextureRect
var _avanti: Label
var _scelte: VBoxContainer
var _tween: Tween
var _attesa := false
var aperto := false
signal toccato
signal scelto(i: int)

func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false

func _ready() -> void:
	var sfuma := TextureRect.new()
	var g := GradientTexture2D.new()
	g.gradient = Gradient.new()
	g.gradient.colors = PackedColorArray([Color(0.05, 0.04, 0.1, 0), Color(0.05, 0.04, 0.1, 0.75)])
	g.fill_to = Vector2(0, 1)
	sfuma.texture = g
	sfuma.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	sfuma.offset_top = -330
	sfuma.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(sfuma)
	_ritratto = TextureRect.new()
	_ritratto.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_ritratto.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_ritratto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ritratto.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(_ritratto)
	_palpebre = _ritratto.duplicate()
	_palpebre.set_anchors_preset(Control.PRESET_FULL_RECT)
	_palpebre.visible = false
	_ritratto.add_child(_palpebre)
	_carta = PanelContainer.new()
	var s := Tema.riquadro(Tema.CARTA, Color("b98a4a"), 16, 24, 4)
	s.shadow_color = Color(0, 0, 0, 0.35)
	s.shadow_size = 10
	_carta.add_theme_stylebox_override("panel", s)
	_carta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_carta)
	_testo = RichTextLabel.new()
	_testo.bbcode_enabled = true
	_testo.scroll_active = false
	_testo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_testo.add_theme_font_size_override("normal_font_size", 32)
	_testo.add_theme_font_size_override("bold_font_size", 32)
	_testo.add_theme_color_override("default_color", Color("2a2135"))
	_carta.add_child(_testo)
	_nome = PanelContainer.new()
	_nome.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_nome)
	_nome_l = Tema.etichetta("", 28, Tema.CARTA, true)
	_nome.add_child(_nome_l)
	_avanti = Tema.etichetta("▼", 26, Tema.CORALLO)
	add_child(_avanti)
	_scelte = VBoxContainer.new()
	add_child(_scelte)
	resized.connect(_disponi)

## Il nome da mostrare. Chi non si conosce ancora resta un punto interrogativo.
## Il file del ritratto. Nives e la dottoressa del capitolo 2 sono la stessa persona.
static func volto(chi: String, umore := "") -> String:
	var id: String = {"nives": "dottoressa", "nessuna": "nora", "zita_la": "zita"}.get(chi, chi)
	if chi == "diciassette" and Gioco.vale("svelato"):   # prima ha la sciarpa fin sul naso
		id = "anselmo"
	var f := "res://arte/ritratti/%s_%s.png" % [id, umore]
	return f if umore != "" and ResourceLoader.exists(f) else "res://arte/ritratti/%s.png" % id

static func nome(chi: String) -> String:
	if chi == "cala" and Gioco.vale("cap1"):
		return "Cala" if Gioco.vale("c3") else "Ufficiale"
	if chi == "berto" and Gioco.vale("c4"):
		return "Berto"
	return NOMI[chi]

func _disponi() -> void:
	var w := minf(size.x - 60.0, 1180.0)
	var x := (size.x - w) * 0.5
	var con := _ritratto.visible
	_ritratto.position = Vector2(x - 22, size.y - 387)
	_ritratto.size = Vector2(332, 387)
	_ritratto.pivot_offset = Vector2(166, 387)
	var x0 := x + (282.0 if con else 0.0)
	_carta.position = Vector2(x0, size.y - 206)
	_carta.size = Vector2(x + w - x0, 182)
	_nome.position = Vector2(x0 + 22, size.y - 234)
	_avanti.position = Vector2(x + w - 50, size.y - 62)
	_scelte.position = Vector2(x + w - 680, size.y - 226 - _scelte.get_combined_minimum_size().y)
	_scelte.size = Vector2(680, 0)

func _process(dt: float) -> void:
	if _ritratto.visible:
		# il ritratto respira appena e batte le ciglia
		_ritratto.scale.y = 1.0 + 0.004 * (1.0 + sin(Time.get_ticks_msec() * 0.0019))
		_batte -= dt
		_palpebre.visible = _batte < 0.0 and _palpebre.texture != null
		if _batte < -0.12:
			_batte = randf_range(0.25, 0.4) if randf() < 0.15 else randf_range(2.2, 5.0)
	_avanti.visible = _attesa and _scelte.get_child_count() == 0
	_avanti.position.y = size.y - 64 + sin(Time.get_ticks_msec() * 0.006) * 4.0

func _input(e: InputEvent) -> void:
	if not aperto or _scelte.get_child_count() > 0:
		return
	if e.is_action_pressed("conferma"):
		get_viewport().set_input_as_handled()
		avanti()

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		avanti()

func avanti() -> void:
	if _tween and _tween.is_running():
		_tween.custom_step(99.0)
	elif _attesa:
		Suoni.fx("pagina", 1.0, 0.5)
		toccato.emit()

func apri() -> void:
	aperto = true
	Suoni.sordina(true)
	visible = true
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.15)

func chiudi() -> void:
	aperto = false
	Suoni.sordina(false)
	visible = false

## Durante una pausa di regia resta la scena, senza carta.
func nascondi() -> void:
	_attesa = false
	for n: Control in [_carta, _nome, _ritratto]:
		n.visible = false

func riga(chi: String, testo: String, umore := "") -> void:
	_carta.visible = true
	storia.append([chi, testo])
	if storia.size() > 80:
		storia.pop_front()
	var faccia := volto(chi, umore)
	_ritratto.visible = chi != "" and ResourceLoader.exists(faccia)
	_nome.visible = chi != ""
	if chi != "":
		if _ritratto.visible:
			_ritratto.texture = load(faccia)
			var chiusi := "res://arte/ritratti/palpebre/%s.png" % ("dottoressa" if chi == "nives" else chi)
			_palpebre.texture = load(chiusi) if umore != "sorpreso" and ResourceLoader.exists(chiusi) else null
			_palpebre.visible = false
			_batte = maxf(_batte, 0.4)
		_nome_l.text = nome(chi)
		_nome.add_theme_stylebox_override("panel", Tema.riquadro(Color(COLORI.get(chi, "4a4458")), Tema.CARTA, 10, 8, 2))
		_nome.reset_size()
	_disponi()
	_testo.text = testo if chi != "" else "[i]%s[/i]" % testo
	_testo.visible_ratio = 0.0
	_attesa = false
	var n := _testo.get_total_character_count()
	var v: float = [40.0, 70.0, 9999.0][int(Gioco.opzioni.testo)]
	_tween = create_tween()
	_tween.tween_property(_testo, "visible_ratio", 1.0, n / v)
	await _tween.finished
	_attesa = true

func _exit_tree() -> void:
	if aperto:
		Suoni.sordina(false)

func scegli(voci: Array) -> int:
	for v in _scelte.get_children():
		_scelte.remove_child(v)
		v.queue_free()
	for i in voci.size():
		var b := Tema.bottone(voci[i], func() -> void: scelto.emit(i), 680, 72)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		_scelte.add_child(b)
		if i == 0:
			b.grab_focus.call_deferred()
	_disponi()
	var r: int = await scelto
	for v in _scelte.get_children():
		_scelte.remove_child(v)
		v.queue_free()
	return r
