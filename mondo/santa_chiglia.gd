extends Luogo
## Santa Chiglia: un villaggio di navi capovolte sulla spiaggia della Marea Lunga.

const POZZE := [Vector4(-3.6, 6.8, 2.9, 1.5), Vector4(5.6, 7.6, 3.6, 1.2), Vector4(-6.6, 3.9, 1.6, 0.9), Vector4(1.2, -0.75, 6.0, 1.25), Vector4(-12.6, 7.0, 2.2, 1.1), Vector4(13.4, 0.9, 1.8, 0.9)]
var notte := false
var fascio: Node3D
var berretto: Node3D
var _n := FastNoiseLite.new()

func quota(x: float, z: float) -> float:
	var h := 0.2 + _n.get_noise_2d(x * 6.0, z * 6.0) * 0.14 + _n.get_noise_2d(x * 22.0, z * 22.0) * 0.035
	for p: Vector4 in POZZE:
		var d := Vector2((x - p.x) / p.z, (z - p.y) / p.w).length() + _n.get_noise_2d(x * 30.0, z * 30.0) * 0.25
		h -= smoothstep(1.15, 0.5, d) * 0.62
	h -= smoothstep(-11.0, -19.0, z + _n.get_noise_2d(x * 9.0, 3.0) * 4.0) * 3.0
	h -= smoothstep(10.2, 15.0, z + _n.get_noise_2d(x * 9.0, 40.0) * 2.0) * 2.6
	h += smoothstep(17.0, 24.0, absf(x)) * 1.4 * smoothstep(-16.0, -8.0, z) * smoothstep(12.0, 6.0, z)
	return h

func colore_suolo(x: float, z: float, y: float) -> Color:
	var asciutta := Color("f3d8a8")
	var c1 := Color("a07c64").lerp(asciutta, smoothstep(-0.05, 0.24, y))
	var via := smoothstep(1.7, 0.6, absf(z - 2.1 + sin(x * 0.4) * 0.5)) * smoothstep(15.0, 12.0, absf(x))
	c1 = c1.lerp(Color("f1dcb4"), via * 0.55 * smoothstep(0.0, 0.2, y))
	return c1.darkened(clampf(-y * 0.25, 0.0, 0.5))

func _init() -> void:
	_n.seed = 12
	_n.frequency = 0.02

func costruisci() -> void:
	notte = Gioco.vale("campana")
	limiti = Rect2(-15.4, -4.5, 31.4, 14.2)
	limiti_cam = Rect2(-9.5, -0.6, 19.0, 6.6)
	if pos == Vector2.ZERO:
		pos = Vector2(-10.6, 4.6)
	if notte:
		ambiente({"alto": Color("0b1030"), "mezzo": Color("1c2a5a"), "basso": Color("3a4f86"), "sole_col": Color("b8c8ff"), "sole": Vector3(-0.35, 0.34, -1), "stelle": 1.1, "ambiente": Color("7d8fd8"), "forza_ambiente": 0.55, "nebbia": Color("26356a"), "luce": Color("9db4ff"), "forza": 0.55, "angolo": Vector3(-44, -32, 0)})
	else:
		ambiente({"alto": Color("39417e"), "mezzo": Color("d9695c"), "basso": Color("ffc670"), "sole_col": Color("ffe3a0"), "sole": Vector3(-0.42, 0.1, -1), "stelle": 0.12, "ambiente": Color("d8b0b4"), "forza_ambiente": 0.95, "nebbia": Color("e39a72"), "luce": Color("ffbe82"), "forza": 2.1, "angolo": Vector3(-36, -58, 0)})
	var xs := Costruttore.assi(-20, 20, 0.36, 260)
	var zs := Costruttore.assi(-15, 13, 0.36, 260)
	Costruttore.distesa(self, xs, zs, quota, colore_suolo, "sabbia", 6)
	var a := Costruttore.acqua(self, Costruttore.assi(-20, 20, 0.5, 260), Costruttore.assi(-15, 13, 0.5, 260), quota, 3)
	if notte:
		a.set_shader_parameter("cielo", Color("4a62b0"))
		a.set_shader_parameter("basso", Color("1d4a6a"))
		a.set_shader_parameter("fondo", Color("0c1c3c"))
		a.set_shader_parameter("schiuma", Color("a8bce8"))
	else:
		a.set_shader_parameter("cielo", Color("ff9d68"))
	Arredi.casa(c, -7.6, -3.6, 0.1, Arredi.BLU, 8.0, 4.8, 2.5, 1.95, 0.16)
	Arredi.casa(c, 2.2, -5.6, 0.1, Arredi.ROSSO, 9.4, 5.2, 3.0, 2.4, 0.0)
	Arredi.casa(c, 11.2, -3.2, 0.1, Arredi.VERDE, 7.4, 4.6, 2.4, 1.95, -0.3)
	Arredi.casa(c, -14.2, 1.6, 0.1, Arredi.OCRA, 6.8, 4.4, 2.3, 1.9, 0.75)
	Arredi.casa(c, -3.6, -12.4, 0.0, Arredi.VERDE, 7.4, 4.6, 2.4, 1.95, 0.1, false)
	Arredi.casa(c, 9.6, -12.0, 0.0, Arredi.OCRA, 7.4, 4.6, 2.4, 1.95, -0.2, false)
	c.zona += 1
	Arredi.barca(c, 10.4, 6.2, 0.1, 0.3)
	Arredi.bancarella(c, 4.6, -1.9 + 0.0, 0.15)
	passerelle.append(Arredi.passerella(c, Vector2(-5.0, -0.7), Vector2(3.0, -0.7), 0.36))
	c.zona += 1
	passerelle.append(Arredi.passerella(c, Vector2(0.0, 0.2), Vector2(0.0, 9.0), 0.34, 1.6))
	Arredi.lampione(c, -2.4, 1.6, 0.15)
	Arredi.lampione(c, 6.6, 2.6, 0.15)
	Arredi.lampione(c, -9.2, 6.6, 0.1)
	Arredi.lampione(c, 14.2, 3.4, 0.1)
	for p: Vector2 in [Vector2(-5.4, -1.6), Vector2(7.4, -1.2), Vector2(-11.0, 2.6)]:
		c.cilindro(0.09, 0.14, 4.7, "legno", Arredi.TRAVE, Arredi.T(Vector3(p.x, 2.3, p.y)), 8)
		c.blocca_tondo(p, 0.15)
	Arredi.festone(c, Vector3(-5.4, 4.5, -1.6), Vector3(7.4, 4.5, -1.2), 20, 0.9)
	Arredi.festone(c, Vector3(-5.4, 4.5, -1.6), Vector3(-11.0, 4.4, 2.6), 12, 0.7)
	c.luce(Vector3(1.0, 3.2, -0.6), Color("ffbe70"), 1.4, 6.5)
	for q: Array in [[-4.3, -1.7], [8.0, -1.0], [8.7, -0.7], [-11.6, 5.2]]:
		Arredi.barile(c, q[0], q[1], 0.12)
	Arredi.cassa(c, 13.2, 1.9 + 0.6, 0.1, 0.9, 0.3)
	Arredi.cassa(c, 12.6, -0.2, 0.1, 0.8, -0.2)
	Arredi.cassa(c, -12.6, 4.6, 0.1, 0.7, 0.5)
	_tavola_di_zita()
	_molo()
	c.zona += 1
	for q: Array in [[15.9, 9.0, 1.2], [-14.8, 8.2, 1.2], [3.6, 9.6, 0.8], [-6.9, 9.3, 0.8], [15.4, 1.0, 1.2], [6.9, -8.4, 1.0], [-1.5, 8.9, 0.6]]:
		Arredi.corallo(c, q[0], q[1], quota(q[0], q[1]), q[2], Color("ea7f6c") if int(q[0]) % 2 else Color("d0668a"), int(q[0] * 3))
	var g := RandomNumberGenerator.new()
	g.seed = 3
	for i in 60:
		var p := Vector2(g.randf_range(-19, 19), g.randf_range(-8, 11))
		if absf(p.x) < 1.6 and p.y > -1 and p.y < 9.5 or absf(p.y - 2.1) < 1.2:
			continue
		var r := 0.1 + g.randf() * g.randf() * 0.5
		c.roccia(Vector3(p.x, quota(p.x, p.y) + r * 0.1, p.y), r, Color("9a93a0") if i % 4 else Color("f2dcc6"), i)
		if r > 0.32:
			c.blocca_tondo(p, r)
	for i in 14:
		var p := Vector2(g.randf_range(-16, 16), g.randf_range(6, 11))
		if quota(p.x, p.y) < 0.02:
			Arredi.alga(c, p.x, p.y, quota(p.x, p.y), 0.7, Color("7fae5e"), i)
	Arredi.faro(c, Vector3(17, -1.0, -46))
	fascio = Arredi.fascio(self, Vector3(17, 10.7, -46))
	Arredi.polvere(self, Vector3(14, 2, 7), Vector3(0, 2, 2), Color(1, 0.86, 0.6, 0.6) if not notte else Color(0.75, 0.9, 1, 0.5), 45)
	_gente()
	Suoni.musica("notte" if notte else "villaggio")
	if not Gioco.vale("arrivo"):
		Gioco.segna("arrivo")
		cartello("Santa Chiglia", "Ora della bassa marea")

func _tavola_di_zita() -> void:
	var p := Vector3(-9.6, 0.15, -0.2)
	c.cilindro(0.75, 0.75, 0.08, "legno", Arredi.LEGNO, Arredi.T(p + Vector3(0, 0.78, 0)), 14)
	c.cilindro(0.1, 0.2, 0.78, "legno", Arredi.TRAVE, Arredi.T(p + Vector3(0, 0.39, 0)), 8)
	for s: float in [-1.0, 1.0]:
		c.cilindro(0.2, 0.16, 0.03, "intonaco", Color("f6f2e8"), Arredi.T(p + Vector3(s * 0.38, 0.84, 0.05)), 12)
		c.cilindro(0.06, 0.05, 0.14, "intonaco", Color("bfe0e4"), Arredi.T(p + Vector3(s * 0.24, 0.89, -0.3)), 8)
		c.scatola(Vector3(0.5, 0.08, 0.5), "legno", Arredi.LEGNO, Arredi.T(p + Vector3(s * 1.25, 0.5, 0)))
		c.scatola(Vector3(0.07, 0.75, 0.5), "legno", Arredi.TRAVE, Arredi.T(p + Vector3(s * 1.48, 0.85, 0)))
		for q: float in [-0.2, 0.2]:
			c.scatola(Vector3(0.06, 0.5, 0.06), "legno", Arredi.TRAVE, Arredi.T(p + Vector3(s * 1.25, 0.25, q)))
	c.cilindro(0.035, 0.04, 0.18, "intonaco", Color("f6f2e8"), Arredi.T(p + Vector3(0, 0.9, 0)), 6)
	c.sfera(0.045, "lume", Arredi.LUME, Arredi.T(p + Vector3(0, 1.03, 0)), 6)
	c.blocca(Vector2(p.x, p.z), Vector2(1.45, 0.6))

func _molo() -> void:
	# la scala che scende al fondale
	c.zona += 1
	for i in 7:
		c.scatola(Vector3(1.0, 0.2, 2.4), "pietra", Arredi.PIETRA, Arredi.T(Vector3(16.0 + i * 0.75, 0.16 - i * 0.12, 5.2 - 2.0)))
	for s: float in [-1.35, 1.35]:
		c.cilindro(0.12, 0.16, 2.4, "legno", Arredi.TRAVE, Arredi.T(Vector3(15.6, 1.1, 3.2 + s)), 8)
	c.scatola(Vector3(0.16, 0.5, 2.9), "assi", Color("d8b070"), Arredi.T(Vector3(15.6, 2.35, 3.2)))
	Arredi.festone(c, Vector3(15.6, 2.2, 1.85), Vector3(15.6, 2.2, 4.55), 6, 0.25, false)

func _gente() -> void:
	if notte:
		persona("orso", Vector2(-1.7, 3.4), recita.bind("festa_orso"), "dx")
		persona("mirta", Vector2(2.6, 4.5), recita.bind("festa_mirta"), "sx")
		persona("tino", Vector2(-0.9, 5.2), recita.bind("festa_tino"), "dx")
		persona("zita", Vector2(-9.6, 1.0), recita.bind("festa_zita"), "giu")
		persona("lina", Vector2(2.4, 2.4), recita.bind("festa_lina"), "sx")
		persona("ulisse", Vector2(4.2, 3.0), recita.bind("festa_ulisse"), "sx")
		_baccala(Vector2(-2.9, 4.6))
		return
	persona("orso", Vector2(3.0, -2.1), func() -> void: await recita("orso_dopo" if Gioco.vale("reso") else "orso"), "giu")
	persona("mirta", Vector2(7.4, 4.5), recita.bind("mirta"), "sx")
	persona("tino", Vector2(-5.4, 5.6), func() -> void: await recita("tino_dopo" if Gioco.vale("reso") else "tino"), "dx")
	persona("zita", Vector2(-9.6, 1.0), recita.bind("zita"), "giu")
	persona("lina", Vector2(14.2, 3.7), recita.bind("partenza"), "sx")
	persona("ulisse", Vector2(14.6, 5.6), recita.bind("ulisse"), "sx")
	_baccala(Vector2(-6.6, 6.7))
	punto(Vector2(-6.6, 3.9), 2.0, "Guarda", _trova, "!cappellino", 0.7)
	berretto = Node3D.new()
	var b := Costruttore.new()
	b.sfera(0.17, "tela", Color("c8433a"), Arredi.T(Vector3(0, 0.1, 0)), 10)
	b.anello(0.12, 0.2, "tela", Color("f6e6c8"), Arredi.T(Vector3(0, 0.04, 0)))
	b.sfera(0.07, "tela", Color("f6e6c8"), Arredi.T(Vector3(0, 0.3, 0)), 8)
	b.sfera(0.05, "lume", Color("fff0b0"), Arredi.T(Vector3(0.14, 0.34, 0.1)), 6)
	b.posa(berretto)
	berretto.position = Vector3(-6.6, -0.02, 3.9)
	berretto.visible = not Gioco.vale("cappellino")
	add_child(berretto)

func _baccala(p: Vector2) -> void:
	c.cilindro(0.2, 0.24, 1.0, "legno", Arredi.TRAVE, Arredi.T(Vector3(p.x, 0.5, p.y)), 9)
	c.anello(0.18, 0.26, "tela", Arredi.CORDA, Arredi.T(Vector3(p.x, 0.75, p.y)))
	c.blocca_tondo(p, 0.3)
	var f := metti("baccala", p, "dx", 0.8)
	f.position.y = 1.0
	f.suona("cappello" if Gioco.vale("reso") else "fermo")
	f.name = "Baccala"
	punti.append({"pos": p, "r": 1.6, "testo": "Saluta", "fa": func() -> void: await recita("baccala"), "alto": 2.0})

func _trova() -> void:
	nora.guarda(Vector2(-6.6, 3.9) - pos)
	await recita("cappellino")

func raccogli() -> void:
	Suoni.fx("premio")
	berretto.visible = false

func cappello_reso() -> void:
	var f: Figura = get_node("Baccala")
	f.suona("cappello")
	Suoni.fx("premio")

func scendi() -> void:
	dialogo.chiudi()
	Gioco.vai("fondale")

func finisci() -> void:
	dialogo.chiudi()
	Gioco.vai("fine")

func _process(dt: float) -> void:
	super(dt)
	fascio.rotation.y += dt * 0.25
	if berretto and berretto.visible:
		berretto.rotation.y += dt
		berretto.position.y = sin(Time.get_ticks_msec() * 0.002) * 0.03
