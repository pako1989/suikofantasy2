class_name Tema
extends RefCounted
## Colori e stile dell'interfaccia: inchiostro, carta di bordo e ottone.

const INCHIOSTRO := Color("1b1a30")
const CARTA := Color("f5ead3")
const OTTONE := Color("e0a94a")
const CORALLO := Color("d9604c")
const MARE := Color("4fb3b5")
static var _tema: Theme

static func riquadro(col: Color, bordo := Color.TRANSPARENT, raggio := 12, margine := 16, spesso := 3) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = col
	s.set_corner_radius_all(raggio)
	s.set_content_margin_all(margine)
	if bordo.a > 0:
		s.border_color = bordo
		s.set_border_width_all(spesso)
	return s

static func tema() -> Theme:
	if _tema:
		return _tema
	var t := Theme.new()
	t.default_font = load("res://ui/AlegreyaSans-Medium.ttf")
	t.default_font_size = 28
	var b := Color("2b2f52")
	t.set_stylebox("normal", "Button", riquadro(Color(b, 0.95), Color("6a6f9c"), 12, 14))
	t.set_stylebox("hover", "Button", riquadro(b.lightened(0.1), OTTONE, 12, 14))
	t.set_stylebox("pressed", "Button", riquadro(OTTONE.darkened(0.25), CARTA, 12, 14))
	t.set_stylebox("disabled", "Button", riquadro(Color("23243c", 0.8), Color("3a3c5a"), 12, 14))
	t.set_stylebox("focus", "Button", riquadro(Color.TRANSPARENT, OTTONE, 12, 14, 4))
	t.set_color("font_color", "Button", CARTA)
	t.set_color("font_disabled_color", "Button", Color("7a7c98"))
	t.set_font("font", "Button", load("res://ui/AlegreyaSans-Bold.ttf"))
	t.set_stylebox("panel", "PanelContainer", riquadro(Color(INCHIOSTRO, 0.92), Color("6a6f9c"), 14, 18))
	t.set_color("font_color", "Label", CARTA)
	t.set_color("default_color", "RichTextLabel", CARTA)
	t.set_font("bold_font", "RichTextLabel", load("res://ui/AlegreyaSans-Bold.ttf"))
	t.set_constant("separation", "VBoxContainer", 12)
	t.set_constant("separation", "HBoxContainer", 12)
	_tema = t
	return t

static func etichetta(testo: String, corpo := 28, col := CARTA, grassetto := false) -> Label:
	var l := Label.new()
	l.text = testo
	l.add_theme_font_size_override("font_size", corpo)
	l.add_theme_color_override("font_color", col)
	if grassetto:
		l.add_theme_font_override("font", load("res://ui/AlegreyaSans-Bold.ttf"))
	return l

static func titolo(testo: String, corpo := 64, col := CARTA) -> Label:
	var l := etichetta(testo, corpo, col)
	l.add_theme_font_override("font", load("res://ui/AlegreyaSC-Bold.ttf"))
	l.add_theme_color_override("font_outline_color", INCHIOSTRO)
	l.add_theme_constant_override("outline_size", corpo / 6)
	return l

static func bottone(testo: String, fa: Callable, largo := 0.0, alto := 76.0) -> Button:
	var b := Button.new()
	b.text = testo
	b.custom_minimum_size = Vector2(largo, alto)
	b.pressed.connect(func() -> void:
		Suoni.fx("tocco")
		fa.call())
	return b

static func radice(strato: int, padre: Node) -> Control:
	var c := CanvasLayer.new()
	c.layer = strato
	padre.add_child(c)
	var r := Control.new()
	r.theme = tema()
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(r)
	return r

## Margine per la fotocamera e gli angoli tondi del telefono.
static func margine(padre: Control) -> MarginContainer:
	var m := MarginContainer.new()
	m.set_anchors_preset(Control.PRESET_FULL_RECT)
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	padre.add_child(m)
	var fai := func() -> void:
		var fin := Vector2(DisplayServer.window_get_size())
		var sic := Rect2(DisplayServer.get_display_safe_area())
		var k := padre.get_viewport_rect().size.x / maxf(fin.x, 1.0)
		var sx := 0.0
		var dx := 0.0
		if OS.has_feature("mobile") and sic.size.x > 0:
			sx = sic.position.x * k
			dx = (fin.x - sic.end.x) * k
		m.add_theme_constant_override("margin_left", int(maxf(28, sx + 10)))
		m.add_theme_constant_override("margin_right", int(maxf(28, dx + 10)))
		m.add_theme_constant_override("margin_top", 20)
		m.add_theme_constant_override("margin_bottom", 20)
	fai.call()
	padre.resized.connect(fai)
	return m
