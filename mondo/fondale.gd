extends Luogo
## Il fondale durante la bassa marea: relitti, pozze, coralli. Porta alla boa campanara.

const POZZE := [Vector4(-19, 5.6, 3.2, 1.3), Vector4(-9.5, -2.8, 4.0, 1.4), Vector4(2.5, 1.0, 2.6, 9.0), Vector4(12, 5.4, 3.0, 1.2), Vector4(18, -3.0, 4.2, 1.3), Vector4(28, 5.2, 3.0, 1.2)]
const PONTE := Vector2(2.5, 1.4)
var _n := FastNoiseLite.new()
var zattera: Node3D
var tratto_ponte: Dictionary
var fune: MeshInstance3D

func _init() -> void:
	_n.seed = 33
	_n.frequency = 0.02

func quota(x: float, z: float) -> float:
	var h := 0.24 + _n.get_noise_2d(x * 5.0, z * 5.0) * 0.2 + _n.get_noise_2d(x * 22.0, z * 22.0) * 0.04
	for p: Vector4 in POZZE:
		var d := Vector2((x - p.x) / p.z, (z - p.y) / p.w).length() + _n.get_noise_2d(x * 30.0, z * 30.0) * 0.22
		h -= smoothstep(1.12, 0.5, d) * 0.8
	h += smoothstep(-5.6, -11.0, z + _n.get_noise_2d(x * 7.0, 9.0) * 3.0) * 3.4
	h -= smoothstep(-13.0, -24.0, z) * 5.0
	h -= smoothstep(9.0, 14.0, z) * 2.4
	return h

func colore_suolo(x: float, z: float, y: float) -> Color:
	var k := _n.get_noise_2d(x * 9.0 + 50.0, z * 9.0) * 0.5 + 0.5
	var a := Color("8c7f8a").lerp(Color("c2ab98"), k)
	a = a.lerp(Color("5f8076"), smoothstep(0.62, 0.8, _n.get_noise_2d(x * 14.0, z * 14.0 + 80.0) * 0.5 + 0.5) * 0.6)
	a = Color("4a4a60").lerp(a, smoothstep(-0.1, 0.22, y))
	return a.lerp(Color("6d6478"), smoothstep(0.8, 2.0, y))

func costruisci() -> void:
	limiti = Rect2(-27, -4.6, 62.5, 12.4)
	limiti_cam = Rect2(-21, -0.4, 50, 5.6)
	if pos == Vector2.ZERO:
		pos = Vector2(-24.5, 2.2)
	ambiente({"alto": Color("20265a"), "mezzo": Color("7c4a7c"), "basso": Color("f0916a"), "sole_col": Color("ffc890"), "sole": Vector3(0.5, 0.05, -1), "stelle": 0.5, "ambiente": Color("bcaad6"), "forza_ambiente": 0.95, "nebbia": Color("8a5f86"), "luce": Color("ffb08a"), "forza": 2.0, "angolo": Vector3(-38, 48, 0), "da": 20.0, "a": 80.0, "densita": 0.8})
	Costruttore.distesa(self, Costruttore.assi(-32, 40, 0.42, 200), Costruttore.assi(-16, 12, 0.42, 200), quota, colore_suolo, "sabbia", 7)
	var a := Costruttore.acqua(self, Costruttore.assi(-32, 40, 0.6, 200), Costruttore.assi(-16, 12, 0.6, 200), quota, 4)
	a.set_shader_parameter("cielo", Color("e08a86"))
	a.set_shader_parameter("basso", Color("2f8a92"))
	a.set_shader_parameter("fondo", Color("142c50"))
	for i in 6:
		c.scatola(Vector3(1.0, 0.2, 2.4), "pietra", Arredi.PIETRA, Arredi.T(Vector3(-27.6 + i * 0.5, 1.2 - i * 0.18, 1.4)))
	_relitto(-13.5, -4.6)
	_relitto_grande(22.0, -8.6)
	var g := RandomNumberGenerator.new()
	g.seed = 21
	var zone := func(x: float) -> void: c.zona = 100 + int((x + 40.0) / 13.0)
	for i in 26:
		var x := g.randf_range(-29, 38)
		var z := g.randf_range(-11, -5.4) if i % 3 else g.randf_range(8.2, 10.5)
		zone.call(x)
		var r := g.randf_range(0.7, 2.2) if z < 0 else g.randf_range(0.3, 0.7)
		c.roccia(Vector3(x, quota(x, z) + r * 0.2, z), r, Color("7d7488").lightened(g.randf() * 0.15), i, 0.9)
		c.blocca_tondo(Vector2(x, z), r * 0.9)
	var tinte := [Color("ef7f78"), Color("d65f96"), Color("f0a95e"), Color("7fd6c8"), Color("9f7fe0")]
	for i in 30:
		var x := g.randf_range(-28, 36)
		var z := g.randf_range(-5.2, -3.4) if i % 2 else g.randf_range(6.6, 9.2)
		if absf(x - PONTE.x) < 3.5:
			continue
		zone.call(x)
		var acceso := i % 5 >= 3
		Arredi.corallo(c, x, z, quota(x, z), g.randf_range(0.6, 1.25), tinte[i % 5], i, acceso)
		if acceso:
			c.alone(Vector3(x, quota(x, z) + 0.8, z + 0.3), 3.0, Color(tinte[i % 5], 0.3))
			if i % 10 >= 8:
				c.luce(Vector3(x, 1.2, z + 0.5), tinte[i % 5], 1.6, 5.0)
	for i in 34:
		var x := g.randf_range(-28, 36)
		var z := g.randf_range(-6, 10)
		if absf(z - 2.0) < 1.6:
			continue
		zone.call(x)
		Arredi.alga(c, x, z, quota(x, z), g.randf_range(0.6, 1.5), Color("6fae72") if i % 3 else Color("b0688a"), i)
	for i in 60:
		var x := g.randf_range(-29, 38)
		var z := g.randf_range(-5, 9)
		zone.call(x)
		var r := 0.08 + g.randf() * 0.2
		c.roccia(Vector3(x, quota(x, z), z), r, Color("f0dccb") if i % 3 == 0 else Color("857c90"), i)
	c.zona = 200
	for q: Array in [[-21.0, 3.6], [-6.5, 4.4], [8.5, -1.6], [24.0, 3.8], [32.0, -1.0]]:
		_paletto(q[0], q[1])
	_ponte()
	punto(Vector2(-13.5, -2.6), 2.2, "Leggi", recita.bind("nome_sullo_scafo"), "!scafo", 1.6)
	c.zona = 201
	_scrigno()
	_boa()
	Arredi.polvere(self, Vector3(30, 2, 6), Vector3(4, 2, 2), Color(0.6, 1.0, 0.92, 0.7), 70, 0.06)
	for id in ["lina", "ulisse"]:
		compagni.append(metti(id, pos + Vector2(-0.7 - compagni.size() * 0.7, 0.2)))
	Suoni.musica("fondale")
	if not Gioco.vale("fondale"):
		Gioco.segna("fondale")
		cartello("Il fondale", "Un'ora prima che torni l'acqua")
		_apertura.call_deferred()
	elif Gioco.vale("perso"):
		Gioco.segni.erase("perso")
		_dopo_sconfitta.call_deferred()

func _apertura() -> void:
	occupato = true
	await get_tree().create_timer(2.2).timeout
	await recita("fondale_inizio")

func _dopo_sconfitta() -> void:
	occupato = true
	await get_tree().create_timer(1.2).timeout
	await recita("sconfitta")

func _paletto(x: float, z: float) -> void:
	var y := quota(x, z)
	c.cilindro(0.06, 0.09, 1.7, "legno", Arredi.TRAVE, Arredi.T(Vector3(x, y + 0.8, z), Vector3(0.05, 0, 0.06)), 6)
	Arredi.lanterna(c, Vector3(x, y + 1.75, z))
	c.luce(Vector3(x, y + 1.8, z + 0.3), Color("ffb25a"), 2.2, 6.0)
	c.blocca_tondo(Vector2(x, z), 0.12)

func _relitto(x: float, z: float) -> void:
	c.zona = 210
	var y := quota(x, z)
	for i in 8:
		var k := x - 4.2 + i * 1.2
		var h := 2.6 - absf(i - 3.5) * 0.32
		for s: float in [-1.0, 1.0]:
			var a := Vector3(k, y - 0.2, z + s * 0.4)
			var b := Vector3(k + 0.08, y + h * 0.5, z + s * 1.35)
			var d := Vector3(k + 0.16, y + h * (0.75 if (i * 3 + int(s)) % 4 == 0 else 1.0), z + s * 1.2)
			c.tratto(a, b, 0.13, 0.12, "legno", Color("7a5a48"), 6)
			c.tratto(b, d, 0.12, 0.07, "legno", Color("7a5a48"), 6)
	c.scatola(Vector3(10.4, 0.3, 0.35), "legno", Color("6a4d40"), Arredi.T(Vector3(x, y + 0.05, z)))
	c.scatola(Vector3(5.6, 0.9, 0.1), "assi", Color("9a6a58"), Arredi.T(Vector3(x + 0.6, y + 0.95, z + 1.32), Vector3(-0.1, 0, 0.03)))
	c.scatola(Vector3(3.0, 0.4, 0.08), "tela", Color("d8c8a8"), Arredi.T(Vector3(x + 0.4, y + 1.05, z + 1.4), Vector3(-0.1, 0, 0.03)))
	c.blocca(Vector2(x, z), Vector2(5.2, 1.4))

func _relitto_grande(x: float, z: float) -> void:
	c.zona = 211
	c.scafo(17.0, 6.5, 5.0, -1.0, Color("7a5560"), Arredi.T(Vector3(x, 5.4, z - 1.0), Vector3(0.35, -0.12, 0.12)))
	c.cilindro(0.2, 0.32, 9.0, "legno", Arredi.TRAVE, Arredi.T(Vector3(x - 1.0, 8.6, z - 1.5), Vector3(0.1, 0, 0.35)), 8)
	c.scatola(Vector3(6.0, 0.22, 0.22), "legno", Arredi.TRAVE, Arredi.T(Vector3(x - 2.4, 11.0, z - 1.4), Vector3(0.1, 0, 0.35)))
	c.scatola(Vector3(3.4, 2.6, 0.05), "tela", Color("b8a49a"), Arredi.T(Vector3(x - 1.4, 9.4, z - 1.3), Vector3(0.15, 0, 0.3)))
	c.blocca(Vector2(x, z), Vector2(8.0, 3.2))

func _ponte() -> void:
	zattera = Node3D.new()
	var k := Costruttore.new()
	for i in 7:
		k.scatola(Vector3(0.6, 0.16, 2.0 - absf(i - 3) * 0.12), "assi", Color("a5705a").darkened(fposmod(i * 0.31, 0.2)), Arredi.T(Vector3(-1.95 + i * 0.65, 0, 0), Vector3(0, fposmod(i * 0.7, 0.1) - 0.05, 0)))
	for s: float in [-0.7, 0.7]:
		k.scatola(Vector3(4.6, 0.14, 0.2), "legno", Arredi.TRAVE, Arredi.T(Vector3(0, -0.14, s)))
	k.anello(0.12, 0.2, "metallo", Color("e6bd62"), Arredi.T(Vector3(-1.9, 0.16, 0), Vector3(PI / 2, 0, 0)))
	k.posa(zattera)
	add_child(zattera)
	tratto_ponte = {"r": Rect2(PONTE.x - 2.9, PONTE.y - 0.85, 5.8, 1.7), "y": 0.16}
	if Gioco.vale("ponte"):
		zattera.position = Vector3(PONTE.x, 0.08, PONTE.y)
		passerelle.append(tratto_ponte)
	else:
		zattera.position = Vector3(PONTE.x + 0.8, 0.0, PONTE.y + 4.0)
		zattera.rotation.y = 0.7
		punto(Vector2(PONTE.x - 3.1, PONTE.y), 2.4, "Arpione", _tira, "!ponte", 1.0)

func _tira() -> void:
	await recita("relitto")
	occupato = true
	nora.guarda(Vector2(1, 0.4))
	nora.suona("colpo", true, "fermo")
	Suoni.fx("arpione")
	fune = MeshInstance3D.new()
	var m := StandardMaterial3D.new()
	m.albedo_color = Color("e6d3a2")
	fune.material_override = m
	add_child(fune)
	var w := create_tween()
	w.tween_interval(0.35)
	w.tween_callback(func() -> void: Suoni.fx("tira"))
	w.tween_property(zattera, "position", Vector3(PONTE.x, 0.08, PONTE.y), 1.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
	w.parallel().tween_property(zattera, "rotation:y", 0.0, 1.5).set_trans(Tween.TRANS_SINE)
	while w.is_running():
		_tendi(nora.position + Vector3(0.4, 1.0, 0.1), zattera.to_global(Vector3(-1.9, 0.2, 0)))
		await get_tree().process_frame
	fune.queue_free()
	Suoni.fx("tonfo")
	passerelle.append(tratto_ponte)
	Gioco.segna("ponte")
	Gioco.punto = pos
	Gioco.salva()
	await recita("relitto_fatto")

func _tendi(a: Vector3, b: Vector3) -> void:
	var k := CylinderMesh.new()
	k.top_radius = 0.025
	k.bottom_radius = 0.025
	k.height = a.distance_to(b)
	k.radial_segments = 5
	fune.mesh = k
	fune.transform = Transform3D(Basis(Quaternion(Vector3.UP, (b - a).normalized())), (a + b) * 0.5)

func _scrigno() -> void:
	var p := Vector2(15.0, -4.0)
	var y := quota(p.x, p.y)
	c.scatola(Vector3(0.9, 0.5, 0.6), "assi", Color("8f5f46"), Arredi.T(Vector3(p.x, y + 0.25, p.y), Vector3(0, 0.25, 0.08)))
	for s: float in [-0.3, 0.3]:
		c.scatola(Vector3(0.08, 0.54, 0.64), "metallo", Color("d8ac55"), Arredi.T(Vector3(p.x, y + 0.25, p.y), Vector3(0, 0.25, 0.08)) * Arredi.T(Vector3(s, 0, 0)))
	c.alone(Vector3(p.x, y + 0.6, p.y + 0.3), 1.8, Color(1, 0.8, 0.45, 0.35))
	c.blocca_tondo(p, 0.5)
	punto(p, 1.9, "Apri", _apri, "!scrigno", 1.1)

func _apri() -> void:
	Suoni.fx("tonfo")
	await recita("scrigno")

func _boa() -> void:
	# il telaio vuoto della boa: la campana se l'è presa qualcuno
	var p := Vector3(35.4, 0.1, -1.6)
	for i in 4:
		var a := i * PI / 2 + PI / 4
		c.tratto(p + Vector3(cos(a) * 1.3, 0, sin(a) * 1.3), p + Vector3(cos(a) * 0.35, 3.6, sin(a) * 0.35), 0.1, 0.08, "metallo", Color("b0584a"))
	c.cilindro(1.6, 1.4, 0.5, "metallo", Color("b0584a"), Arredi.T(p + Vector3(0, 0.1, 0)), 14)
	c.cilindro(0.4, 0.5, 0.15, "metallo", Arredi.FERRO, Arredi.T(p + Vector3(0, 3.65, 0)), 10)
	c.tratto(p + Vector3(0, 3.6, 0), p + Vector3(0.1, 2.7, 0), 0.03, 0.03, "tela", Arredi.CORDA)
	c.blocca_tondo(Vector2(p.x, p.z), 1.7)
	c.luce(p + Vector3(-1.5, 2.5, 2.0), Color("a890ff"), 1.6, 7.0)
	punto(Vector2(33.6, 1.6), 2.6, "Avvicinati", _scontro, "!campana", 1.6)

func _scontro() -> void:
	await recita("campana_trovata")
	occupato = true
	Gioco.punto = Vector2(30.5, 2.0)
	Gioco.salva()
	Gioco.scontro = "campana"
	Gioco.vai("battaglia")

func _process(dt: float) -> void:
	super(dt)
	if zattera and not Gioco.vale("ponte"):
		zattera.position.y = sin(Time.get_ticks_msec() * 0.0016) * 0.05
