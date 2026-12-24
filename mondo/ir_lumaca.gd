extends LuogoIride
## Scoglio Lumaca al tramonto: case tonde su uno scoglio tondo, una festa di nozze, il mare tutto intorno.

const MOLO := Vector2(14.6, 2.6)
var _n := FastNoiseLite.new()
var _barca: Node3D

func _init() -> void:
	super()
	_n.seed = 88
	_n.frequency = 0.02

func quota(x: float, z: float) -> float:
	var d := Vector2((x + 1.0) / 15.5, (z - 0.6) / 10.0).length()
	var h := 0.7 - smoothstep(0.72, 1.12, d + _n.get_noise_2d(x * 6.0, z * 6.0) * 0.12) * 2.6
	h += smoothstep(3.4, 0.6, Vector2(x + 11.0, (z + 2.4) * 1.2).length()) * 1.5   # il punto più alto
	return h + _n.get_noise_2d(x * 18.0, z * 18.0) * 0.03

func colore_suolo(x: float, z: float, y: float) -> Color:
	var r := Vector2(x + 1.0, (z - 0.6) * 1.4).length()
	var a := Color("d8b494").lerp(Color("f0d8b4"), 0.5 + 0.5 * sin(r * 2.4 + atan2(z - 0.6, x + 1.0)))   # la spirale della lumaca
	a = a.lerp(Color("8aa06a"), smoothstep(0.62, 0.8, _n.get_noise_2d(x * 14.0, z * 14.0 + 80.0) * 0.5 + 0.5) * 0.6)
	return Color("6a5a70").lerp(a, smoothstep(-0.3, 0.4, y))

func costruisci() -> void:
	limiti = Rect2(-15.0, -4.4, 33.4, 11.8)
	limiti_cam = Rect2(-8.6, 0.2, 21.0, 4.4)
	if pos == Vector2.ZERO:
		pos = Vector2(-1.4, 3.2)
	ambiente({"alto": Color("34408a"), "mezzo": Color("d8708a"), "basso": Color("ffc070"), "sole_col": Color("fff0b0"), "sole": Vector3(-0.3, 0.07, -1), "stelle": 0.35, "ambiente": Color("b8a0cc"), "forza_ambiente": 0.78, "nebbia": Color("e09a90"), "luce": Color("ffb880"), "forza": 1.45, "angolo": Vector3(-26, -36, 0), "da": 26.0, "a": 100.0, "densita": 0.75})
	Costruttore.distesa(self, Costruttore.assi(-22, 24, 0.4, 40), Costruttore.assi(-14, 13, 0.4, 24), quota, colore_suolo, "ciottoli", 6)
	var a := Costruttore.acqua(self, Costruttore.assi(-30, 34, 0.7, 200), Costruttore.assi(-20, 15, 0.7, 200), quota, 4)
	(get_node("Acqua") as Node3D).position.y = -0.3
	a.set_shader_parameter("quota", -0.3)
	a.set_shader_parameter("cielo", Color("ffb898"))
	a.set_shader_parameter("basso", Color("5a8ab0"))
	a.set_shader_parameter("fondo", Color("2a3a78"))
	_case()
	_festa()
	_porto()
	_gente()
	Arredi.polvere(self, Vector3(14, 2, 6), Vector3(0, 2.6, 2), Color(1.0, 0.8, 0.5, 0.8), 60, 0.06)
	if sfondo:
		return
	Suoni.musica("primavera")
	arrivo("ir_lum_vista", "Scoglio Lumaca", "In ritardo di sei ore, o in anticipo", "ir_lum_inizio")

## Una casa a chiocciola: il guscio di pietra che si avvolge, la porta tonda, un comignolo.
func _casa(x: float, z: float, r: float, col: Color, ry := 0.0) -> void:
	var y := quota(x, z)
	var o := Arredi.T(Vector3(x, y, z), Vector3(0, ry, 0))
	c.sfera(r, "intonaco", col, o * Arredi.T(Vector3(0, r * 0.62, 0)).scaled_local(Vector3(1.12, 1.0, 1.0)), 18)
	for i in 11:   # la spirale sul fianco
		var a := i * 0.62
		var d := r * (0.98 - i * 0.07)
		var p := Vector3(-cos(a) * d * 0.95, r * 0.72 + sin(a) * d * 0.8, r * 0.18 + i * r * 0.075)
		if p.y > 0.0:
			c.sfera(r * (0.34 - i * 0.02), "intonaco", col.lerp(Color("fff0d8"), 0.25 + 0.5 * (i % 2)), o * Arredi.T(p), 10)
	c.cilindro(r * 0.36, r * 0.36, 0.2, "legno", Arredi.TRAVE, o * Arredi.T(Vector3(r * 0.52, r * 0.42, r * 0.82), Vector3(PI / 2 - 0.12, 0.45, 0)), 16)
	c.cilindro(r * 0.3, r * 0.3, 0.24, "assi", Color("3f8a94"), o * Arredi.T(Vector3(r * 0.53, r * 0.4, r * 0.84), Vector3(PI / 2 - 0.12, 0.45, 0)), 16)
	c.cilindro(r * 0.15, r * 0.15, 0.1, "vetro", Color("ffd27a"), o * Arredi.T(Vector3(r * 0.02, r * 1.0, r * 0.98), Vector3(PI / 2 - 0.3, 0, 0)), 12)
	c.alone(o * Vector3(r * 0.02, r * 1.0, r * 1.2), r * 1.3, Color(1, 0.75, 0.4, 0.5))
	c.cilindro(0.16, 0.2, 0.9, "pietra", Color("a08a80"), o * Arredi.T(Vector3(r * 0.4, r * 1.7, -r * 0.1)), 8)
	c.blocca_tondo(Vector2(x, z), r * 1.05)

func _case() -> void:
	var tinte := [Color("f0c8b0"), Color("e8d8c0"), Color("d8b0b8"), Color("c8c8d8"), Color("f0d8a8")]
	for q: Array in [[-6.6, -4.4, 1.9, 0], [-1.6, -5.2, 2.2, 1], [3.6, -4.6, 1.8, 2], [8.0, -3.9, 1.7, 4], [-4.2, -7.6, 1.8, 3], [1.4, -8.0, 1.9, 4], [6.2, -7.2, 1.7, 0]]:
		c.zona = 10 + int(q[3])
		_casa(q[0], q[1], q[2], tinte[q[3]], -0.1 + 0.05 * q[3])

func _festa() -> void:
	c.zona = 20
	for q: Array in [[-6.0, 0.4], [-6.0, 6.8], [6.4, 0.2], [6.4, 6.8]]:
		var y := quota(q[0], q[1])
		c.cilindro(0.08, 0.11, 3.8, "legno", Arredi.TRAVE, Arredi.T(Vector3(q[0], y + 1.9, q[1])), 8)
		c.blocca_tondo(Vector2(q[0], q[1]), 0.15)
		c.sfera(0.16, "tela", Color("e0644c"), Arredi.T(Vector3(q[0], y + 3.85, q[1])), 8)
	Arredi.festone(c, Vector3(-6.0, 4.3, 0.4), Vector3(6.4, 4.3, 0.2), 22, 0.9, true)
	Arredi.festone(c, Vector3(-6.0, 4.3, 0.4), Vector3(-6.0, 4.3, 6.8), 9, 0.5, false)
	Arredi.festone(c, Vector3(6.4, 4.3, 0.2), Vector3(6.4, 4.3, 6.8), 9, 0.5, false)
	c.luce(Vector3(0.0, 2.8, 2.6), Color("ffb060"), 2.6, 10.0)
	# la tavolata
	var t := Vector2(-1.6, -1.4)
	var y0 := quota(t.x, t.y)
	c.scatola(Vector3(6.4, 0.08, 1.1), "tela", Color("f8f0e0"), Arredi.T(Vector3(t.x, y0 + 0.82, t.y)))
	c.scatola(Vector3(6.44, 0.4, 0.04), "tela", Color("f0e4d0"), Arredi.T(Vector3(t.x, y0 + 0.64, t.y + 0.55)))
	for i in 9:
		var p := Vector3(t.x - 2.8 + i * 0.7, y0 + 0.88, t.y + 0.16 * (1 if i % 2 else -1))
		c.cilindro(0.2, 0.15, 0.07, "intonaco", [Color("e8f0f0"), Color("a8d0d0"), Color("f0b8a0")][i % 3], Arredi.T(p), 12)
		c.sfera(0.11, "tela", [Color("d87a3a"), Color("8aa04a"), Color("e8c860"), Color("c84a4a")][i % 4], Arredi.T(p + Vector3(0, 0.08, 0)), 8)
	c.blocca(t, Vector2(3.2, 0.6))
	load("res://mondo/ir_borgo.gd").pentola(c, Vector3(2.4, quota(2.4, -1.2), -1.2), false)
	c.blocca_tondo(Vector2(2.4, -1.2), 0.55)
	# l'àncora con la corda nuova
	var a := Vector2(4.6, 1.4)
	Arredi.ancora(c, Arredi.T(Vector3(a.x, quota(a.x, a.y) + 0.8, a.y), Vector3(0, 0.3, 0.2)), 1.7, Color("6a7488"))
	c.blocca_tondo(a, 0.4)
	for i in 5:
		c.anello(0.34, 0.44, "tela", Color("f0dcb0").darkened(0.04 * (i % 2)), Arredi.T(Vector3(a.x + 1.1, quota(a.x + 1.1, a.y) + 0.06 + i * 0.09, a.y + 0.3)))
	c.tratto(Vector3(a.x + 0.7, quota(a.x, a.y) + 0.4, a.y + 0.3), Vector3(a.x + 0.1, quota(a.x, a.y) + 1.5, a.y), 0.05, 0.05, "tela", Color("f0dcb0"))
	for i in 12:
		var q := Vector2(-13.0 + i * 2.1, 7.8 + 0.3 * sin(i * 2.0))
		if quota(q.x, q.y) > 0.0:
			Arredi.alga(c, q.x, q.y, quota(q.x, q.y), 0.6, Color("7aa85a"), i)

func _porto() -> void:
	c.zona = 30
	passerelle.append(Arredi.passerella(c, Vector2(12.2, 2.6), Vector2(18.0, 2.6), 0.5, 2.2))
	for q: Vector2 in [Vector2(13.0, 1.2), Vector2(17.6, 1.2), Vector2(17.6, 4.0)]:
		c.cilindro(0.1, 0.13, 2.0, "legno", Arredi.TRAVE, Arredi.T(Vector3(q.x, 0.3, q.y)), 8)
	Arredi.lanterna(c, Vector3(17.6, 1.4, 1.2))
	c.luce(Vector3(17.4, 1.9, 1.8), Color("ffb25a"), 1.8, 6.0)
	Arredi.barca(c, 15.4, 5.2, -0.3, 0.1)
	_barca = Node3D.new()   # quella di Marosa, che arriva alla fine
	var k := Costruttore.new()
	Arredi.barca(k, 0.0, 0.0, 0.0, 0.0)
	k.cilindro(0.06, 0.09, 4.2, "legno", Arredi.TRAVE, Arredi.T(Vector3(0.3, 2.2, 0)), 8)
	for i in 7:   # la vela, a strisce
		var l := 2.3 - i * 0.32
		k.scatola(Vector3(l, 0.44, 0.05), "tela", Color("4fc0a8") if i % 2 else Color("6ad8bc"), Arredi.T(Vector3(0.3 - l * 0.5, 1.2 + i * 0.44, 0), Vector3(0, 0.05 * i, 0)))
	k.posa(_barca)
	add_child(_barca)
	_barca.position = Vector3(40.0, -0.3, 0.2)
	_barca.visible = Gioco.vale("ir_lum_tazio")
	if _barca.visible:
		_barca.position.x = 25.0
	punto(MOLO, 1.8, "Guarda", recita.bind("ir_lum_molo"), "", 2.0)

func _gente() -> void:
	var inizio := not Gioco.vale("ir_lum_inizio")
	persona("palmira", Vector2(0.6, 0.6) if inizio else Vector2(-5.2, 2.2), recita.bind("ir_lum_palmira"), "sx" if inizio else "dx")
	persona("ivo", Vector2(6.2, -1.2) if inizio else Vector2(3.0, 3.0), recita.bind("ir_lum_ivo"), "sx")
	persona("nerina", Vector2(1.4, 3.4), recita.bind("ir_lum_nerina"), "dx")
	persona("ottavio", Vector2(-3.6, 5.6), recita.bind("ir_lum_ottavio"), "dx")
	persona("costanzo", Vector2(8.6, 5.0), recita.bind("ir_lum_costanzo"), "sx")
	persona("pepe", Vector2(-3.4, 0.0) if not inizio else Vector2(-2.6, 4.2), recita.bind("ir_lum_pepe"), "su" if not inizio else "dx")
	persona("tazio", Vector2(-11.0, -1.8), recita.bind("ir_lum_tazio"), "sx")
	for q: Array in [["pescivendola", -0.4, 6.4, "dx"], ["nomade", 1.2, 6.6, "sx"], ["salaia", 9.6, 0.6, "sx"]]:
		metti(q[0], Vector2(q[1], q[2]), q[3])
		c.blocca_tondo(Vector2(q[1], q[2]), 0.4)
	if inizio:
		return
	for id: String in ["pescivendola", "nomade"]:   # si balla
		for f in get_children():
			if f is Figura and f.id == id and f.ha("gioia"):
				f.suona("gioia")

## Serve alla scena d'arrivo: gli altri prendono posto intorno alla festa.
func segnala() -> void:
	if Gioco.vale("ir_lum_tazio"):
		if not _barca.visible:
			_barca.visible = true
			create_tween().tween_property(_barca, "position:x", 25.0, 5.0).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
			avviso("Una vela, verso il molo")
		return
	dialogo.nascondi()
	await Gioco.velo(1.0, 0.6)
	for q: Array in [["palmira", Vector2(-5.2, 2.2), "dx"], ["ivo", Vector2(3.0, 3.0), "sx"], ["pepe", Vector2(-3.4, 0.0), "su"]]:
		var g: Dictionary = gente[q[0]]
		g.pos = q[1]
		g.verso = q[2]
		g.ingombro.c = q[1]
		g.fig.position = Vector3(q[1].x, suolo(q[1]), q[1].y)
		g.fig.verso = q[2]
		for x in punti:
			if x.get("chi", "") == q[0]:
				x.pos = q[1]
	cam_fissa = null
	_camera(1.0)
	await Gioco.velo(0.0, 0.8)

func arriva_marosa() -> void:
	dialogo.nascondi()
	_barca.visible = true
	cam_fissa = Vector2(15.0, 2.4)
	var w := create_tween()
	w.tween_property(_barca, "position:x", 20.2, 1.8).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	await w.finished
	var f := metti("marosa", Vector2(17.4, 2.5), "sx")
	gente["marosa"] = {"fig": f, "pos": Vector2(17.4, 2.5), "verso": "sx", "ingombro": {"c": Vector2.INF, "r": 0.4}}
	await cammina("marosa", Vector2(15.9, 2.6), 1.6)
	f.verso = "sx"
	nora.guarda(Vector2.RIGHT)

func chiudi_storia() -> void:
	Gioco.segna("ir_fine")
	Gioco.dopo = ""
	Gioco.punto = pos
	Gioco.salva()
	dialogo.chiudi()
	Gioco.vai("fine")
	await mai
