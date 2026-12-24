class_name Striscia
extends Control
## Ordine dei turni, con la marea al suo posto.

const VOLTO := Rect2(175, 118, 385, 385)   # il riquadro del viso dentro i ritratti
var b: Node
var ordine: Array[int] = []
static var _facce: Dictionary = {}

func _init(battaglia: Node) -> void:
	b = battaglia
	custom_minimum_size = Vector2(620, 104)
	mouse_filter = MOUSE_FILTER_IGNORE
	texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

func aggiorna() -> void:
	ordine = b.ante.rinvio if not b.ante.get("rinvio", []).is_empty() else b.s.ordine(8)
	queue_redraw()

## Il viso di un'unità: il ritratto se c'è, altrimenti un pezzo dello sprite.
static func faccia(u: Dictionary, dati: Dictionary) -> Array:
	if not _facce.has(u.tipo):
		var chi: String = dati.unita[u.tipo].get("figura", u.tipo)
		var p := "res://arte/ritratti/%s.png" % chi
		if ResourceLoader.exists(p):
			_facce[u.tipo] = [load(p), VOLTO]
		else:
			var q: Array = dati.unita[u.tipo].get("faccia", [56, 30, 42, 42])
			_facce[u.tipo] = [load("res://arte/sprite/%s.png" % chi), Rect2(q[0], q[1], q[2], q[3])]
	return _facce[u.tipo]

func _draw() -> void:
	var x := 0.0
	var f: Font = load("res://ui/AlegreyaSans-Bold.ttf")
	for k in ordine.size():
		var i := ordine[k]
		var l := 88.0 if k == 0 else 62.0
		var r := Rect2(x, 0, l, l)
		var nemico: bool = i >= 0 and b.s.unita[i].lato == "nemici"
		var fondo := Color("1f4f66") if i < 0 else (Color("6a2f3a") if nemico else Color("33406e"))
		var orlo := Tema.OTTONE if k == 0 else fondo.lightened(0.35)
		draw_style_box(Tema.riquadro(fondo, orlo, 10, 0, 4 if k == 0 else 2), r)
		if i < 0:
			Icone.disegna(self, "marea", r.get_center() - Vector2(0, 4), l * 0.42, false)
			var n: int = b.s.prossima_marea()
			draw_string(f, Vector2(x + 4, l - 6), "sale" if n > b.s.marea else "scende", HORIZONTAL_ALIGNMENT_CENTER, l - 8, 18, Color("d8f6ff"))
		else:
			var q := faccia(b.s.unita[i], b.s.dati)
			draw_texture_rect_region(q[0], r.grow(-5), q[1])
		x += l + 8
