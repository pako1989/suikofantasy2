extends Luogo
## La Chiocciola: un cortile tondo in cima a Lanterna Prima, con il faro addosso. Tre stati: di luce, con l'olio al massimo, di notte.

const ALTO := 2.4
const CENTRO := Vector2(0, 2.0)
const CAMPANILE := Vector3(-3.0, 0, -7.6)
const LAMPADA := Vector3(2.4, 8.2, -40.0)
const STELLA := Vector3(1.6, 17.0, -30.0)
enum {LUCE, PIEDE, NOTTE}
var ora := LUCE
var _telo: Node3D
var _falene: Node3D
var _ombra: Node3D
var _stella: Node3D
var _cielo: MeshInstance3D
var _dritto := 0.0
var _t := 0.0

func quota(x: float, z: float) -> float:
	if z > 8.0:
		return -6.0
	if x < 8.0:
		return 0.0
	if x < 12.0:
		return ceilf((x - 8.0) / 0.4) * 0.24
	return ALTO

func costruisci() -> void:
	ora = NOTTE if Gioco.vale("nl_inizio") else PIEDE if Gioco.vale("c4") else LUCE
	c.spento = ora == NOTTE
	limiti = Rect2(-13.6, -5.6, 33.4, 12.2)
	limiti_cam = Rect2(-8.0, -0.4, 22.0, 3.6)
	cam_su = 1.3
	if pos == Vector2.ZERO:
		pos = Vector2(-12.0, 3.0)
	if ora == NOTTE:
		ambiente({"alto": Color("040718"), "mezzo": Color("0e1844"), "basso": Color("2a3c78"), "sole_col": Color("d0dcff"), "sole": Vector3(-0.5, 0.4, -1), "stelle": 3.4, "ambiente": Color("8494dc"), "forza_ambiente": 0.66, "nebbia": Color("162254"), "luce": Color("b0c0f4"), "forza": 0.95, "angolo": Vector3(-44, 36, 0), "da": 30.0, "a": 140.0})
	else:
		var piena := ora == PIEDE
		ambiente({"alto": Color("5a64a4") if not piena else Color("8a7a9c"), "mezzo": Color("eeb080"), "basso": Color("ffe8b0"), "sole_col": Color("fff4cc"), "sole": Vector3(0.05, 0.3, -1), "stelle": 0.0, "ambiente": Color("ecd8c8"), "forza_ambiente": 0.95 if not piena else 1.1, "nebbia": Color("f4d4a4"), "luce": Color("ffe6b8"), "forza": 1.15, "angolo": Vector3(-50, -16, 0), "da": 26.0, "a": 130.0, "densita": 0.6})
	_suolo()
	_case()
	_faro()
	_cortile()
	_terrazza()
	if ora == NOTTE:
		_notte()
	elif ora == PIEDE:
		_piede()
	else:
		_gente()

func _suolo() -> void:
	c.zona = 1
	c.scatola(Vector3(30.0, 0.5, 18.0), "ciottoli", Color("d8c4a0"), Arredi.T(Vector3(-7.0, -0.32, -1.4)))
	for g in 5:   # giri di lastre, uno dentro l'altro: il cortile è l'ultima curva della spirale
		c.zona = 2 + g / 2
		var r := 2.0 + g * 1.45
		var n := 12 + g * 7
		for i in n:
			var a := (i + 0.5 * (g % 2)) * TAU / n
			var z := CENTRO.y + cos(a) * r * 0.8
			if z > 7.0:
				continue
			c.scatola(Vector3(TAU * r / n - 0.08, 0.12, 1.1), "pietra", (Color("ecd9b4") if g % 2 else Color("cdb48c")).darkened(fposmod(i * 0.37 + g * 0.23, 0.13)), Arredi.T(Vector3(CENTRO.x + sin(a) * r, -0.05, z), Vector3(0, a, 0)))
	c.zona = 5
	for i in 10:
		var y := (i + 1) * 0.24
		c.scatola(Vector3(0.42, y + 0.3, 7.6), "pietra", Color("ecdcbc").darkened(0.05 * (i % 2)), Arredi.T(Vector3(8.2 + i * 0.4, y * 0.5 - 0.15, 2.8)))
	for i in 6:
		for k in 5:
			c.scatola(Vector3(1.74, 0.4, 1.94), "pietra", Color("e0d0b0").darkened(fposmod(i * 0.29 + k * 0.41, 0.14)), Arredi.T(Vector3(12.9 + i * 1.8, ALTO - 0.2, -1.9 + k * 2.0)))
	c.scatola(Vector3(11.0, ALTO, 10.2), "pietra", Color("b8a488"), Arredi.T(Vector3(17.4, ALTO * 0.5 - 0.3, 2.0)))
	c.scatola(Vector3(4.2, 3.4, 3.0), "pietra", Color("cbb898"), Arredi.T(Vector3(10.0, 1.4, -2.6)))
	c.scatola(Vector3(4.4, 0.24, 3.2), "pietra", Color("f0e2c4"), Arredi.T(Vector3(10.0, 3.2, -2.6)))
	c.blocca(Vector2(10.0, -3.2), Vector2(2.2, 2.2))
	c.zona = 6
	Citta.muretto(c, Vector2(-15.0, 7.0), Vector2(7.8, 7.0), 0.0)
	Citta.muretto(c, Vector2(12.2, 7.0), Vector2(21.6, 7.0), ALTO)
	c.scatola(Vector3(38.0, 8.0, 0.5), "pietra", Color("a89a88"), Arredi.T(Vector3(3.0, -4.5, 7.3)))
	Citta.muretto(c, Vector2(12.4, -3.0), Vector2(21.6, -3.0), ALTO, false)

## Il cerchio delle case: ognuna guarda il pozzo.
func _case() -> void:
	var q := [[-63.0, 4.2, 3, 1, false], [-38.0, 4.4, 4, 2, true], [33.0, 4.4, 3, 3, true], [58.0, 4.4, 4, 4, false]]
	for i in q.size():
		c.zona = 10 + i
		var a := deg_to_rad(q[i][0])
		var p := Vector3(CENTRO.x + sin(a) * 11.2, 0, CENTRO.y - cos(a) * 10.4)
		Citta.palazzo(c, p, q[i][1], 3.6, q[i][2], q[i][3], {"ry": -a * 0.8, "porta": 0.0 if i != 1 else 0.6, "fronte": q[i][4], "tetto": Citta.TETTI[[3, 2, 1, 0][i]], "accese": 1, "sfondo": true})
	c.zona = 14
	Citta.palazzo(c, Vector3(-13.6, 0, -5.4), 4.6, 3.8, 3, 5, {"porta": 0.8, "accese": 1, "tetto": Citta.TETTI[4]})
	for i in 19:   # chi sta nel cerchio non passa fra le case
		var a := deg_to_rad(-66.0 + i * 7.0)
		c.blocca_tondo(CENTRO + Vector2(sin(a) * 9.3, -cos(a) * 8.1), 1.0)
	c.zona = 15
	Citta.campanile(c, CAMPANILE, 2.7, 8.4, Citta.TETTI[1])
	# l'insegna dell'albergo, e la campanella col calzino
	var o := Arredi.T(Vector3(-5.35, 0, -4.05), Vector3(0, deg_to_rad(30.0), 0))
	c.scatola(Vector3(2.3, 0.56, 0.08), "assi", Color("2a2440"), o * Arredi.T(Vector3(0, 2.75, 0)))
	c.scatola(Vector3(2.44, 0.08, 0.14), "legno", Color("d8a848"), o * Arredi.T(Vector3(0, 3.06, 0)))
	insegna("Albergo del Buio", o * Vector3(0, 2.75, 0.06), 40)
	get_child(-1).modulate = Color("f4e2b0")
	get_child(-1).rotation.y = deg_to_rad(30.0)
	c.zona = 16
	for i in 15:   # la spirale che continua, più in alto e più in basso
		var x := -26.0 + i * 3.9
		if absf(x - LAMPADA.x) < 3.4:
			continue
		Citta.palazzo(c, Vector3(x, 0.6 + (i % 3) * 0.9, -13.6 - (i % 2) * 2.6), 4.0, 3.6, 3 + i % 2, i + 2, {"porta": false, "cieca": true, "fronte": i % 3 == 1, "accese": 1, "sfondo": true})
	for i in 7:
		c.zona = 17
		if absf(-7.0 + i * 3.4 - LAMPADA.x) < 3.2:
			continue
		Citta.palazzo(c, Vector3(-7.0 + i * 3.4, -3.0, -19.0 - (i % 2) * 3.0), 3.6, 3.4, 2 + i % 2, i, {"porta": false, "cieca": true, "fronte": i % 2 == 0, "accese": 1, "sfondo": true})

func _faro() -> void:
	var p := Vector3(LAMPADA.x, 0, LAMPADA.z)
	c.zona = 20
	c.cilindro(3.2, 5.2, 24.0, "pietra", Color("fbf2e0"), Arredi.T(p + Vector3(0, LAMPADA.y - 14.0, 0)), 24)
	for h: float in [-12.0, -7.0]:
		c.cilindro(3.9 - h * 0.05, 4.0 - h * 0.05, 1.2, "pietra", Color("d8a848"), Arredi.T(p + Vector3(0, LAMPADA.y + h, 0)), 24)
	c.cilindro(4.6, 3.8, 0.9, "metallo", Color("d8a848"), Arredi.T(p + Vector3(0, LAMPADA.y - 2.6, 0)), 24)
	c.cilindro(2.7, 2.7, 4.0, "lume", Color("fff6d8"), Arredi.T(LAMPADA), 16)
	c.cilindro(0.2, 4.0, 3.2, "scafo", Arredi.ROSSO, Arredi.T(LAMPADA + Vector3(0, 3.6, 0)), 16)
	if ora == NOTTE:
		return
	c.alone(LAMPADA + Vector3(0, 0, 5), 26.0 if ora == LUCE else 50.0, Color(1.0, 0.9, 0.66, 0.85))
	if ora == LUCE and not Gioco.vale("ch_stella") and Gioco.dopo != "ch_vinto":
		_falene = Node3D.new()
		_falene.position = LAMPADA + Vector3(0, 0, 3)
		add_child(_falene)
		var d := Costruttore.new()
		var g := RandomNumberGenerator.new()
		g.seed = 12
		for i in 26:
			var a := i * TAU / 26
			_ali(d, Vector3(cos(a) * g.randf_range(4, 7), g.randf_range(-3, 3), sin(a) * 5.0), 2.4, a)
		d.posa(_falene)

## Una falena vista da lontano: due ali e niente altro.
static func _ali(d: Costruttore, p: Vector3, k: float, giro := 0.0) -> void:
	for s: float in [-1.0, 1.0]:
		d.scatola(Vector3(0.46, 0.04, 0.34) * k, "tela", Color("fdf8ea"), Arredi.T(p, Vector3(0.2, giro, 0)) * Arredi.T(Vector3(s * 0.2 * k, 0.08 * k, 0), Vector3(0, s * 0.3, s * 0.5)))

func _cortile() -> void:
	c.zona = 30
	# il pozzo
	var p := Vector3(CENTRO.x, 0, CENTRO.y)
	for i in 14:
		var a := i * TAU / 14
		c.scatola(Vector3(0.44, 0.8, 0.3), "pietra", Color("d8c8b0").darkened(0.07 * (i % 3)), Arredi.T(p + Vector3(sin(a) * 0.9, 0.4, cos(a) * 0.9), Vector3(0, a, 0)))
	c.cilindro(0.8, 0.8, 0.06, "metallo" if ora == NOTTE else "lume", Color("23366a") if ora == NOTTE else Color("ffeab0"), Arredi.T(p + Vector3(0, 0.45, 0)), 18)
	for s: float in [-1.0, 1.0]:
		c.scatola(Vector3(0.14, 2.3, 0.14), "legno", Citta.TRAVE, Arredi.T(p + Vector3(s * 0.95, 1.15, 0)))
	c.cilindro(0.1, 0.1, 2.1, "legno", Arredi.LEGNO, Arredi.T(p + Vector3(0, 2.0, 0), Vector3(0, 0, PI / 2)), 8)
	Citta.falda(c, Arredi.T(p + Vector3(0, 2.75, 0)), 2.5, 0.9, 0.7, Citta.TETTI[0], 3, false)
	c.tratto(p + Vector3(0.1, 2.0, 0), p + Vector3(0.1, 1.2, 0), 0.02, 0.02, "tela", Color("c8b890"), 4)
	c.cilindro(0.17, 0.13, 0.3, "assi", Arredi.LEGNO, Arredi.T(p + Vector3(0.1, 1.05, 0)), 9)
	c.blocca_tondo(CENTRO, 1.15)
	for q: Array in [[-6.6, 4.6], [6.4, 5.2], [5.4, -2.6], [-9.6, -1.2]]:
		Arredi.globo(c, q[0], q[1], 0.0, q[0] > -7.0)
	Citta.albero(c, Vector3(-10.6, 0, 5.4), 3.6, Color("a8b04a"), 4, Color("fff0b0"))
	c.blocca_tondo(Vector2(-10.6, 5.4), 0.5)
	# la garitta di Ettore
	c.zona = 31
	var g := Vector3(3.6, 0, -4.4)
	for i in 3:
		c.scatola(Vector3(1.2 if i == 1 else 0.12, 2.3, 0.12 if i == 1 else 1.0), "assi", Color("3f5a8a") if i == 1 else Color("f0e6d0"), Arredi.T(g + Vector3((i - 1) * 0.6, 1.15, -0.5 if i == 1 else 0.0)))
	c.cilindro(0.05, 1.0, 0.8, "scafo", Color("3f5a8a"), Arredi.T(g + Vector3(0, 2.7, 0), Vector3(0, PI / 4, 0)), 4)
	c.sfera(0.1, "metallo", Color("e6bd62"), Arredi.T(g + Vector3(0, 3.15, 0)), 8)
	c.blocca(Vector2(g.x, g.z), Vector2(0.75, 0.6))
	for q: Array in [[-7.6, 5.9], [4.6, 6.2], [7.2, -0.6]]:   # vasi
		c.cilindro(0.34, 0.24, 0.5, "intonaco", Color("c8704a"), Arredi.T(Vector3(q[0], 0.25, q[1])), 10)
		for k in 7:
			c.sfera(0.18, "tela", Citta.FOGLIA.darkened(0.1 * (k % 2)), Arredi.T(Vector3(q[0] + cos(k * 0.9) * 0.2, 0.62, q[1] + sin(k * 0.9) * 0.16)), 6)
			c.sfera(0.1, "tela", Citta.FIORI[(k + int(q[0] + 30)) % 5], Arredi.T(Vector3(q[0] + cos(k * 0.9 + 0.4) * 0.26, 0.78, q[1] + 0.08 + sin(k * 0.9) * 0.16)), 6)
	if ora == LUCE:
		_telo = _tenda(Gioco.vale("ch_stella") or Gioco.dopo == "ch_vinto")
		_telo.visible = Gioco.vale("ch_provato")
		_ombra = _buio()
		_ombra.visible = _telo.visible
		_stella = _astro()
		_stella.visible = Gioco.vale("ch_stella")
	elif ora == PIEDE:   # la lampada in più, dove c'era il telo
		c.tratto(CAMPANILE + Vector3(1.4, 7.4, 1.0), Vector3(5.4, 7.0, -6.0), 0.05, 0.05, "metallo", Arredi.FERRO, 6)
		c.sfera(0.7, "lume", Color("fffbe8"), Arredi.T(Vector3(1.8, 6.5, -6.2)), 14)
		c.cilindro(0.2, 0.76, 0.5, "metallo", Color("d8a848"), Arredi.T(Vector3(1.8, 7.1, -6.2)), 14)
		c.alone(Vector3(1.8, 6.5, -5.6), 9.0, Color(1.0, 0.94, 0.76, 0.9))
		c.luce(Vector3(1.8, 5.6, -4.0), Color("fff0c8"), 2.6, 12.0)

## Il telo cucito in tre pezzi: velluto, mantello, drappo.
func _tenda(falene: bool) -> Node3D:
	var n := Node3D.new()
	var d := Costruttore.new()
	var a := CAMPANILE + Vector3(1.2, 8.0, 1.5)
	var b := Vector3(6.0, 7.7, -5.6)
	d.tratto(a, b, 0.05, 0.05, "tela", Color("c8b890"), 5)
	var tinte := [Color("2a1c3c"), Color("1c2444"), Color("1a1a26")]
	for i in 15:
		var t := (i + 0.5) / 15.0
		var p := a.lerp(b, t)
		var h := 4.2 + sin(i * 1.7) * 0.2
		d.scatola(Vector3(a.distance_to(b) / 15.0 + 0.05, h, 0.06), "tela", (tinte[i / 5] as Color).lightened(0.05 * (i % 2)), Arredi.T(p + Vector3(0, -h * 0.5, 0.05 * (i % 2)), Vector3(0, -0.06 + 0.2 * (i % 2), 0)))
		if i % 5 == 4 and i < 14:
			for k in 9:   # i punti di spago di Ulisse
				d.scatola(Vector3(0.3, 0.05, 0.04), "tela", Color("e8d8a8"), Arredi.T(p + Vector3(0.24, -0.4 - k * 0.44, 0.14), Vector3(0, 0, 0.5)))
	if falene:
		var g := RandomNumberGenerator.new()
		g.seed = 5
		for i in 34:
			var p := a.lerp(b, g.randf_range(0.05, 0.95)) + Vector3(0, -g.randf_range(0.3, 3.8), 0.2)
			for s: float in [-1.0, 1.0]:
				d.scatola(Vector3(0.2, 0.3, 0.03), "tela", Color("fdf8ea"), Arredi.T(p + Vector3(s * 0.09, 0, 0), Vector3(0, s * 0.3, s * 0.35)))
	d.posa(n)
	add_child(n)
	return n

## La striscia d'ombra: undici passi, dal campanile al pozzo.
func _buio() -> Node3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.vertex_color_use_as_albedo = true
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var xs := [-3.2, -2.2, 3.6, 4.6]
	for i in 3:
		for k in 2:
			var z0 := -5.6 + k * 9.0
			var z1 := 3.4 if k == 0 else 5.4
			var f := func(x: int, z: float) -> void:
				st.set_color(Color(0.1, 0.08, 0.3, 0.6 if x in [1, 2] and z < 4.0 else 0.0))
				st.add_vertex(Vector3(xs[x], 0.05, z))
			for v: Array in [[i, z0], [i + 1, z0], [i + 1, z1], [i, z0], [i + 1, z1], [i, z1]]:
				f.call(v[0], v[1])
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mi

func _astro() -> Node3D:
	var d := Costruttore.new()
	d.sfera(0.2, "lume", Color("ffffff"), Arredi.T(Vector3.ZERO), 8)
	d.alone(Vector3(0, 0, 0.3), 3.6, Color(0.86, 0.92, 1.0, 1.0))
	var n := Node3D.new()
	d.posa(n)
	n.position = STELLA
	add_child(n)
	_notte_ritagliata()
	return n

## Il pezzo di cielo che il telo ha tolto al faro: più scuro al centro, sfumato ai bordi.
func _notte_ritagliata() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tinta := Color(0.12, 0.12, 0.34)
	for i in 32:
		var a := i * TAU / 32
		var b := (i + 1) * TAU / 32
		for g: Array in [[0.0, 0.92, 7.0, 0.8], [7.0, 0.8, 15.0, 0.0]]:
			for v: Array in [[a, g[0], g[1]], [a, g[2], g[3]], [b, g[2], g[3]], [a, g[0], g[1]], [b, g[2], g[3]], [b, g[0], g[1]]]:
				st.set_color(Color(tinta, v[2]))
				st.add_vertex(Vector3(cos(v[0]) * v[1] * 1.2, sin(v[0]) * v[1] * 0.8, 0))
	_cielo = MeshInstance3D.new()
	_cielo.mesh = st.commit()
	var m := (_ombra as MeshInstance3D).material_override.duplicate() as StandardMaterial3D
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.disable_fog = true
	m.render_priority = -1
	_cielo.material_override = m
	_cielo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_cielo.position = STELLA + Vector3(0, -1.0, -2.0)
	_cielo.visible = Gioco.vale("ch_stella")
	add_child(_cielo)

## La terrazza del professore: il cannocchiale e trecento cieli.
func _terrazza() -> void:
	c.zona = 40
	c.scatola(Vector3(6.4, 3.0, 0.16), "assi", Color("8f6a4a"), Arredi.T(Vector3(16.2, ALTO + 1.6, -2.5)))
	for x: float in [12.9, 19.5]:
		c.scatola(Vector3(0.18, 3.5, 0.24), "legno", Citta.TRAVE, Arredi.T(Vector3(x, ALTO + 1.75, -2.5)))
	c.scatola(Vector3(7.2, 0.18, 0.7), "scafo", Citta.TETTI[2], Arredi.T(Vector3(16.2, ALTO + 3.5, -2.3), Vector3(0.2, 0, 0)))
	var g := RandomNumberGenerator.new()
	g.seed = 3
	for i in 24:
		var p := Vector3(13.5 + (i % 8) * 0.77, ALTO + 0.8 + (i / 8) * 0.88, -2.38)
		var o := Arredi.T(p, Vector3(0, 0, g.randf_range(-0.05, 0.05)))
		c.scatola(Vector3(0.68, 0.8, 0.03), "tela", Color("1e2348"), o)
		for k in 7:
			c.scatola(Vector3(0.05, 0.05, 0.02), "lume", Color("fff6d8"), o * Arredi.T(Vector3(g.randf_range(-0.28, 0.28), g.randf_range(-0.33, 0.33), 0.03)))
	# il cannocchiale
	c.zona = 41
	var o := Vector3(17.4, ALTO, 0.6)
	for i in 3:
		var a := i * TAU / 3 + 0.5
		c.tratto(o + Vector3(cos(a) * 0.9, 0, sin(a) * 0.9), o + Vector3(0, 1.5, 0), 0.07, 0.07, "legno", Citta.TRAVE, 7)
	var su := Vector3(-0.34, 0.62, -0.7).normalized()
	var m := o + Vector3(0, 1.65, 0)
	var coperto: bool = ora == LUCE and not Gioco.vale("ch_telo3")
	var ottone := Color("e0a840")
	c.tratto(m - su * 1.3, m + su * 0.4, 0.2, 0.26, "metallo", ottone, 14)
	c.tratto(m + su * 0.4, m + su * 2.1, 0.3, 0.36, "metallo", ottone.lightened(0.12), 14)
	c.tratto(m + su * 2.1, m + su * 2.24, 0.42, 0.42, "metallo", Color("8a5a2a"), 14)
	c.sfera(0.2, "metallo", Color("8a5a2a"), Arredi.T(m), 10)
	if coperto:
		c.tratto(m + su * 0.2, m + su * 2.3, 0.44, 0.5, "tela", Color("1a1a26"), 12)
		for i in 6:
			var a := i * TAU / 6
			c.scatola(Vector3(0.3, 1.0, 0.04), "tela", Color("22222f"), Arredi.T(m + su * 1.3 + Vector3(cos(a) * 0.4, -0.7, sin(a) * 0.4), Vector3(0, -a + PI / 2, 0)))
	c.blocca_tondo(Vector2(o.x, o.z), 0.9)
	# il tavolo, con le matite e la tazza che copre sempre lo stesso angolo
	var t := Vector3(20.0, ALTO, 3.4)
	c.scatola(Vector3(1.6, 0.1, 1.0), "assi", Arredi.LEGNO, Arredi.T(t + Vector3(0, 0.85, 0)))
	for s: float in [-0.7, 0.7]:
		c.scatola(Vector3(0.1, 0.85, 0.8), "legno", Citta.TRAVE, Arredi.T(t + Vector3(s, 0.42, 0)))
	c.scatola(Vector3(0.8, 0.03, 0.6), "tela", Color("1e2348"), Arredi.T(t + Vector3(-0.1, 0.92, 0), Vector3(0, 0.1, 0)))
	c.cilindro(0.1, 0.09, 0.18, "intonaco", Color("e8f0f0"), Arredi.T(t + Vector3(-0.42, 1.0, 0.2)), 10)
	c.blocca(Vector2(t.x, t.z), Vector2(0.9, 0.6))
	Arredi.globo(c, 12.6, 5.8, ALTO)
	Arredi.globo(c, 20.6, 5.8, ALTO, false)

func _comuni() -> void:
	punto(Vector2(-13.0, 3.0), 2.0, "Scendi", recita.bind("ch_uscita"), "", 1.4)
	seguaci(["lina", "ulisse", "rocco"] + (["iride"] if ora != LUCE else []) + (["sandro"] if Gioco.vale("sandro") and ora == LUCE or Gioco.vale("sandro_dentro") and ora != LUCE else []) + (["latta"] if ora == NOTTE and Gioco.vale("nl_latta") else []))

func _gente() -> void:
	var fatto := Gioco.vale("ch_stella")
	persona("lucetta", Vector2(2.6, 4.2), recita.bind("ch_lucetta"), "sx")
	if fatto:
		persona("cerino", Vector2(-2.7, -4.4), func() -> void: pass, "giu", "", "mai")
	else:
		persona("cerino", Vector2(3.7, 3.7), func() -> void: pass, "sx", "", "mai")
	persona("onorina", Vector2(-5.6, -1.6), recita.bind("ch_onorina"), "giu")
	persona("ettore", Vector2(2.4, -2.4), recita.bind("ch_ettore"), "giu")
	persona("astolfo", Vector2(16.0, 1.0), recita.bind("ch_astolfo"), "dx")
	for q: Array in [["cittadino", -9.4, 1.4, "dx"], ["cittadina", 5.6, 0.4, "sx"]]:
		metti(q[0], Vector2(q[1], q[2]), q[3])
		c.blocca_tondo(Vector2(q[1], q[2]), 0.38)
	punto(Vector2(0.4, -4.4), 1.5, "Guarda", recita.bind("ch_faro"), "", 1.6)
	punto(Vector2(13.4, -1.4), 1.6, "Guarda", recita.bind("ch_cieli"), "", 2.2)
	punto(Vector2(-0.6, 3.4), 1.7, "Guarda", recita.bind("ch_pozzo"), "!ch_stella", 1.4)
	punto(Vector2(-0.6, 3.4), 1.7, "In su", recita.bind("ch_su"), "ch_stella", 1.4)
	_comuni()
	Arredi.polvere(self, Vector3(18, 4, 7), Vector3(2, 4, 2), Color(1, 0.94, 0.74, 0.7), 50, 0.05)
	Suoni.musica("lanterna")
	if not Gioco.vale("ch_visto"):
		cartello("La Chiocciola", "L'ultimo giro della spirale")
		Gioco.dopo = "ch_inizio"

func _piede() -> void:
	persona("lucetta", Vector2(2.6, 4.2), recita.bind("chp_lucetta"), "sx")
	persona("cerino", Vector2(3.7, 3.7), func() -> void: pass, "sx", "", "mai")
	persona("onorina", Vector2(-5.6, -1.6), recita.bind("chp_onorina"), "giu")
	persona("ettore", Vector2(2.4, -2.4), recita.bind("chp_ettore"), "giu")
	persona("astolfo", Vector2(18.8, 3.6), recita.bind("chp_astolfo"), "dx")
	for q: Array in [["cittadino", -7.4, -1.0, "dx"], ["lampista", -6.9, -0.2, "dx"]]:
		metti(q[0], Vector2(q[1], q[2]), q[3])
		c.blocca_tondo(Vector2(q[1], q[2]), 0.38)
	_comuni()
	Suoni.musica("lanterna")
	if not Gioco.vale("chp_visto"):
		cartello("La Chiocciola", "L'ultimo giro della spirale")
		Gioco.dopo = "chp_inizio"

func _notte() -> void:
	persona("ettore", Vector2(-3.2, 0.6), recita.bind("chn_ettore"), "dx")
	var vivo := Costruttore.new()   # la lanterna della ronda
	vivo.alone(Vector3(0.4, 0.9, 0.4), 3.0, Color(1.0, 0.75, 0.4, 0.8))
	vivo.luce(Vector3(0.4, 1.4, 0.9), Color("ffc070"), 2.8, 8.0)
	vivo.posa(gente.ettore.fig)
	dorme(persona("lucetta", Vector2(1.5, 2.6), recita.bind("chn_bambini"), "dx", "Guarda"), 1.7)
	dorme(persona("cerino", Vector2(1.4, 1.5), func() -> void: pass, "dx", "", "mai"), 1.6)
	dorme(persona("onorina", Vector2(-5.6, -1.6), recita.bind("chn_onorina"), "giu", "Guarda"))
	var a := persona("astolfo", Vector2(16.4, 1.4), recita.bind("chn_astolfo"), "dx", "Guarda")
	if not Gioco.vale("chn_cielo"):
		dorme(a)
	_firmamento()
	c.zona = 50   # le finestre sono chiuse, ma nel pozzo ce ne sono sette
	for i in 7:
		c.sfera(0.035, "biolume", Color("f0f4ff"), Arredi.T(Vector3(CENTRO.x + cos(i * 2.4) * (0.15 + i * 0.08), 0.5, CENTRO.y + sin(i * 2.4) * (0.15 + i * 0.08))), 6)
	_comuni()
	Suoni.musica("citta_buia")
	if not Gioco.vale("chn_visto"):
		cartello("La Chiocciola", "Notte")
		Gioco.dopo = "chn_inizio"

## Tutte le stelle che il professore aveva dimenticato, con la scia chiara in mezzo.
func _firmamento() -> void:
	var d := Costruttore.new()
	var g := RandomNumberGenerator.new()
	g.seed = 21
	for i in 420:
		var x := g.randf_range(-62.0, 86.0)
		var y := g.randf_range(12.0, 58.0)
		if i % 3 == 0:   # la via lattea: si raccolgono lungo un arco
			y = 26.0 + sin((x + 40.0) * 0.03) * 16.0 + g.randfn(0.0, 3.0)
		var r := 0.06 + pow(g.randf(), 3.0) * 0.2
		d.sfera(r, "lume", [Color("ffffff"), Color("dfe8ff"), Color("fff0d0")][i % 3], Arredi.T(Vector3(x, y, -66.0)), 5)
		if r > 0.17:
			d.alone(Vector3(x, y, -65.0), 2.6, Color(0.7, 0.8, 1.0, 0.8))
	for i in 26:
		var x := -60.0 + i * 5.8
		d.alone(Vector3(x, 26.0 + sin((x + 40.0) * 0.03) * 16.0, -67.0), 17.0, Color(0.42, 0.46, 0.85, 0.1))
	d.posa(self, false)

# --- regia ---------------------------------------------------------------------

func tende_su() -> void:
	dialogo.nascondi()
	cam_fissa = Vector2(0.8, 0.0)
	_telo.visible = true
	_telo.scale.y = 0.05
	_telo.position.y = 8.0 * 0.95
	var w := create_tween().set_parallel()
	w.tween_property(_telo, "scale:y", 1.0, 1.6).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	w.tween_property(_telo, "position:y", 0.0, 1.6).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	Suoni.fx("tira", 0.7)
	await w.finished
	_ombra.visible = true
	await get_tree().create_timer(0.6).timeout
	cam_fissa = null

func stella() -> void:
	dialogo.nascondi()
	cam_fissa = Vector2(0.0, -0.4)
	_telo.queue_free()
	_telo = _tenda(true)
	_ombra.visible = true
	if _falene:
		_falene.visible = false
	_stella.visible = true
	_cielo.visible = true
	_stella.scale = Vector3.ONE * 0.01
	guarda_su()
	var w := create_tween()
	w.tween_property(_stella, "scale", Vector3.ONE, 1.8).set_trans(Tween.TRANS_SINE)
	Suoni.fx("luce", 1.6)
	await w.finished

func sveglia() -> void:
	for z in gente.astolfo.fig.get_children():
		if z is Label3D:
			z.queue_free()

func guarda_su() -> void:
	dialogo.nascondi()
	_dritto = cam_pitch
	var w := create_tween()
	w.tween_property(self, "cam_pitch", cam_pitch - (20.0 if ora == NOTTE else 14.0), 1.4).set_trans(Tween.TRANS_SINE)
	await w.finished

func guarda_giu() -> void:
	var w := create_tween()
	w.tween_property(self, "cam_pitch", _dritto, 1.0).set_trans(Tween.TRANS_SINE)
	cam_fissa = null
	await w.finished

func _process(dt: float) -> void:
	super(dt)
	_t += dt
	if _falene:
		_falene.rotation.y += dt * 0.9
		_falene.position.y = LAMPADA.y + sin(_t * 2.0) * 0.4
	if _stella and _stella.visible and _stella.scale.x > 0.9:
		_stella.scale = Vector3.ONE * (1.0 + sin(_t * 7.0) * 0.12 + sin(_t * 11.3) * 0.1)
