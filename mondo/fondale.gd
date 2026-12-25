extends Luogo
## Il fondale durante la bassa marea: il porto di Santa Chiglia rimasto all'asciutto, poi pozze, coralli e
## un cimitero di navi. Porta alla boa campanara.

const POZZE := [Vector4(-19, 5.6, 3.2, 1.3), Vector4(-9.5, -2.8, 4.0, 1.4), Vector4(2.5, 1.0, 2.6, 9.0), Vector4(12, 5.4, 3.0, 1.2), Vector4(18, -3.0, 4.2, 1.3), Vector4(28, 5.2, 3.0, 1.2)]
const PONTE := Vector2(2.5, 1.4)
const BANCHINA := {"z": -6.9, "alta": 2.7, "da": -38.0, "a": -5.6}   # il muro del porto e la strada che ci corre sopra
const BARCA := Vector2(-20.4, -4.4)
var _n := FastNoiseLite.new()
var zattera: Node3D
var tratto_ponte: Dictionary
var fune: MeshInstance3D
var _scritta: Label3D

func _init() -> void:
	_n.seed = 33
	_n.frequency = 0.02

func quota(x: float, z: float) -> float:
	var h := 0.24 + _n.get_noise_2d(x * 5.0, z * 5.0) * 0.2 + _n.get_noise_2d(x * 22.0, z * 22.0) * 0.04
	for p: Vector4 in POZZE:
		var d := Vector2((x - p.x) / p.z, (z - p.y) / p.w).length() + _n.get_noise_2d(x * 30.0, z * 30.0) * 0.22
		h -= smoothstep(1.12, 0.5, d) * 0.8
	var duna := smoothstep(-5.6, -11.0, z + _n.get_noise_2d(x * 7.0, 9.0) * 3.0) * 3.4
	var porto := (BANCHINA.alta - 0.35 if z < BANCHINA.z - 0.3 else 0.0) as float
	h += lerpf(porto, duna, smoothstep(BANCHINA.a - 0.6, BANCHINA.a + 1.6, x))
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
	_porto()
	_relitto(-13.5, -4.6)
	_relitto_grande(22.0, -8.6)
	_cimitero()
	var g := RandomNumberGenerator.new()
	g.seed = 21
	var zone := func(x: float) -> void: c.zona = 100 + int((x + 40.0) / 13.0)
	for i in 26:
		var x := g.randf_range(-29, 38)
		var z := g.randf_range(-11, -5.4) if i % 3 else g.randf_range(8.2, 10.5)
		zone.call(x)
		var r := g.randf_range(0.7, 2.2) if z < 0 else g.randf_range(0.3, 0.7)
		if z < 0 and x < BANCHINA.a + 3.0:
			continue
		c.roccia(Vector3(x, quota(x, z) + r * 0.2, z), r, Color("7d7488").lightened(g.randf() * 0.15), i, 0.9)
		c.blocca_tondo(Vector2(x, z), r * 0.9)
	var tinte := [Color("ef7f78"), Color("d65f96"), Color("f0a95e"), Color("7fd6c8"), Color("9f7fe0")]
	for i in 30:
		var x := g.randf_range(-28, 36)
		var z := g.randf_range(-5.2, -3.4) if i % 2 else g.randf_range(6.6, 9.2)
		if absf(x - PONTE.x) < 3.5 or z < 0.0 and (absf(x - BARCA.x) < 4.0 or absf(x - 7.0) < 1.6):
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
		if absf(z - 2.0) < 1.6 or z < 0.0 and absf(x - BARCA.x) < 4.0:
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
	for q: Array in [[-21.0, 3.6], [-6.5, 4.4], [10.6, -1.8], [24.0, 3.8], [32.0, -1.0]]:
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

## Il porto con l'acqua bassa: la banchina di pietra, le case sopra, le barche appoggiate sulla sabbia.
func _porto() -> void:
	var z: float = BANCHINA.z
	var h: float = BANCHINA.alta
	var g := RandomNumberGenerator.new()
	g.seed = 5
	var n := 15
	var passo: float = (BANCHINA.a - BANCHINA.da) / n
	for i in n:
		c.zona = 220 + i / 4
		var x: float = BANCHINA.da + (i + 0.5) * passo
		c.scatola(Vector3(passo, h + 0.6, 0.7), "pietra", Color("b8a89c").darkened(g.randf() * 0.1), Arredi.T(Vector3(x, h * 0.5 - 0.3, z - 0.2)))
		c.scatola(Vector3(passo, 1.0, 0.74), "pietra", Color("5f7a68").darkened(g.randf() * 0.12), Arredi.T(Vector3(x, 0.5, z - 0.19)))   # fin dove arriva il mare
		c.scatola(Vector3(passo - 0.05, 0.24, 1.5), "pietra", Color("d0c0b0").darkened(g.randf() * 0.08), Arredi.T(Vector3(x, h + 0.08, z - 0.4)))
		if i % 2:
			c.cilindro(0.16, 0.22, 0.6, "metallo", Arredi.FERRO, Arredi.T(Vector3(x, h + 0.45, z - 0.1)), 9)
			c.anello(0.13, 0.19, "metallo", Color("b0584a"), Arredi.T(Vector3(x, 1.7, z + 0.2), Vector3(PI / 2, 0, 0)))
	c.scatola(Vector3(0.9, h + 0.6, 6.0), "pietra", Color("b8a89c"), Arredi.T(Vector3(BANCHINA.a, h * 0.5 - 0.3, z - 2.9)))
	c.blocca(Vector2((BANCHINA.da + BANCHINA.a) * 0.5, z - 0.2), Vector2((BANCHINA.a - BANCHINA.da) * 0.5 + 0.4, 0.5))
	for q: Array in [[-26.0, Arredi.BLU, 7.0, 0.12], [-18.2, Arredi.OCRA, 7.6, 0.0], [-10.2, Arredi.VERDE, 7.0, -0.1]]:
		Arredi.casa(c, q[0], z - 4.4, h, q[1], q[2], 4.4, 2.3, 1.95, q[3])
	c.zona = 224
	for x: float in [-22.2, -14.2, -6.4]:
		Arredi.lampione(c, x, z - 0.9, h + 0.1, 2.5, 1.6)
	Arredi.festone(c, Vector3(-22.2, h + 2.5, z - 0.9), Vector3(-14.2, h + 2.5, z - 0.9), 12, 0.6)
	Arredi.festone(c, Vector3(-14.2, h + 2.5, z - 0.9), Vector3(-6.4, h + 2.5, z - 0.9), 12, 0.6)
	for x: float in [-23.6, -8.0]:   # le scalette di ferro
		for s: float in [-0.24, 0.24]:
			c.scatola(Vector3(0.07, h, 0.07), "metallo", Color("8a5a50"), Arredi.T(Vector3(x + s, h * 0.5, z + 0.28)))
		for i in 7:
			c.scatola(Vector3(0.5, 0.06, 0.06), "metallo", Color("8a5a50"), Arredi.T(Vector3(x, 0.3 + i * 0.38, z + 0.3)))
	# la gru, con una rete piena di niente
	c.zona = 225
	var b := Vector3(-6.7, h, z - 0.3)
	c.cilindro(0.16, 0.24, 3.4, "legno", Arredi.TRAVE, Arredi.T(b + Vector3(0, 1.7, 0)), 8)
	c.tratto(b + Vector3(0, 3.0, 0), b + Vector3(2.9, 3.9, 1.7), 0.13, 0.08, "legno", Arredi.TRAVE)
	c.tratto(b + Vector3(0, 1.4, 0), b + Vector3(1.5, 3.4, 0.9), 0.08, 0.08, "legno", Arredi.TRAVE)
	c.tratto(b + Vector3(2.9, 3.9, 1.7), b + Vector3(2.9, 0.9, 1.7), 0.03, 0.03, "tela", Arredi.CORDA)
	for i in 8:
		var a := i * TAU / 8.0
		var su := b + Vector3(2.9, 0.9, 1.7)
		c.tratto(su, su + Vector3(cos(a) * 0.42, -0.7, sin(a) * 0.42), 0.025, 0.025, "tela", Arredi.CORDA, 4)
		c.tratto(su + Vector3(cos(a) * 0.42, -0.7, sin(a) * 0.42), su + Vector3(0, -1.25, 0), 0.025, 0.025, "tela", Arredi.CORDA, 4)
	_reti(-4.0, -4.4)
	_reti(-24.4, 6.9)
	# ceste, barili e casse in attesa dell'acqua
	c.zona = 226
	for q: Array in [[-16.6, -2.4], [-7.4, -5.6], [-25.6, -4.9]]:
		Arredi.barile(c, q[0], q[1], quota(q[0], q[1]))
	Arredi.cassa(c, -24.6, -5.4, quota(-24.6, -5.4), 0.8, 0.3)
	Arredi.cassa(c, -6.5, -4.9, quota(-6.5, -4.9), 0.9, -0.2)
	for i in 3:
		var q := Vector2(-16.9 + i * 0.75, 4.3 + (i % 2) * 0.5)
		var y := quota(q.x, q.y)
		c.cilindro(0.34, 0.24, 0.42, "tela", Color("c89a5c"), Arredi.T(Vector3(q.x, y + 0.2, q.y)), 10)
		for k in 6:
			c.sfera(0.09, "intonaco", Color("e8dcd0") if k % 2 else Color("8a7f90"), Arredi.T(Vector3(q.x + cos(k * 1.1) * 0.17, y + 0.43, q.y + sin(k * 1.1) * 0.17)), 6)
		c.blocca_tondo(q, 0.36)
	_barca_di_beppe()
	Arredi.faro(c, Vector3(-3.0, 0.0, -48))
	persona("beppe", Vector2(-18.3, -2.3), recita.bind("bp_beppe"), "sx")
	persona("pina", Vector2(-15.0, 3.4), recita.bind("bp_pina"), "sx")

func _barca_di_beppe() -> void:
	c.zona = 227
	var y := quota(BARCA.x, BARCA.y)
	Arredi.barchetta(c, Vector3(BARCA.x, y, BARCA.y), 0.06)
	for q: Array in [[-1.0, 1.6, Color("e8c05a")], [-0.5, 1.75, Color("5fb0a8")]]:   # i barattoli di vernice
		c.cilindro(0.16, 0.16, 0.28, "metallo", Color("9a9aa4"), Arredi.T(Vector3(BARCA.x + q[0], y + 0.14, BARCA.y + q[1])), 10)
		c.cilindro(0.14, 0.14, 0.02, "tela", q[2], Arredi.T(Vector3(BARCA.x + q[0], y + 0.29, BARCA.y + q[1])), 10)
	c.blocca(BARCA, Vector2(2.5, 1.1))
	_scritta = Arredi.nome_barca(self, Vector3(BARCA.x, y, BARCA.y), 0.06)

## Reti stese ad asciugare fra due pali.
func _reti(x: float, z: float) -> void:
	c.zona = 228 + int(x < -10.0)
	var y := quota(x, z)
	for s: float in [-1.5, 1.5]:
		c.cilindro(0.06, 0.09, 2.1, "legno", Arredi.TRAVE, Arredi.T(Vector3(x + s, y + 1.0, z), Vector3(0, 0, s * 0.04)), 6)
		c.blocca_tondo(Vector2(x + s, z), 0.12)
	c.tratto(Vector3(x - 1.5, y + 1.95, z), Vector3(x + 1.5, y + 1.95, z), 0.04, 0.04, "legno", Arredi.TRAVE)
	for i in 11:
		var a := x - 1.4 + i * 0.28
		var giu := y + 0.35 + 0.16 * sin(i * 1.3)
		for k: float in [-0.28, 0.28]:
			c.tratto(Vector3(a, y + 1.93, z), Vector3(clampf(a + k * 2.0, x - 1.45, x + 1.45), giu, z + 0.12), 0.018, 0.018, "tela", Color("4f8a86"), 4)
		if i % 3 == 0:
			c.sfera(0.1, "legno", Color("d8703a"), Arredi.T(Vector3(a, giu, z + 0.14)), 7)
	c.blocca(Vector2(x, z), Vector2(1.5, 0.14))

## Oltre la pozza: le navi che non sono risalite.
func _cimitero() -> void:
	c.zona = 230
	for i in 9:   # le costole di una nave grande, alte come case
		var x := 3.0 + i * 1.25
		var y := quota(x, -8.6)
		var h := 5.4 - absf(i - 4.0) * 0.55
		for s: float in [-1.0, 1.0]:
			if (i * 5 + int(s)) % 7 == 0:
				continue
			var a := Vector3(x, y - 0.4, -8.6 + s * 0.5)
			var b := Vector3(x + 0.1, y + h * 0.45, -8.6 + s * 2.1)
			c.tratto(a, b, 0.2, 0.17, "legno", Color("6d5058"), 7)
			c.tratto(b, Vector3(x + 0.2, y + h, -8.6 + s * 1.7), 0.17, 0.09, "legno", Color("6d5058"), 7)
	c.scatola(Vector3(11.6, 0.45, 0.6), "legno", Color("5a424c"), Arredi.T(Vector3(8.0, quota(8.0, -8.6) + 0.1, -8.6), Vector3(0, 0, 0.02)))
	c.zona = 231
	for q: Array in [[1.0, -13.0, 7.0, 0.22], [13.4, -14.0, 9.0, -0.16], [31.5, -10.5, 8.0, 0.2], [36.5, -12.0, 6.0, -0.3]]:   # alberi rimasti in piedi
		var y := quota(q[0], q[1]) - 0.6
		var o := Arredi.T(Vector3(q[0], y, q[1]), Vector3(0.06, 0, q[3]))
		c.cilindro(0.12, 0.26, q[2], "legno", Color("5f4650"), o * Arredi.T(Vector3(0, q[2] * 0.5, 0)), 8)
		c.scatola(Vector3(3.2, 0.16, 0.16), "legno", Color("5f4650"), o * Arredi.T(Vector3(0.2, q[2] * 0.78, 0), Vector3(0, 0, 0.12)))
		c.scatola(Vector3(1.9, 1.5, 0.04), "tela", Color("b09a9a"), o * Arredi.T(Vector3(-0.4, q[2] * 0.62, 0.05), Vector3(0, 0, 0.1)))
		c.tratto(o * Vector3(0, q[2] * 0.95, 0), Vector3(q[0] + 3.4, y + 0.8, q[1] + 0.8), 0.025, 0.025, "tela", Arredi.CORDA, 4)
	# l'ancora che nessuno è tornato a prendere
	c.zona = 232
	var ya := quota(28.4, -4.6)
	Arredi.ancora(c, Arredi.T(Vector3(28.4, ya + 1.3, -4.6), Vector3(0.1, 0.3, 0.42)), 3.0)
	Arredi.catena(c, Vector3(27.6, ya + 2.8, -4.4), Vector3(23.6, quota(23.6, -4.0) + 0.1, -4.0), 0.13)
	c.blocca(Vector2(28.4, -4.6), Vector2(1.3, 0.5))
	_polena(Vector2(7.0, -4.3))

func _polena(p: Vector2) -> void:
	c.zona = 233
	var o := Arredi.T(Vector3(p.x, quota(p.x, p.y) - 0.1, p.y), Vector3(-0.2, 0.35, -0.16))
	var legno := Color("c8a08a")
	c.cilindro(0.3, 0.52, 1.0, "legno", Color("4f86a0"), o * Arredi.T(Vector3(0, 0.5, 0)), 12)
	c.cilindro(0.34, 0.26, 0.6, "legno", Color("4f86a0"), o * Arredi.T(Vector3(0, 1.25, 0)), 12)
	c.anello(0.24, 0.33, "legno", Color("e0b050"), o * Arredi.T(Vector3(0, 1.0, 0)))
	c.cilindro(0.1, 0.13, 0.22, "legno", legno, o * Arredi.T(Vector3(0, 1.62, 0)), 9)
	c.sfera(0.25, "legno", legno, o * Arredi.T(Vector3(0, 1.88, 0)), 12)
	c.sfera(0.29, "legno", Color("9a4a3a"), o * Arredi.T(Vector3(0, 1.95, -0.09)), 12)
	for i in 5:
		c.sfera(0.19 - i * 0.018, "legno", Color("9a4a3a"), o * Arredi.T(Vector3(-0.2 - i * 0.06, 1.75 - i * 0.2, -0.16)), 8)
	c.tratto(o * Vector3(0.3, 1.45, 0.05), o * Vector3(0.62, 1.7, 0.2), 0.09, 0.08, "legno", legno, 8)
	c.tratto(o * Vector3(0.62, 1.7, 0.2), o * Vector3(0.22, 2.04, 0.3), 0.08, 0.06, "legno", legno, 8)
	c.tratto(o * Vector3(-0.3, 1.45, 0.05), o * Vector3(-0.4, 0.8, 0.25), 0.09, 0.07, "legno", legno, 8)
	c.blocca_tondo(p, 0.6)
	punto(p, 2.0, "Guarda", recita.bind("bp_polena"), "", 2.5)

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
	if _scritta and _scritta.text == "":
		_scritta.text = Gioco.nome_barca()
	if zattera and not Gioco.vale("ponte"):
		zattera.position.y = sin(Time.get_ticks_msec() * 0.0016) * 0.05
