class_name Comandi
extends Control
## Leva virtuale a sinistra (nasce dove appoggi il pollice), pulsante azione a destra, menu in alto.

var direzione := Vector2.ZERO
var azione: Button
var _dito := -1
var _centro := Vector2.ZERO
var _pomo := Vector2.ZERO
const R := 92.0
var ascolto: Button             # c'è solo nella storia di Iride
signal agisci
signal ascolta
signal apri_menu

func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _ready() -> void:
	var m := Tema.margine(self)
	var c := Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_child(c)
	azione = Tema.bottone("Parla", func() -> void: agisci.emit(), 210, 110)
	azione.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	azione.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	azione.offset_left = -230
	azione.offset_top = -150
	azione.offset_right = -20
	azione.offset_bottom = -40
	azione.focus_mode = Control.FOCUS_NONE
	azione.add_theme_font_size_override("font_size", 32)
	azione.add_theme_stylebox_override("normal", Tema.riquadro(Color("b8701c"), Tema.CARTA, 55, 14, 3))
	c.add_child(azione)
	ascolto = Tema.bottone("Ascolta", func() -> void: ascolta.emit(), 210, 92)
	ascolto.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	ascolto.offset_left = -230
	ascolto.offset_top = -258
	ascolto.offset_right = -20
	ascolto.offset_bottom = -166
	ascolto.focus_mode = Control.FOCUS_NONE
	ascolto.visible = false
	ascolto.add_theme_font_size_override("font_size", 30)
	ascolto.add_theme_stylebox_override("normal", Tema.riquadro(Color("1f7f80"), Tema.CARTA, 46, 12, 3))
	c.add_child(ascolto)
	var b := Tema.bottone("Menu", func() -> void: apri_menu.emit(), 130, 72)
	b.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	b.offset_left = -130
	b.focus_mode = Control.FOCUS_NONE
	c.add_child(b)

func _input(e: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if e is InputEventScreenTouch:
		if e.pressed and _dito < 0 and e.position.x < size.x * 0.5 and e.position.y > size.y * 0.2:
			_dito = e.index
			_centro = e.position
			_pomo = e.position
		elif not e.pressed and e.index == _dito:
			ferma()
	elif e is InputEventScreenDrag and e.index == _dito:
		_pomo = e.position
		if _pomo.distance_to(_centro) > R:
			_centro = _pomo - (_pomo - _centro).normalized() * R
		var d := (_pomo - _centro) / R
		direzione = d if d.length() > 0.18 else Vector2.ZERO
	queue_redraw()

func ferma() -> void:
	_dito = -1
	direzione = Vector2.ZERO
	queue_redraw()

func _notification(cosa: int) -> void:
	if cosa == NOTIFICATION_VISIBILITY_CHANGED and not is_visible_in_tree():
		ferma()

func _draw() -> void:
	var a := 0.75 if _dito >= 0 else 0.3
	var c := _centro if _dito >= 0 else Vector2(170, size.y - 170)
	draw_circle(c, R, Color(Tema.INCHIOSTRO, a * 0.55))
	draw_arc(c, R, 0, TAU, 48, Color(Tema.CARTA, a), 3.0, true)
	draw_circle(_pomo if _dito >= 0 else c, 38, Color(Tema.OTTONE, a))
