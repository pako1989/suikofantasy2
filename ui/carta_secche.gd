extends Control
## Carta disegnata a mano: la Marca in alto, le Secche in basso, e una linea tratteggiata che scende verso sud.

const INK := Color("4a3626")
const ROTTA: Array[Vector2] = [Vector2(0.46, 0.17), Vector2(0.44, 0.27), Vector2(0.49, 0.37), Vector2(0.55, 0.45), Vector2(0.54, 0.54), Vector2(0.60, 0.62)]
var _q := 0.0

func _init() -> void:
	set_anchors_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE

func viaggia() -> void:
	_q = 0.0
	var w := create_tween()
	w.tween_interval(1.0)
	w.tween_method(func(x: float) -> void:
		_q = x
		queue_redraw(), 0.0, 1.0, 5.0)
	queue_redraw()

## Già tutta disegnata, senza viaggio.
func intera() -> void:
	_q = 1.0
	queue_redraw()

func _p(x: float, y: float) -> Vector2:
	return Vector2(x * size.x, y * size.y)

## Una costa: la spezzata viene arrotondata e increspata.
func _costa(punti: Array, seme: int, onde := 16.0) -> PackedVector2Array:
	var n := FastNoiseLite.new()
	n.seed = seme
	n.frequency = 0.02
	var v := Curve2D.new()
	for i in punti.size():
		var p := _p(punti[i][0], punti[i][1])
		var d := (_p(punti[(i + 1) % punti.size()][0], punti[(i + 1) % punti.size()][1]) - _p(punti[i - 1][0], punti[i - 1][1])) * 0.17
		v.add_point(p, -d, d)
	v.add_point(v.get_point_position(0), v.get_point_in(0), Vector2.ZERO)
	var r := PackedVector2Array()
	for p in v.tessellate_even_length(5, 9.0):
		r.append(p + Vector2(n.get_noise_2d(p.x, p.y), n.get_noise_2d(p.y + 500.0, p.x)) * onde)
	r.resize(r.size() - 1)
	return r

func _terra(punti: Array, seme: int, col: Color, onde := 16.0) -> void:
	var r := _costa(punti, seme, onde)
	draw_colored_polygon(r, col)
	r.append(r[0])
	for k in 3:
		draw_polyline(r, Color(INK, 0.10), 26.0 - k * 8.0, true)
	draw_polyline(r, INK, 3.0, true)

func _scritta(t: String, p: Vector2, corpo: int, col := INK, titolo := false) -> void:
	var f: Font = Tema.titolo("", corpo).get_theme_font("font") if titolo else get_theme_default_font()
	var w := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, corpo).x
	draw_string_outline(f, p - Vector2(w * 0.5, 0), t, HORIZONTAL_ALIGNMENT_LEFT, -1, corpo, 8, Color("efe0bc"))
	draw_string(f, p - Vector2(w * 0.5, 0), t, HORIZONTAL_ALIGNMENT_LEFT, -1, corpo, col)

func _monte(p: Vector2, s: float) -> void:
	draw_colored_polygon([p + Vector2(-s, 0), p + Vector2(0, -s * 1.3), p + Vector2(s, 0)], Color("d8c294"))
	draw_colored_polygon([p + Vector2(0, -s * 1.3), p + Vector2(s, 0), p + Vector2(s * 0.2, 0)], Color("a88c62"))
	draw_polyline([p + Vector2(-s, 0), p + Vector2(0, -s * 1.3), p + Vector2(s, 0)], INK, 2.5, true)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("a9c4bc"))
	var g := RandomNumberGenerator.new()
	g.seed = 5
	for i in 90:   # onde
		var p := _p(g.randf(), g.randf_range(0.3, 0.8))
		draw_arc(p, 11, PI * 1.1, PI * 1.9, 6, Color(0.25, 0.42, 0.44, 0.35), 2.0, true)
	_terra([[-0.05, -0.05], [1.05, -0.05], [1.05, 0.34], [0.90, 0.40], [0.77, 0.36], [0.64, 0.41], [0.52, 0.37], [0.40, 0.42], [0.27, 0.36], [0.13, 0.41], [-0.05, 0.34]], 3, Color("efdcae"))
	for q: Array in [[0.40, 0.60, 0.030], [0.60, 0.645, 0.036], [0.505, 0.69, 0.022], [0.72, 0.60, 0.026], [0.80, 0.69, 0.018], [0.33, 0.70, 0.016]]:
		var r := []
		for i in 7:
			r.append([q[0] + cos(i * TAU / 7) * q[2], q[1] + sin(i * TAU / 7) * q[2] * 1.15])
		_terra(r, int(q[0] * 100), Color("f2e2b8"))
	for q: Array in [[0.30, 0.12, 24], [0.335, 0.15, 30], [0.31, 0.21, 22], [0.62, 0.11, 24], [0.655, 0.15, 30], [0.635, 0.21, 22]]:
		_monte(_p(q[0], q[1]), q[2])
	_scritta("Impero di Kharsa", _p(0.17, 0.25), 38, Color("7a3a30"), true)
	_scritta("Lega di Valmora", _p(0.80, 0.25), 38, Color("2f5a78"), true)
	_scritta("La Marca", _p(0.485, 0.12), 50, INK, true)
	_scritta("Le Secche", _p(0.25, 0.60), 50, INK, true)
	_scritta("Santa Chiglia", _p(0.695, 0.70), 32)
	draw_circle(_p(ROTTA[0].x, ROTTA[0].y), 8, INK)
	# la strada verso sud
	var v := Curve2D.new()
	for i in ROTTA.size():
		var d := (ROTTA[mini(i + 1, ROTTA.size() - 1)] - ROTTA[maxi(i - 1, 0)]) * size * 0.17
		v.add_point(ROTTA[i] * size, -d, d)
	var l := v.get_baked_length()
	var s := 14.0
	while s < l * _q:
		draw_line(v.sample_baked(s), v.sample_baked(minf(s + 13.0, l * _q)), Tema.CORALLO, 6.0, true)
		s += 24.0
	if _q > 0.98:
		var p := _p(ROTTA[-1].x, ROTTA[-1].y)
		for a: float in [PI / 4, -PI / 4]:
			draw_line(p - Vector2.from_angle(a) * 15, p + Vector2.from_angle(a) * 15, Tema.CORALLO, 7.0, true)
	# rosa dei venti
	var o := _p(0.09, 0.62)
	for i in 8:
		var a := i * TAU / 8
		var lungo := 52.0 if i % 2 == 0 else 28.0
		draw_colored_polygon([o + Vector2.from_angle(a) * lungo, o + Vector2.from_angle(a + 0.4) * 11, o, o + Vector2.from_angle(a - 0.4) * 11], INK if i % 2 == 0 else Color("a88c62"))
	_scritta("N", o + Vector2(0, -60), 28)
