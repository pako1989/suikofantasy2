class_name Figura
extends Node3D
## Un personaggio in pixel nel mondo 3D, con le sue animazioni.

const PX := 0.0205
static var _fogli: Dictionary = {}

var id := ""
var foglio: Dictionary
var anim := ""
var verso := "giu"          # giu, su, dx, sx
var veloce := 6.0
var mat: ShaderMaterial
var _t := 0.0
var _q := 0
var _una_volta := false
var _poi := ""
signal finita

static func fogli() -> Dictionary:
	if _fogli.is_empty():
		_fogli = JSON.parse_string(FileAccess.get_file_as_string("res://arte/sprite/fogli.json"))
	return _fogli

static func crea(chi: String, scala := 1.0) -> Figura:
	var f := Figura.new()
	f.id = chi
	f.name = chi.capitalize()
	f.foglio = fogli()[chi]
	var tex: Texture2D = load("res://arte/sprite/%s.png" % chi)
	var w: float = f.foglio.l
	var h: float = f.foglio.a
	var q := QuadMesh.new()
	q.size = Vector2(w, h) * PX * scala
	q.center_offset = Vector3((w * 0.5 - f.foglio.px), f.foglio.py - h * 0.5, 0) * PX * scala
	q.custom_aabb = AABB(Vector3(-3, -1, -3) * scala, Vector3(6, 6, 6) * scala)
	f.mat = ShaderMaterial.new()
	f.mat.shader = load("res://shader/figura.gdshader")
	f.mat.set_shader_parameter("foglio", tex)
	f.mat.set_shader_parameter("passo", Vector2(1.0 / tex.get_width(), 1.0 / tex.get_height()))
	var m := MeshInstance3D.new()
	m.mesh = q
	m.material_override = f.mat
	f.add_child(m)
	f._t = randf() * 4.0
	f.suona("fermo")
	return f

## Cambia disegno restando dov'è (un elmo tolto, un vestito diverso). Funziona fra fogli con la stessa cella.
func cambia(chi: String) -> void:
	id = chi
	foglio = fogli()[chi]
	mat.set_shader_parameter("foglio", load("res://arte/sprite/%s.png" % chi))
	_mostra()

func ha(a: String) -> bool:
	return foglio.anim.has(a + "_lato") or foglio.anim.has(a) or foglio.anim.has(a + "_giu")

func suona(a: String, una_volta := false, poi := "fermo", v := 0.0) -> void:
	if a == anim and not una_volta:
		return
	anim = a
	_una_volta = una_volta
	_poi = poi
	veloce = v if v > 0.0 else {"cammina": 12.0, "colpo": 6.5, "magia": 3.2, "fermo": 3.5, "guardia": 4.0, "gioia": 4.0}.get(a, 5.0)
	if una_volta:
		_t = 0.0
	_mostra()

func guarda(d: Vector2) -> void:
	if d.length() < 0.01:
		return
	if absf(d.x) >= absf(d.y) * 0.9:
		verso = "dx" if d.x > 0 else "sx"
	else:
		verso = "giu" if d.y > 0 else "su"
	_mostra()

func _process(dt: float) -> void:
	_t += dt * veloce
	_mostra()

func _mostra() -> void:
	var v := "lato" if verso in ["dx", "sx"] else verso
	var k := anim + "_" + v
	if not foglio.anim.has(k):
		k = anim + "_lato" if foglio.anim.has(anim + "_lato") else anim
	if not foglio.anim.has(k):
		return
	var r: Array = foglio.anim[k]
	var n := int(r[1])
	var i := int(_t) % n
	if _una_volta and _t >= n:
		_una_volta = false
		i = n - 1
		var p := _poi
		finita.emit()
		if p != "" and not _una_volta:
			suona(p)
			return
	elif _una_volta:
		i = mini(int(_t), n - 1)
	elif _poi == "" and anim in ["colpo", "magia", "ko"]:
		i = n - 1
	var tex: Texture2D = mat.get_shader_parameter("foglio")
	var s := Vector2(foglio.l / float(tex.get_width()), foglio.a / float(tex.get_height()))
	mat.set_shader_parameter("riquadro", Vector4(i * s.x, int(r[0]) * s.y, s.x, s.y))
	# i nemici sono disegnati verso sinistra, gli eroi verso destra
	var gira := (verso == "sx") if foglio.anim.has("fermo_giu") else (verso == "dx")
	mat.set_shader_parameter("specchio", 1.0 if gira else 0.0)

func lampo(col := Color.WHITE, t := 0.18) -> void:
	var w := create_tween()
	w.tween_method(func(a: float) -> void: mat.set_shader_parameter("lampo", Color(col, a)), 0.9 if Gioco.opzioni.lampi else 0.35, 0.0, t)

func bordo(col: Color) -> void:
	mat.set_shader_parameter("bordo", col)
