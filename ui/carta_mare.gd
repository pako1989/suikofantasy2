class_name CartaMare
extends "res://ui/carta_secche.gd"
## La carta di Lina per il Diario: compaiono solo i luoghi già visti.

const FARI: Array[Vector2] = [Vector2(0.62, 0.30), Vector2(0.80, 0.16), Vector2(0.95, 0.30), Vector2(0.50, 0.12), Vector2(0.36, 0.20), Vector2(0.22, 0.12), Vector2(0.07, 0.24), Vector2(0.94, 0.62), Vector2(0.05, 0.56), Vector2(0.80, 0.90), Vector2(0.38, 0.95), Vector2(0.10, 0.88)]

func _init() -> void:
	custom_minimum_size = Vector2(880, 470)
	mouse_filter = MOUSE_FILTER_PASS
	clip_contents = true
	texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

func _ready() -> void:
	for id: String in Mappe.LUOGHI:
		if not Mappe.visto(id):
			continue
		var b := Button.new()
		b.focus_mode = Control.FOCUS_ALL
		b.flat = true
		b.tooltip_text = Mappe.LUOGHI[id].nome
		b.mouse_filter = MOUSE_FILTER_PASS
		b.size = Vector2(170, 76)
		b.position = Mappe.LUOGHI[id].carta * custom_minimum_size - b.size * Vector2(0.5, 0.42)
		b.pressed.connect(func() -> void:
			Suoni.fx("pagina")
			scelto.emit(id))
		add_child(b)

signal scelto(id: String)

func _isola(x: float, y: float, r: float) -> void:
	var v := []
	for i in 7:
		v.append([x + cos(i * TAU / 7) * r, y + sin(i * TAU / 7) * r * 1.5])
	_terra(v, int(x * 100 + y * 37), Color("f2e2b8"), minf(12.0, r * size.x * 0.28))

func _farino(p: Vector2) -> void:
	draw_colored_polygon([p + Vector2(-6, 14), p + Vector2(-3, -8), p + Vector2(3, -8), p + Vector2(6, 14)], Color("f7efd8"))
	draw_polyline([p + Vector2(-6, 14), p + Vector2(-3, -8), p + Vector2(3, -8), p + Vector2(6, 14), p + Vector2(-6, 14)], INK, 2.0, true)
	draw_circle(p + Vector2(0, -12), 5, Tema.OTTONE)
	for a: float in [-2.6, -1.57, -0.54]:
		draw_line(p + Vector2(0, -12) + Vector2.from_angle(a) * 8, p + Vector2(0, -12) + Vector2.from_angle(a) * 15, INK, 2.0, true)

func _tratteggio(da: Vector2, a: Vector2, col: Color, spesso := 4.0) -> void:
	var l := da.distance_to(a)
	var d := (a - da) / l
	var s := 26.0
	while s < l - 24.0:
		draw_line(da + d * s, da + d * minf(s + 10.0, l), col, spesso, true)
		s += 19.0

func _draw() -> void:
	if size.x < 100:
		return
	draw_rect(Rect2(Vector2.ZERO, size), Color("a9c4bc"))
	var g := RandomNumberGenerator.new()
	g.seed = 8
	for i in 70:
		draw_arc(_p(g.randf(), g.randf_range(0.1, 1.0)), 9, PI * 1.1, PI * 1.9, 6, Color(0.25, 0.42, 0.44, 0.35), 2.0, true)
	for q: Array in [[0.16, 0.36, 0.062], [0.34, 0.33, 0.036], [0.80, 0.33, 0.070], [0.62, 0.42, 0.024], [0.44, 0.60, 0.022], [0.10, 0.74, 0.026], [0.93, 0.74, 0.020], [0.66, 0.90, 0.045], [0.50, 0.24, 0.018], [0.25, 0.72, 0.015]]:
		_isola(q[0], q[1], q[2])
	# la costa del continente, in alto
	_terra([[-0.05, -0.2], [0.5, -0.22], [1.05, -0.2], [1.06, 0.07], [0.86, 0.02], [0.70, 0.08], [0.52, 0.03], [0.33, 0.07], [0.15, 0.02], [-0.06, 0.08]], 3, Color("efdcae"), 9.0)
	if Gioco.vale("mappa_vista"):
		for p in FARI:
			_farino(p * size)
	var prima := Vector2.ZERO
	for id: String in Mappe.LUOGHI:
		var m: Dictionary = Mappe.LUOGHI[id]
		var p: Vector2 = m.carta * size
		if not Mappe.visto(id):
			continue
		if prima != Vector2.ZERO:
			_tratteggio(prima, p, Tema.CORALLO)
		prima = p
	for id: String in Mappe.LUOGHI:
		if not Mappe.visto(id):
			continue
		var m: Dictionary = Mappe.LUOGHI[id]
		var p: Vector2 = m.carta * size
		draw_circle(p, 12, INK)
		draw_circle(p, 8, Tema.CORALLO)
		_scritta(m.nome, p + Vector2(0, 38), 25)
	if Mappe.qui() != "":
		_qui(Mappe.LUOGHI[Mappe.qui()].carta * size + Vector2(0, -14))
	draw_rect(Rect2(Vector2.ZERO, size), INK, false, 6.0)

## Il segnaposto con il viso di Nora.
func _qui(p: Vector2) -> void:
	var o := p + Vector2(0, -40)
	draw_colored_polygon([p, o + Vector2(-20, 18), o + Vector2(20, 18)], Tema.OTTONE)
	Mappe.viso(self, "nora", o, 28, Tema.OTTONE)
