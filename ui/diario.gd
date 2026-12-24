class_name Diario
extends VBoxContainer
## Il Diario di Nora: persone, luoghi, mappe, lettere, battute da rileggere.
## Nelle storie a parte le voci sono quelle con il nome della storia ("personaggi_iride"); mappe e lettere non ci sono.
## Le righe compaiono da sole quando i loro segni sono veri; si salva soltanto quante ne sono già state lette.

const SEZIONI := [["personaggi", "Personaggi"], ["mondo", "Il mondo"], ["mappe", "Mappe"], ["lettere", "Lettere"], ["rileggi", "Rileggi"]]
static func sezioni() -> Array:
	return SEZIONI if Gioco.storia == "" else SEZIONI.filter(func(q: Array) -> bool: return q[0] not in ["mappe", "lettere"])

static var _dati: Dictionary = {}
var sezione := "personaggi"
var _dentro: VBoxContainer

static func dati() -> Dictionary:
	if _dati.is_empty():
		_dati = JSON.parse_string(FileAccess.get_file_as_string("res://dati/diario.json"))
	return _dati

static func lettera(id: String) -> Dictionary:
	for v: Dictionary in dati().lettere:
		if v.id == id:
			return v
	push_error("lettera sconosciuta: " + id)
	return {"nome": "", "testo": ""}

static func voci(sez: String) -> Array:
	if sez == "lettere":
		return dati().lettere.filter(func(v: Dictionary) -> bool: return v.id in Gioco.lettere)
	return dati().get(sez if Gioco.storia == "" else sez + "_" + Gioco.storia, []).filter(func(v: Dictionary) -> bool: return Gioco.vale(v.get("se", "")))

static func righe(v: Dictionary) -> Array:
	if v.has("testo"):
		return [v]
	return v.righe.filter(func(r: Dictionary) -> bool: return Gioco.vale(r.get("se", "")))

## Un nome può cambiare quando si scopre chi è: {"segno": "nome nuovo"}.
static func nome(v: Dictionary) -> String:
	for s: String in v.get("nomi", {}):
		if Gioco.vale(s):
			return v.nomi[s]
	return v.nome

static func nuova(sez: String, v: Dictionary) -> bool:
	return righe(v).size() > int(Gioco.letti.get(sez + "/" + v.id, 0))

static func novita(sez := "") -> bool:
	for q: Array in sezioni():
		if (sez == "" or q[0] == sez) and voci(q[0]).any(func(v: Dictionary) -> bool: return nuova(q[0], v)):
			return true
	return false

func _ready() -> void:
	size_flags_horizontal = SIZE_EXPAND_FILL
	_apri(sezione)

func _pulisci() -> void:
	for n in get_children():
		remove_child(n)
		n.queue_free()

func _barra() -> void:
	var h := HBoxContainer.new()
	add_child(h)
	for q: Array in sezioni():
		var b := Tema.bottone(q[1] + ("  •" if novita(q[0]) else ""), _apri.bind(q[0]), 0, 66)
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size", 25)
		if q[0] == sezione:
			b.add_theme_stylebox_override("normal", Tema.riquadro(Color("5a4a2a"), Tema.OTTONE, 12, 10))
		h.add_child(b)
	_dentro = VBoxContainer.new()
	add_child(_dentro)

func _apri(sez: String) -> void:
	sezione = sez
	_pulisci()
	_barra()
	if sez == "rileggi":
		return _rileggi()
	if sez == "mappe":
		return _dentro.add_child(Mappe.new())
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 12)
	g.add_theme_constant_override("v_separation", 12)
	_dentro.add_child(g)
	for v: Dictionary in voci(sez):
		var b := Tema.bottone(nome(v) + ("  •" if nuova(sez, v) else ""), _mostra.bind(v), 0, 66)
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		b.custom_minimum_size.x = 380
		b.mouse_filter = MOUSE_FILTER_PASS
		g.add_child(b)
	if sez == "lettere":
		_testo("Trovate %d su %d." % [voci(sez).size(), dati().lettere.size()], Color("b9bbd6"))

func _mostra(v: Dictionary) -> void:
	var r := righe(v)
	Gioco.letti[sezione + "/" + v.id] = r.size()
	_pulisci()
	_barra()
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 22)
	_dentro.add_child(h)
	var faccia := Dialogo.volto(v.id)
	if sezione == "personaggi" and ResourceLoader.exists(faccia):
		var t := TextureRect.new()
		var a := AtlasTexture.new()
		a.atlas = load(faccia)
		a.region = Striscia.VOLTO
		t.texture = a
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.custom_minimum_size = Vector2(150, 150)
		t.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		h.add_child(t)
	var l := Tema.titolo(nome(v), 46, Tema.OTTONE)
	h.add_child(l)
	for x: Dictionary in r:
		_testo(x.get("t", x.get("testo", "")))
	var b := Tema.bottone("Torna all'elenco", _apri.bind(sezione), 300, 66)
	b.size_flags_horizontal = SIZE_SHRINK_BEGIN
	b.mouse_filter = MOUSE_FILTER_PASS
	_dentro.add_child(b)
	b.grab_focus.call_deferred()

func _rileggi() -> void:
	var h := HBoxContainer.new()
	_dentro.add_child(h)
	for id: String in Gioco.RACCONTI:
		if Gioco.vale(Gioco.RACCONTI[id].se) and Gioco.RACCONTI[id].get("storia", "") == Gioco.storia:
			var b := Tema.bottone(Gioco.RACCONTI[id].nome, _racconto.bind(id), 0, 66)
			b.mouse_filter = MOUSE_FILTER_PASS
			b.add_theme_font_size_override("font_size", 25)
			h.add_child(b)
	if Dialogo.storia.is_empty():
		_testo("Qui trovi le ultime battute dette, da rileggere con calma.")
	var ultime: Array = Dialogo.storia.slice(-40)
	ultime.reverse()
	for q: Array in ultime:
		_testo(("%s: " % Dialogo.nome(q[0]) if q[0] != "" else "") + q[1], Tema.CARTA if q[0] != "" else Color("b9bbd6"), 25)

## Un racconto già visto, poi si torna dove si era.
func _racconto(id: String) -> void:
	Gioco.salva()
	Gioco.introduzione(Gioco.luogo, id, Gioco.punto)

func _testo(t: String, col := Tema.CARTA, corpo := 27) -> void:
	var l := Tema.etichetta(t, corpo, col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter = MOUSE_FILTER_PASS
	_dentro.add_child(l)
