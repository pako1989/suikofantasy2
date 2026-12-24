class_name SopraCampo
extends Control
## Barre, guardia, intenzioni e anteprima disegnate sopra i personaggi.

var b: Node   # battaglia
var _f: Font = load("res://ui/AlegreyaSans-Bold.ttf")
var _targa := Tema.riquadro(Color("8f2f38", 0.92), Color("ff9a80"), 10, 4, 2)

func _init(battaglia: Node) -> void:
	b = battaglia
	set_anchors_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE

func _process(_d: float) -> void:
	queue_redraw()

func _scritta(p: Vector2, t: String, corpo: int, col: Color, centro := true) -> void:
	var w := _f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, corpo).x
	var q := p - Vector2(w * 0.5 if centro else 0.0, 0)
	draw_string_outline(_f, q, t, HORIZONTAL_ALIGNMENT_LEFT, -1, corpo, 7, Tema.INCHIOSTRO)
	draw_string(_f, q, t, HORIZONTAL_ALIGNMENT_LEFT, -1, corpo, col)

func _draw() -> void:
	if b.s == null:
		return
	for u: Dictionary in b.s.unita:
		if not b.fig.has(u.i) or b.vis[u.i].pv <= 0:
			continue
		var v: Dictionary = b.vis[u.i]
		var alto: float = b.s.dati.unita[u.tipo].get("alto", 3.75 if u.dim > 1 else (1.25 if u.lato == "nemici" else 2.15))
		var p: Vector2 = b.cam.unproject_position(b.fig[u.i].position + Vector3(0, alto, 0))
		var w := 190.0 if u.capo else 84.0
		var r := Rect2(p - Vector2(w * 0.5, 0), Vector2(w, 11))
		draw_rect(r.grow(3), Color(Tema.INCHIOSTRO, 0.9))
		var f: float = float(v.pv) / u.pvmax
		var col := Color("7fc96a") if u.lato == "eroi" else Color("e2604c")
		if u.lato == "eroi" and f < 0.35:
			col = Color("f0b040")
		draw_rect(Rect2(r.position, Vector2(w * f, r.size.y)), col)
		var a: Dictionary = b.ante
		if a.has("danni") and a.danni.has(u.i):
			var g: float = clampf(float(a.danni[u.i]) / u.pvmax, 0, f)
			var bt := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.008)
			draw_rect(Rect2(r.position + Vector2(w * (f - g), 0), Vector2(w * g, r.size.y)), Color(1, 1, 1, 0.35 + bt * 0.5))
			_scritta(p + Vector2(0, -12), "−%d" % a.danni[u.i] + ("  KO" if u.i in a.ko else ""), 36, Color("ffe08a") if u.lato == "nemici" else Color("ff8a78"))
		elif a.has("cure") and a.cure.has(u.i):
			_scritta(p + Vector2(0, -12), "+%d" % a.cure[u.i], 36, Color("a8f08a"))
		elif u.lato == "nemici":
			_intento(u, p + Vector2(0, -14))
		if u.lato == "nemici":
			var perde: int = a.guardia.get(u.i, 0) if a.has("guardia") else 0
			var n: int = u.guardiamax
			var passo := minf(20.0, w / n)
			for i in n:
				var c := p + Vector2((i - (n - 1) * 0.5) * passo, 23)
				var pieno: bool = i < v.guardia and not v.rotta
				var via: bool = pieno and i >= v.guardia - perde
				var k := PackedVector2Array([c + Vector2(0, -8), c + Vector2(7, 0), c + Vector2(0, 8), c + Vector2(-7, 0)])
				draw_colored_polygon(k, Color("3a3560") if not pieno else (Color.WHITE if via else Color("8fd0ff")))
			if u.riparo or u.fiacco or u.rinviato or u.inchiodato or u.aperto:
				var t: Array[String] = []
				for q: Array in [[u.riparo, "in guardia"], [u.fiacco, "−40% danni"], [u.rinviato, "rinviato"], [u.inchiodato, "inchiodato"], [u.aperto, "cuore aperto"]]:
					if q[0]:
						t.append(q[1])
				_scritta(p + Vector2(0, 46), ", ".join(t), 22, Color("ffe6a0"))
			if v.rotta:
				_scritta(p + Vector2(0, 46), "Guardia rotta", 24, Color("ffe25a"))
			for i in u.deboli.size():
				Icone.disegna(self, u.deboli[i], p + Vector2(w * 0.5 + 18 + i * 30, 6), 14)
		else:
			var x := -w * 0.5 + 4
			if v.riparo:
				_scritta(p + Vector2(0, -8), "riparo", 24, Color("ffe6a0"))

func _intento(u: Dictionary, p: Vector2) -> void:
	var n: Dictionary = b.intenti.get(u.i, {})
	if n.is_empty():
		return
	var t: String
	if not b.s.si_vede(b.s.unita[u.i]):
		t = "?"
	elif n.tipo == "insegue":
		var h: Dictionary = b.s.unita[n.u]
		t = "→ %s  %d" % [h.nome, b.s.danno(u, h, n.pot, "punta")]
	else:
		t = n.nome
	var corpo := 24 if not u.capo else 26
	var w := _f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, corpo).x + 20
	draw_style_box(_targa, Rect2(p - Vector2(w * 0.5, corpo + 4), Vector2(w, corpo + 9)))
	draw_string(_f, p - Vector2(w * 0.5 - 10, 3), t, HORIZONTAL_ALIGNMENT_LEFT, -1, corpo, Tema.CARTA)
