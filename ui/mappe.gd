class_name Mappe
extends VBoxContainer
## Sezione del Diario: la carta del mare e, toccando un luogo, la sua mappa con il punto in cui si trova Nora.
## Solo geografia di posti già visti: niente che dica dove andare o che cosa c'è ancora da trovare.
## I disegni in arte/mappe vengono dai luoghi veri, ripresi dall'alto (strumenti/arte/mappe.py).

## larga, centro: che cosa inquadra il disegno, in metri. se: basta anche questo segno per sapere che Nora c'è stata.
## punti: nome, x, z, altezza, condizione.
const LUOGHI := {
	"santa_chiglia": {"nome": "Santa Chiglia", "carta": Vector2(0.16, 0.36), "larga": 38.0, "centro": Vector2(0.3, 1.8),
		"punti": [["Casa di Nora", -13.4, -0.6, 0.0], ["Zita", -9.0, -3.4, 0.0], ["Banco di Orso", 4.6, -3.6, 0.0], ["Il molo", 0.0, 9.4, 0.0]]},
	"fondale": {"nome": "Il fondale", "carta": Vector2(0.34, 0.50), "se": "campana", "larga": 66.0, "centro": Vector2(3.5, 0.6),
		"punti": [["Il porto", -21.0, -5.4, 0.0], ["Relitto", -13.5, -3.4, 0.0], ["Il canale", 2.5, -4.6, 0.0], ["Boa campanara", 31.0, 2.6, 0.0, "campana"]]},
	"secca": {"nome": "Secca dei Pali", "carta": Vector2(0.52, 0.40), "se": "secca_vista", "larga": 60.0, "centro": Vector2(2.0, 1.0),
		"punti": [["Le palafitte", -9.6, -5.4, 0.0], ["Il casello", -0.6, -2.0, 0.0], ["Il mulino del sale", 15.6, -5.6, 0.0], ["La strada antica", 11.2, 5.6, 0.0, "strada_affiora"]]},
	"lanterna": {"nome": "Lanterna Prima", "carta": Vector2(0.80, 0.33), "se": "lanterna_vista", "larga": 36.0, "centro": Vector2(0.0, -1.5),
		"punti": [["Palazzo della Compagnia", 0.0, -6.2, 2.1], ["Mercato", -7.0, 4.7, 0.3], ["Mercato", 6.0, 4.7, 0.3], ["Cantiere", 13.0, 5.2, 0.3], ["Il motore di Oreste", -12.0, 8.6, 0.3]]},
	"chiocciola": {"nome": "La Chiocciola", "carta": Vector2(0.885, 0.215), "se": "ch_visto", "larga": 40.0, "centro": Vector2(3.0, 0.6),
		"punti": [["Albergo del Buio", -5.6, -2.6, 0.0], ["Il campanile", -2.4, -5.8, 0.0], ["Il pozzo", 0.0, 3.8, 0.0], ["L'osservatorio", 16.6, 0.4, 2.4]]},
	"via": {"nome": "La Via Sommersa", "carta": Vector2(0.60, 0.62), "se": "via_vista", "larga": 60.0, "centro": Vector2(2.0, 0.6),
		"punti": [["L'ufficio postale", -3.0, -4.6, 0.0], ["La strada antica", 2.0, 4.6, 0.0], ["L'arco", 22.0, -3.4, 0.0]]},
	"bracciamare": {"nome": "Bracciamare", "carta": Vector2(0.44, 0.76), "se": "braccia_vista", "larga": 44.0, "centro": Vector2(2.0, 0.4),
		"punti": [["Corda dei nodi", -0.6, -0.4, 0.42], ["Il telaio", -8.0, 0.6, 0.42], ["Il fuoco", 0.6, 5.6, 0.42], ["La Buonanotte", 15.4, 0.4, 0.42]]},
	"isola": {"nome": "Isola Piccola", "carta": Vector2(0.44, 0.585), "se": "ip_visto", "larga": 52.0, "centro": Vector2(2.6, 1.0),
		"punti": [["I centoquattro gradini", -18.6, 4.0, 1.6], ["Il municipio", -1.2, -2.6, 0.0], ["Il monumento", 3.6, 3.6, 0.0], ["Il molo", 13.4, 2.4, 0.0], ["La fermata", 19.6, -0.4, 0.0]]},
	"relitto": {"nome": "La Schiena", "carta": Vector2(0.24, 0.86), "se": "relitto_visto", "larga": 44.0, "centro": Vector2(0.5, 0.0),
		"punti": [["Nave spezzata", 3.4, -6.4, 0.0], ["Barca blu", -9.4, 0.8, 0.0, "barca_elio"]]},
	"buonanotte": {"nome": "La Buonanotte", "carta": Vector2(0.80, 0.72), "se": "bordo_visto", "larga": 34.0, "centro": Vector2(1.0, 0.0),
		"punti": [["Poppa", -10.4, 1.6, 0.0], ["Cabina", -4.8, -4.2, 0.0], ["Prua", 11.6, 1.6, 0.0]]},
	"ponteluce": {"nome": "Ponteluce", "carta": Vector2(0.93, 0.88), "se": "p_arrivo", "larga": 46.0, "centro": Vector2(1.6, 0.6),
		"punti": [["Il molo", -13.0, 6.4, 0.3], ["Il ponte", -4.0, 2.4, 0.6], ["Locanda di Brando", 3.6, -4.6, 0.3], ["Porta azzurra", 9.8, -2.6, 0.3], ["La diga", 20.0, -4.4, 0.3]]},
	"salita": {"nome": "La Salita", "carta": Vector2(0.945, 0.735), "se": "sl_visto", "larga": 48.0, "centro": Vector2(2.6, 1.2),
		"punti": [["Quattordici campanelli", -14.6, -2.6, 0.0], ["Ersilia", -1.0, -1.8, 1.6], ["La scuola", 5.4, -1.8, 1.6], ["Il belvedere", 20.0, -1.0, 3.2]]},
	"mezzomare": {"nome": "Il mare di mezzo", "carta": Vector2(0.70, 0.80), "se": "mm_inizio", "larga": 40.0, "centro": Vector2(0.0, -1.0),
		"punti": [["Le zattere", 0.0, 5.6, 0.0], ["Navi della Compagnia", -13.0, -8.6, 0.0], ["Navi di Ostro", 13.0, -8.6, 0.0]]},
	"incrocio": {"nome": "L'incrocio", "carta": Vector2(0.54, 0.88), "se": "ic_inizio", "larga": 36.0, "centro": Vector2(0.0, -1.6),
		"punti": [["La strada di Santa Chiglia", -10.4, 6.2, 0.0], ["La strada di Ponteluce", 9.6, 6.2, 0.0], ["La casa con due facciate", -3.2, -7.6, 3.0]]},
	"nodo": {"nome": "Il nodo", "carta": Vector2(0.37, 0.90), "se": "nd_inizio", "larga": 34.0, "centro": Vector2(0.0, -0.6),
		"punti": [["Sabbia bianca", -8.0, 5.0, 0.0], ["Sabbia nera", 8.0, 5.0, 0.0]]},
}
## I luoghi senza una mappa loro stanno dentro, o accanto, a un altro.
const DENTRO := {"sala": "lanterna", "strada": "santa_chiglia", "casa": "ponteluce", "locanda": "ponteluce", "laboratorio": "ponteluce", "magazzino": "lanterna", "archivio": "lanterna", "faro_rovescio": "incrocio"}

static func qui() -> String:
	var l: String = DENTRO.get(Gioco.luogo, Gioco.luogo)
	return l if LUOGHI.has(l) else ""

static func visto(id: String) -> bool:
	return id == "santa_chiglia" or id == qui() or LUOGHI[id].has("se") and Gioco.vale(LUOGHI[id].se)

static var _tenute := {}   # chi disegna a mano deve tenere viva l'immagine

static func _immagine(f: String) -> Texture2D:
	if not _tenute.has(f):
		_tenute[f] = load(f)
	return _tenute[f]

## Un viso tondo, ritagliato dal ritratto.
static func viso(dove: CanvasItem, id: String, o: Vector2, r: float, bordo: Color) -> bool:
	var f := "res://arte/ritratti/%s.png" % id
	if not ResourceLoader.exists(f):
		return false
	var t := _immagine(f)
	var v := PackedVector2Array()
	var uv := PackedVector2Array()
	for i in 28:
		var a := Vector2.from_angle(i * TAU / 28)
		v.append(o + a * r)
		uv.append((Striscia.VOLTO.position + (a + Vector2.ONE) * 0.5 * Striscia.VOLTO.size) / t.get_size())
	dove.draw_circle(o, r + 4, bordo)
	dove.draw_circle(o, r, Color("6f86a8"))
	dove.draw_colored_polygon(v, Color.WHITE, uv, t)
	return true

func _exit_tree() -> void:
	_tenute.clear()

func _ready() -> void:
	size_flags_horizontal = SIZE_EXPAND_FILL
	carta()

func _svuota() -> void:
	for n in get_children():
		remove_child(n)
		n.queue_free()

func _nota(t: String, dove: Control) -> void:
	var l := Tema.etichetta(t, 25, Color("b9bbd6"))
	l.mouse_filter = MOUSE_FILTER_PASS
	dove.add_child(l)

func carta() -> void:
	_svuota()
	var m := CartaMare.new()
	m.scelto.connect(luogo)
	add_child(m)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 18)
	add_child(h)
	var b := Tema.bottone("Le terre a nord", terre, 260, 66)
	b.mouse_filter = MOUSE_FILTER_PASS
	h.add_child(b)
	_nota("Tocca un luogo già visto per aprirne la mappa.", h)

## La carta grande dell'introduzione: dalla Marca alle Secche.
func terre() -> void:
	_svuota()
	var d := Control.new()
	d.custom_minimum_size = Vector2(880, 470)
	d.clip_contents = true
	d.mouse_filter = MOUSE_FILTER_PASS
	add_child(d)
	var m: Control = load("res://ui/carta_secche.gd").new()
	m.set_meta("carta", true)
	d.add_child(m)
	m.set_anchors_preset(PRESET_TOP_LEFT)
	m.size = Vector2(1320, 900)
	m.scale = Vector2.ONE * 880.0 / 1320.0
	m.intera()
	var b := Tema.bottone("Le Secche", carta, 260, 66)
	b.size_flags_horizontal = SIZE_SHRINK_BEGIN
	b.mouse_filter = MOUSE_FILTER_PASS
	add_child(b)
	b.grab_focus.call_deferred()

func luogo(id: String) -> void:
	_svuota()
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 18)
	add_child(h)
	var b := Tema.bottone("Carta", carta, 150, 66)
	b.mouse_filter = MOUSE_FILTER_PASS
	h.add_child(b)
	h.add_child(Tema.titolo(LUOGHI[id].nome, 44, Tema.OTTONE))
	b.grab_focus.call_deferred()
	var d := Control.new()
	d.custom_minimum_size = Vector2(880, 400)
	d.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	d.mouse_filter = MOUSE_FILTER_PASS
	d.clip_contents = true
	d.draw.connect(_disegna.bind(d, id))
	add_child(d)

static func sulla_mappa(id: String, x: float, z: float, y: float, grande: Vector2) -> Vector2:
	var m: Dictionary = LUOGHI[id]
	var k: float = grande.x / m.larga
	return grande * 0.5 + Vector2(x - m.centro.x, (z - m.centro.y - y) * sqrt(0.5)) * k

func _disegna(d: Control, id: String) -> void:
	d.draw_texture_rect(_immagine("res://arte/mappe/%s.webp" % id), Rect2(Vector2.ZERO, d.size), false)
	# prima Nora, poi i nomi: un nome che finirebbe sopra il suo viso o un altro nome si sposta più in basso
	var visi: Array[Rect2] = []
	var l := get_tree().current_scene as Luogo
	if l and Gioco.luogo == id:
		var n := sulla_mappa(id, l.pos.x, l.pos.y, l.suolo(l.pos), d.size)
		d.draw_colored_polygon([n, n + Vector2(-16, -24), n + Vector2(16, -24)], Tema.OTTONE)
		viso(d, "nora", n + Vector2(0, -42), 26, Tema.OTTONE)
		visi.append(Rect2(n + Vector2(-30, -72), Vector2(60, 74)))
	var f := d.get_theme_default_font()
	for p: Array in LUOGHI[id].punti:
		if p.size() > 4 and not Gioco.vale(p[4]):
			continue
		var w := f.get_string_size(p[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 23).x
		var q := sulla_mappa(id, p[1], p[2], p[3], d.size)
		q.x = clampf(q.x, w * 0.5 + 26, d.size.x - w * 0.5 - 26)
		q.y = clampf(q.y, 36, d.size.y - 20)
		var r := Rect2(q - Vector2(w * 0.5 + 8, 23), Vector2(w + 16, 31))
		for i in 12:
			if r.end.y > d.size.y - 6 or not visi.any(func(x: Rect2) -> bool: return x.intersects(r)):
				break
			r.position.y += 8
		visi.append(r.grow(2))
		d.draw_style_box(Tema.riquadro(Color(0.96, 0.91, 0.78, 0.9), Color("4a3626"), 6, 4, 2), r)
		d.draw_string(f, r.position + Vector2(8, 23), p[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 23, Color("4a3626"))
