class_name Duello
extends Control
## Duello a due. L'affondo supera la parata, la parata ferma il colpo grosso, il colpo grosso travolge l'affondo.
## Prima di ogni scambio l'avversario tradisce l'intenzione con un gesto.

const MOSSE := ["affondo", "parata", "grosso"]
const NOMI := {"affondo": "Affondo", "parata": "Parata", "grosso": "Colpo grosso"}
const SPIEGA := {"affondo": "passa sotto la parata", "parata": "ferma il colpo grosso", "grosso": "travolge l'affondo"}
const VINCE := {"affondo": "parata", "parata": "grosso", "grosso": "affondo"}
const DANNO := {"affondo": 18, "parata": 24, "grosso": 26}
const PARI := {"affondo": 7, "parata": 0, "grosso": 14}

var l: Luogo
var noi: Figura
var lei: Figura
var vita := [100, 100]
var mossa := ""               # quella già decisa dall'avversario
var in_attesa := false
var _gesto: RichTextLabel
var _bottoni: HBoxContainer
var _barre: Control
var _ultima := ""
var _g := RandomNumberGenerator.new()
signal scelta(m: String)
signal finito(vinta: bool)

var nomi: Array

func _init(luogo: Luogo, a: Figura, b: Figura, come := ["Nora", "Ufficiale"]) -> void:
	nomi = come
	l = luogo
	noi = a
	lei = b
	set_anchors_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE

## Chi prende il colpo: 1 = avversario, -1 = Nora, 0 = pari.
static func esito(mia: String, sua: String) -> int:
	return 0 if mia == sua else (1 if VINCE[mia] == sua else -1)

func _ready() -> void:
	_g.randomize()
	_barre = Control.new()
	_barre.set_anchors_preset(PRESET_FULL_RECT)
	_barre.mouse_filter = MOUSE_FILTER_IGNORE
	_barre.draw.connect(_disegna_barre)
	add_child(_barre)
	var m := Tema.margine(self)
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_END
	v.mouse_filter = MOUSE_FILTER_IGNORE
	m.add_child(v)
	var p := PanelContainer.new()
	p.size_flags_horizontal = SIZE_SHRINK_CENTER
	p.mouse_filter = MOUSE_FILTER_IGNORE
	v.add_child(p)
	_gesto = RichTextLabel.new()
	_gesto.bbcode_enabled = true
	_gesto.fit_content = true
	_gesto.scroll_active = false
	_gesto.custom_minimum_size.x = 820
	_gesto.mouse_filter = MOUSE_FILTER_IGNORE
	_gesto.add_theme_font_size_override("normal_font_size", 30)
	p.add_child(_gesto)
	_bottoni = HBoxContainer.new()
	_bottoni.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(_bottoni)
	for k: String in MOSSE:
		var b := Tema.bottone("%s\n%s" % [NOMI[k], SPIEGA[k]], premi.bind(k), 330, 104)
		b.name = k
		b.add_theme_font_size_override("font_size", 27)
		_bottoni.add_child(b)
	(_bottoni.get_child(0) as Button).grab_focus.call_deferred()
	noi.suona("guardia")
	lei.suona("guardia")
	noi.verso = "dx"
	lei.verso = "sx"
	_giro.call_deferred()

func premi(m: String) -> void:
	if in_attesa:
		in_attesa = false
		scelta.emit(m)

func _decidi() -> String:
	var r: Array = MOSSE.duplicate()
	if _ultima != "" and _g.randf() < 0.6:
		r.erase(_ultima)
	return r[_g.randi() % r.size()]

func _giro() -> void:
	while vita[0] > 0 and vita[1] > 0:
		mossa = _decidi()
		_ultima = mossa
		var gesti: Array = l.testi["gesto_" + mossa]
		_gesto.text = "[center][i]%s[/i][/center]" % gesti[_g.randi() % gesti.size()].t
		_abilita(true)
		in_attesa = true
		var mia: String = await scelta
		_abilita(false)
		await _scambio(mia, mossa)
	await get_tree().create_timer(0.7).timeout
	finito.emit(vita[1] <= 0)

func _abilita(si: bool) -> void:
	for b: Button in _bottoni.get_children():
		b.disabled = not si
	if si and get_viewport().gui_get_focus_owner() == null:
		(_bottoni.get_child(0) as Button).grab_focus()

func _scambio(mia: String, sua: String) -> void:
	_gesto.text = "[center][b]%s[/b]  contro  [b]%s[/b][/center]" % [NOMI[mia], NOMI[sua]]
	var e := esito(mia, sua)
	var a := noi.position
	var b := lei.position
	var w := create_tween().set_parallel()
	w.tween_property(noi, "position:x", a.x + (0.2 if mia == "parata" else 1.1), 0.22).set_ease(Tween.EASE_OUT)
	w.tween_property(lei, "position:x", b.x - (0.2 if sua == "parata" else 1.1), 0.22).set_ease(Tween.EASE_OUT)
	for q: Array in [[noi, mia], [lei, sua]]:
		if q[1] == "parata":
			q[0].suona("guardia")
		else:
			q[0].suona("colpo", true, "guardia", 6.5 if q[1] == "affondo" else 4.6)
	await get_tree().create_timer(0.36).timeout
	Suoni.fx("colpo" if e != 0 else "schianto", 1.3 if mia == "parata" or sua == "parata" else 1.0)
	if e == 0:
		_togli(0, PARI[mia])
		_togli(1, PARI[mia])
	elif e > 0:
		_togli(1, DANNO[mia])
	else:
		_togli(0, DANNO[sua])
	Gioco.fermo_colpo(70)
	await get_tree().create_timer(0.35).timeout
	var r := create_tween().set_parallel()
	r.tween_property(noi, "position:x", a.x, 0.28)
	r.tween_property(lei, "position:x", b.x, 0.28)
	await r.finished
	noi.suona("guardia")
	lei.suona("guardia")

func _togli(chi: int, n: int) -> void:
	if n == 0:
		return
	vita[chi] = maxi(0, vita[chi] - n)
	var f: Figura = [noi, lei][chi]
	f.lampo(Color.WHITE, 0.2)
	f.suona("colpito", true, "guardia")
	_barre.queue_redraw()
	var t := Tema.etichetta(str(n), 52, Color("ff9a88") if chi == 0 else Color("ffe25a"), true)
	t.add_theme_color_override("font_outline_color", Tema.INCHIOSTRO)
	t.add_theme_constant_override("outline_size", 12)
	add_child(t)
	t.position = l.cam.unproject_position(f.position + Vector3(-0.2, 2.4, 0))
	var w := t.create_tween()
	w.tween_property(t, "position:y", t.position.y - 50, 0.5)
	w.tween_property(t, "modulate:a", 0.0, 0.3)
	w.tween_callback(t.queue_free)

func _disegna_barre() -> void:
	var f: Font = load("res://ui/AlegreyaSans-Bold.ttf")
	var w := minf(480.0, size.x * 0.36)
	for i in 2:
		var x := 40.0 if i == 0 else size.x - 40.0 - w
		_barre.draw_rect(Rect2(x - 4, 56, w + 8, 30), Color(Tema.INCHIOSTRO, 0.92))
		var k: float = w * vita[i] / 100.0
		_barre.draw_rect(Rect2(x if i == 0 else x + w - k, 60, k, 22), Color("7fc96a") if i == 0 else Color("8fa8f0"))
		_barre.draw_string_outline(f, Vector2(x, 46), nomi[i], HORIZONTAL_ALIGNMENT_LEFT if i == 0 else HORIZONTAL_ALIGNMENT_RIGHT, w, 32, 9, Tema.INCHIOSTRO)
		_barre.draw_string(f, Vector2(x, 46), nomi[i], HORIZONTAL_ALIGNMENT_LEFT if i == 0 else HORIZONTAL_ALIGNMENT_RIGHT, w, 32, Tema.CARTA)

func _exit_tree() -> void:
	Gioco.libera_tempo()
