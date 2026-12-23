class_name Icone
extends RefCounted
## Piccole icone disegnate a linee: tipi di colpo, marea, fiato.

const COL := {"fuoco": Color("ff8a3c"), "fulmine": Color("ffe25a"), "urto": Color("e8e2f4"), "punta": Color("a9dce4"), "marea": Color("6fd0e0")}

static func disegna(q: CanvasItem, tipo: String, c: Vector2, r: float, sfondo := true) -> void:
	var col: Color = COL.get(tipo, Color.WHITE)
	if sfondo:
		q.draw_circle(c, r, Color(0.08, 0.07, 0.16, 0.92))
		q.draw_arc(c, r, 0, TAU, 24, col.darkened(0.25), 2.0, true)
	var k := r * 0.66
	var P := func(a: Array) -> PackedVector2Array:
		var o := PackedVector2Array()
		for i in range(0, a.size(), 2):
			o.append(c + Vector2(a[i], a[i + 1]) * k)
		return o
	match tipo:
		"fuoco":
			q.draw_colored_polygon(P.call([0, -1, 0.35, -0.35, 0.7, 0.1, 0.55, 0.75, 0, 1, -0.55, 0.75, -0.7, 0.15, -0.3, -0.1, -0.2, -0.5]), col)
			q.draw_colored_polygon(P.call([0.05, 0.05, 0.32, 0.5, 0, 0.88, -0.3, 0.5]), Color("fff0b0"))
		"fulmine":
			q.draw_colored_polygon(P.call([0.25, -1, -0.6, 0.15, -0.05, 0.15]), col)
			q.draw_colored_polygon(P.call([0.05, -0.15, 0.6, -0.15, -0.25, 1]), col)
		"urto":
			for i in 8:
				var a := i * TAU / 8 + 0.2
				q.draw_line(c + Vector2.from_angle(a) * k * 0.4, c + Vector2.from_angle(a) * k * (1.0 if i % 2 == 0 else 0.75), col, r * 0.2, true)
		"punta":
			q.draw_line(c + Vector2(-0.8, 0.8) * k, c + Vector2(0.3, -0.3) * k, col, r * 0.18, true)
			q.draw_colored_polygon(P.call([0.95, -0.95, 0.65, 0.05, -0.05, -0.65]), col)
		"marea":
			for j in 3:
				var l := PackedVector2Array()
				for i in 9:
					l.append(c + Vector2(-1 + i * 0.25, (j - 1) * 0.6 + sin(i * 1.57) * 0.16) * k)
				q.draw_polyline(l, col, r * 0.15, true)
