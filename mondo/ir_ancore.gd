extends LuogoIride
## Il Campo delle Àncore: sabbia d'ocra, ferro vecchio, e una catena sepolta che sa la strada.

## La strada buona sulla sabbia molle: la catena sotto. Fuori di qui si affonda.
const CATENA := [Vector2(-12.4, 2.4), Vector2(-9.5, 5.2), Vector2(-6.5, 4.4), Vector2(-5.0, 0.2), Vector2(-2.6, -1.8), Vector2(0.9, 1.6)]
const MOLLE := Rect2(-12.0, -5.0, 12.6, 14.0)
const PERLA := Vector2(8.6, 6.0)
var _n := FastNoiseLite.new()
var _affonda := false

func _init() -> void:
	super()
	_n.seed = 91
	_n.frequency = 0.02

func quota(x: float, z: float) -> float:
	var h := 0.2 + _n.get_noise_2d(x * 5.0, z * 5.0) * 0.22 + sin(x * 1.7 + _n.get_noise_2d(x * 9.0, z * 9.0) * 5.0 + z * 0.5) * 0.02
	var m := smoothstep(-13.0, -11.0, x) * smoothstep(1.6, -0.4, x)
	h = lerpf(h, 0.06 + _n.get_noise_2d(x * 20.0, z * 20.0) * 0.06, m)
	h += smoothstep(-5.2, -13.0, z + _n.get_noise_2d(x * 6.0, 9.0) * 3.0) * 2.2
	h -= smoothstep(9.0, 15.0, z) * 1.4
	return h

func colore_suolo(x: float, z: float, _y: float) -> Color:
	var k := _n.get_noise_2d(x * 9.0 + 50.0, z * 9.0) * 0.5 + 0.5
	var a := Color("d8ae74").lerp(Color("f0d8a0"), k)
	a = a.lerp(Color("a86a4a"), smoothstep(0.62, 0.8, _n.get_noise_2d(x * 13.0, z * 13.0 + 80.0) * 0.5 + 0.5) * 0.5)
	var m := smoothstep(-13.0, -11.4, x + _n.get_noise_2d(z * 12.0, 3.0)) * smoothstep(1.4, 0.0, x + _n.get_noise_2d(z * 12.0, 30.0))
	return a.lerp(Color("8a7a68").lerp(Color("a89478"), 0.5 + 0.5 * sin(x * 3.0 + k * 9.0)), m * 0.75)

func costruisci() -> void:
	limiti = Rect2(-27.0, -4.4, 57.0, 11.8)
	limiti_cam = Rect2(-20, 0.0, 44, 4.6)
	if pos == Vector2.ZERO:
		pos = Vector2(-25.0, 2.4)
	ambiente({"alto": Color("2f78b4"), "mezzo": Color("8cc8d0"), "basso": Color("ffe6b0"), "sole_col": Color("fff4cc"), "sole": Vector3(0.35, 0.34, -1), "stelle": 0.0, "ambiente": Color("c4c8d4"), "forza_ambiente": 0.85, "nebbia": Color("d8d0b0"), "luce": Color("ffe2ac"), "forza": 1.8, "angolo": Vector3(-38, 40, 0), "da": 22.0, "a": 84.0, "densita": 0.8})
	Costruttore.distesa(self, Costruttore.assi(-34, 38, 0.42, 200), Costruttore.assi(-17, 12, 0.42, 200), quota, colore_suolo, "sabbia", 7)
	Arredi.mare_in_piedi(self, Color("7ccac4"), Color("22688e"))
	_ferro()
	_molle()
	_cose()
	Arredi.polvere(self, Vector3(30, 2, 6), Vector3(3, 2, 2), Color(1.0, 0.92, 0.7, 0.6), 60, 0.05)
	carovana()
	if sfondo:
		return
	Suoni.musica("guscio")
	arrivo("ir_anc_vista", "Il Campo delle Àncore", "Tre ore di cammino, dove di solito passano le navi", "ir_anc_inizio")

func _ferro() -> void:
	var g := RandomNumberGenerator.new()
	g.seed = 12
	var tinte := [Color("8a4e36"), Color("6a5a5c"), Color("a0603c"), Color("5a6468")]
	# quelle enormi, sullo sfondo
	for q: Array in [[-21.0, -10.0, 9.0, 0.5, -0.25], [-9.0, -12.5, 11.0, -0.4, 0.35], [3.0, -10.5, 8.0, 0.9, -0.2], [23.0, -11.0, 12.0, -0.3, 0.28], [33.0, -8.0, 8.0, 0.4, -0.3]]:
		c.zona = 10 + int((q[0] + 30.0) / 16.0)
		Arredi.ancora(c, Arredi.T(Vector3(q[0], quota(q[0], q[1]) + q[2] * 0.36, q[1]), Vector3(0, q[3], q[4])), q[2], tinte[int(q[2]) % 4])
	# l'àncora «HA TENUTO», in mezzo alla strada
	c.zona = 20
	var p := Vector2(15.4, -2.6)
	Arredi.ancora(c, Arredi.T(Vector3(p.x, quota(p.x, p.y) + 2.7, p.y), Vector3(0, -0.2, 0.16)), 7.2, Color("9a5a3c"))
	c.blocca(p, Vector2(1.7, 0.5))
	c.scatola(Vector3(0.5, 0.05, 0.04), "tela", Color("f0dcb0"), Arredi.T(Vector3(p.x + 0.2, 2.0, p.y + 0.46), Vector3(0, -0.2, 0.16)))
	c.scatola(Vector3(0.36, 0.04, 0.04), "tela", Color("d0b890"), Arredi.T(Vector3(p.x + 0.24, 1.84, p.y + 0.46), Vector3(0, -0.2, 0.16)))
	punto(p + Vector2(0, 0.9), 2.0, "Leggi", recita.bind("ir_anc_ferro"), "", 2.8)
	# le altre, piantate a caso
	for i in 26:
		var x := g.randf_range(-27, 34)
		var z := g.randf_range(-7.4, -4.2) if i % 3 else g.randf_range(7.4, 9.0)
		if absf(x - p.x) < 2.6 and z < 0.0:
			continue
		c.zona = 21 + int((x + 30.0) / 13.0)
		var k := g.randf_range(1.0, 2.8) if z < 0.0 else g.randf_range(0.7, 1.1)
		Arredi.ancora(c, Arredi.T(Vector3(x, quota(x, z) + k * g.randf_range(0.2, 0.42), z), Vector3(g.randf_range(-0.3, 0.3), g.randf_range(-1.2, 1.2), g.randf_range(-0.6, 0.6))), k, tinte[i % 4], i % 4 != 1)
		c.blocca_tondo(Vector2(x, z), 0.3 * k)
	for i in 34:
		var x := g.randf_range(-30, 36)
		var z := g.randf_range(-9.5, -4.8) if i % 3 else g.randf_range(7.6, 9.4)
		c.zona = 30 + int((x + 30.0) / 13.0)
		if i % 2:
			Arredi.alga(c, x, z, quota(x, z), g.randf_range(0.5, 1.5), Color("7a9a5a") if i % 4 == 1 else Color("b86a4a"), i)
		else:
			Arredi.corallo(c, x, z, quota(x, z), g.randf_range(0.4, 0.8), [Color("e88a5a"), Color("f0c070"), Color("d86a6a")][i % 3], i)
	# catene che attraversano il sentiero, fuori dalla sabbia
	c.zona = 40
	for q: Array in [[Vector2(-23.0, -4.0), Vector2(-14.0, 2.0)], [Vector2(1.6, 2.0), Vector2(7.6, 5.4)], [Vector2(18.0, 6.4), Vector2(24.6, -3.2)]]:
		var a: Vector2 = q[0]
		var b: Vector2 = q[1]
		for i in 6:
			var u := a.lerp(b, i / 6.0)
			var w := a.lerp(b, (i + 1) / 6.0)
			Arredi.catena(c, Vector3(u.x, quota(u.x, u.y) + 0.03, u.y), Vector3(w.x, quota(w.x, w.y) + 0.03, w.y), 0.2)

func _molle() -> void:
	for i in CATENA.size() - 1:
		var n := maxi(1, int(CATENA[i].distance_to(CATENA[i + 1]) / 0.75))
		for k in n:
			eco(CATENA[i].lerp(CATENA[i + 1], float(k) / n), 0.42)
	eco(CATENA[-1], 0.5)
	# le pozze più scure e qualche bolla: si vede che qui è diverso
	c.zona = 50
	for i in 12:
		var x := -11.0 + i * 0.95
		var z := 2.0 + sin(i * 2.4) * 4.4
		c.cilindro(0.5 + 0.2 * (i % 3), 0.6 + 0.2 * (i % 3), 0.03, "metallo", Color("6f665c"), Arredi.T(Vector3(x, quota(x, z) + 0.02, z)), 14)
	innesco(Rect2(-14.0, -6, 1.6, 16), "ir_anc_ascolta", "ir_anc_inizio !ir_ascolta")
	innesco(Rect2(1.0, -6, 1.6, 16), "ir_anc_passata", "ir_ascolta !ir_anc_passata")

func _cose() -> void:
	c.zona = 52
	tavola(Vector2(5.0, -2.4), "ir_anc_tavola", 0.15)
	perla(PERLA, quota(PERLA.x, PERLA.y), "ir_anc_perla", "ir_anc_perla", Color("ff9a7a"), "ir_anc_perla_sentita")
	if not Gioco.vale("ir_anc_vinto") and not sfondo:
		for q: Array in [[16.8, 0.4, 0.8], [18.4, 3.0, 0.62], [17.6, -0.8, 0.6]]:
			eco(Vector2(q[0], q[1]), q[2], Color("ff9a8a"), "!ir_anc_vinto")
	innesco(Rect2(12.4, -6, 1.6, 16), "ir_anc_battaglia", "ir_anc_passata !ir_anc_vinto !ir_anc_visto")
	innesco(Rect2(13.4, -6, 1.6, 16), "ir_anc_ancora", "ir_anc_visto !ir_anc_vinto")
	punto(Vector2(28.4, 2.2), 2.4, "Prosegui", recita.bind("ir_anc_uscita"), "", 1.8)
	# in fondo si vedono già le canne
	c.zona = 60
	for i in 16:
		var h := 4.0 + (i * 7 % 5) * 1.3
		c.cilindro(0.34, 0.4, h, "scafo", Color("a85a86").lerp(Color("7a5aa0"), (i % 4) / 4.0), Arredi.T(Vector3(38.0 + (i % 6) * 1.3, h * 0.4, -4.0 - (i / 6) * 2.2)), 8)

func _distanza(p: Vector2) -> float:
	var d := 99.0
	for i in CATENA.size() - 1:
		d = minf(d, p.distance_to(Geometry2D.get_closest_point_to_segment(p, CATENA[i], CATENA[i + 1])))
	return d

func _process(dt: float) -> void:
	super(dt)
	if occupato or _affonda or not MOLLE.has_point(pos) or Gioco.in_cambio or Gioco.dopo != "":
		return
	if _distanza(pos) > 1.05:
		_giu()

func _giu() -> void:
	_affonda = true
	occupato = true
	nora.suona("fermo")
	Suoni.fx("tonfo", 0.7)
	var w := create_tween()
	w.tween_property(nora, "position:y", nora.position.y - 0.75, 0.55)
	await w.finished
	await riporta(CATENA[0] + Vector2(-0.9, 0.0) if pos.x < -1.4 or not Gioco.vale("ir_anc_passata") else CATENA[-1] + Vector2(0.8, 0.4))
	occupato = false
	if not Gioco.vale("ir_affondato"):
		await recita("ir_anc_affonda")
	else:
		avviso("Ascolta: la catena sa la strada")
	_affonda = false
