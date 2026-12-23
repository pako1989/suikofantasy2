extends Luogo
## Lanterna Prima: moli in basso, una scala, la terrazza con gli uffici. Sopra tutto, il faro. Non è mai buio.

const ALTO := 2.1
const FARO := Vector3(0, 0, -34)
var _fasci: Node3D

func quota(x: float, z: float) -> float:
	if z > 9.2:
		return -1.4
	if z > 1.9:
		return 0.3
	if absf(x) < 2.4 and z > -1.5:
		return lerpf(ALTO, 0.3, (z + 1.5) / 3.4)
	return ALTO

func costruisci() -> void:
	limiti = Rect2(-15.4, -5.0, 30.8, 13.8)
	limiti_cam = Rect2(-9.5, -2.6, 19, 8.0)
	cam_su = 0.8
	if pos == Vector2.ZERO:
		pos = Vector2(-8.4, 7.6)
	ambiente({"alto": Color("4a5f9c"), "mezzo": Color("e8a878"), "basso": Color("ffe2a8"), "sole_col": Color("fff0c0"), "sole": Vector3(0.0, 0.22, -1), "stelle": 0.0, "ambiente": Color("e8d8c8"), "forza_ambiente": 0.95, "nebbia": Color("f0cfa4"), "luce": Color("ffe4b4"), "forza": 1.05, "angolo": Vector3(-52, 20, 0), "da": 26.0, "a": 120.0, "densita": 0.6})
	var a := Costruttore.acqua(self, Costruttore.assi(-20, 20, 0.8, 200), Costruttore.assi(9, 16, 0.6, 60), func(_x: float, _z: float) -> float: return -1.4, 2)
	a.set_shader_parameter("cielo", Color("ffd8a0"))
	a.set_shader_parameter("basso", Color("4a9a9c"))
	a.set_shader_parameter("fondo", Color("2a5a78"))
	_piani()
	_citta()
	_moli()
	_mercato()
	_cantiere()
	_terrazza()
	_faro()
	Arredi.polvere(self, Vector3(14, 3, 6), Vector3(0, 4, 0), Color(1, 0.92, 0.7, 0.7), 50, 0.05)
	_gente()
	seguaci(["lina", "ulisse", "rocco"] + (["sandro"] if Gioco.vale("sandro") else []))
	Suoni.musica("lanterna")
	if not Gioco.vale("lanterna_vista"):
		Gioco.segna("lanterna_vista")
		cartello("Lanterna Prima", "Luce a tutte le ore")
		Gioco.dopo = "lanterna_inizio"

func _piani() -> void:
	c.zona = 1
	# lastre dei moli e della terrazza
	for i in 21:
		for k in 5:
			var col := Color("d8c4a0").darkened(fposmod(i * 0.37 + k * 0.23, 0.16))
			c.scatola(Vector3(1.94, 0.6, 1.56), "pietra", col, Arredi.T(Vector3(-20.0 + i * 2.0, 0.0, 2.6 + k * 1.6)))
	c.zona = 2
	for i in 21:
		for k in 5:
			var x := -20.0 + i * 2.0
			var z := -1.0 - k * 1.7
			if absf(x) < 2.6 and k == 0:
				continue
			c.scatola(Vector3(1.94, 0.6, 1.66), "pietra", Color("e0d0b0").darkened(fposmod(i * 0.29 + k * 0.41, 0.14)), Arredi.T(Vector3(x, ALTO - 0.3, z)))
	# muro di sostegno, con le arcate accese
	c.zona = 3
	for s: float in [-1.0, 1.0]:
		c.scatola(Vector3(18.0, ALTO, 0.6), "pietra", Color("cbb898"), Arredi.T(Vector3(s * 11.4, ALTO * 0.5, 0.0)))
		c.scatola(Vector3(18.0, 0.22, 0.7), "pietra", Color("f0e2c4"), Arredi.T(Vector3(s * 11.4, ALTO + 0.06, 0.02)))
		c.blocca(Vector2(s * 11.4, 0.55), Vector2(9.0, 1.15))
		for i in 4:
			c.scatola(Vector3(1.0, 1.1, 0.1), "vetro", Color("ffdf9a"), Arredi.T(Vector3(s * (4.6 + i * 3.6), 0.95, 0.32)))
			c.scatola(Vector3(1.24, 0.14, 0.2), "pietra", Color("f0e2c4"), Arredi.T(Vector3(s * (4.6 + i * 3.6), 1.56, 0.36)))
		c.cilindro(0.2, 0.26, 1.2, "pietra", Color("f0e2c4"), Arredi.T(Vector3(s * 2.75, 0.8, 1.9)), 10)
		c.sfera(0.26, "lume", Color("fff0c8"), Arredi.T(Vector3(s * 2.75, 1.6, 1.9)))
		c.alone(Vector3(s * 2.75, 1.6, 2.1), 2.6, Color(1, 0.86, 0.6, 0.5))
		c.blocca(Vector2(s * 2.75, 0.4), Vector2(0.3, 1.9))
	for i in 9:
		var z := 1.75 - i * 0.38
		c.scatola(Vector3(5.0, 0.26, 0.42), "pietra", Color("ecdcbc").darkened(0.05 * (i % 2)), Arredi.T(Vector3(0, quota(0, z) - 0.08, z)))
	c.scatola(Vector3(42, 1.6, 0.5), "pietra", Color("a89a88"), Arredi.T(Vector3(0, -0.55, 9.4)))

func _citta() -> void:
	# le case della terrazza, poi la città che sale girando intorno al faro
	c.zona = 4
	var muri := [Color("f6e8cc"), Color("f0d8b8"), Color("e8dcc8"), Color("f8e0c0")]
	for q: Array in [[-13.2, 4.0, 5.4], [-8.6, 3.6, 4.4], [8.8, 3.8, 5.0], [13.2, 4.0, 4.2]]:
		Arredi.torre(c, Vector3(q[0], ALTO, -7.6), q[1], q[2], muri[int(absf(q[0])) % 4], 0.0, int(absf(q[0])))
	for i in 46:
		c.zona = 5 + i / 12
		var a := i * 0.36 + 0.3
		var r := 24.0 - i * 0.34
		var p := FARO + Vector3(cos(a) * r, 1.0 + i * 0.42, sin(a) * r * 0.8)
		if p.z < FARO.z - 7.0:
			continue
		Arredi.torre(c, p, 3.4 + (i % 3) * 0.5, 4.0 + (i * 7 % 5) * 0.6, muri[i % 4], 0.0, i, false)
	c.zona = 12
	c.cilindro(20.0, 27.0, 14.0, "roccia", Color("c8b498"), Arredi.T(FARO + Vector3(0, 1.0, 0)), 24)

func _faro() -> void:
	c.zona = 13
	c.cilindro(3.6, 5.4, 34.0, "pietra", Color("fbf2e0"), Arredi.T(FARO + Vector3(0, 22, 0)), 24)
	for h: float in [14.0, 22.0, 30.0]:
		c.cilindro(5.0 - h * 0.045, 5.1 - h * 0.045, 1.4, "pietra", Color("d8a848"), Arredi.T(FARO + Vector3(0, h, 0)), 24)
	c.cilindro(5.2, 4.4, 1.0, "metallo", Color("d8a848"), Arredi.T(FARO + Vector3(0, 39.4, 0)), 24)
	c.cilindro(3.2, 3.2, 4.6, "lume", Color("fff6d8"), Arredi.T(FARO + Vector3(0, 42.0, 0)), 16)
	c.cilindro(0.2, 4.6, 4.0, "scafo", Arredi.ROSSO, Arredi.T(FARO + Vector3(0, 46.3, 0)), 16)
	c.alone(FARO + Vector3(0, 41.0, 6), 60.0, Color(1.0, 0.9, 0.66, 0.9))
	_fasci = Arredi.fascio(self, FARO + Vector3(0, 41.5, 0))

func _moli() -> void:
	c.zona = 20
	for x: float in [-12.5, -5.0, 2.5, 10.0, 14.6]:
		c.cilindro(0.2, 0.24, 0.7, "metallo", Arredi.FERRO, Arredi.T(Vector3(x, 0.6, 8.9)), 10)
		c.cilindro(0.3, 0.3, 0.1, "metallo", Arredi.FERRO, Arredi.T(Vector3(x, 0.95, 8.9)), 10)
	for q: Array in [[-14.4, 3.2, 1.0], [-13.4, 3.0, 0.8], [-14.2, 4.4, 0.8], [6.4, 7.8, 0.9], [7.4, 8.1, 0.7]]:
		Arredi.cassa(c, q[0], q[1], 0.3, q[2], q[0] * 0.3)
	Arredi.cassa(c, -14.3, 3.2, 1.15, 0.7, 0.4)
	Arredi.barile(c, -10.2, 2.7, 0.3)
	Arredi.barile(c, 8.6, 8.0, 0.3)
	for q: Array in [[-11.0, 4.6], [-3.8, 4.6], [3.8, 4.6], [9.6, 4.6]]:
		Arredi.globo(c, q[0], q[1], 0.3)
	# il motore di Oreste: un caldaione con un volano
	var o := Arredi.T(Vector3(-12.6, 0.3, 7.6))
	c.cilindro(0.6, 0.6, 1.5, "metallo", Color("8a6a4a"), o * Arredi.T(Vector3(0, 0.75, 0), Vector3(0, 0, PI / 2)), 14)
	c.anello(0.42, 0.56, "metallo", Color("c25a44"), o * Arredi.T(Vector3(0.95, 0.8, 0), Vector3(0, 0, PI / 2)))
	c.cilindro(0.1, 0.12, 1.3, "metallo", Arredi.FERRO, o * Arredi.T(Vector3(-0.4, 1.7, 0)), 8)
	c.blocca(Vector2(-12.6, 7.6), Vector2(0.9, 0.6))

func _mercato() -> void:
	c.zona = 21
	Arredi.bancarella(c, -7.0, 2.6, 0.3)
	Arredi.bancarella(c, 6.0, 2.6, 0.3)
	for i in 6:
		c.scatola(Vector3(0.5, 1.4, 0.06), "tela", [Arredi.ROSSO, Color("f1e6cc"), Arredi.BLU, Color("2a2636"), Arredi.VERDE, Arredi.OCRA][i], Arredi.T(Vector3(4.3 + i * 0.62, 1.7, 1.95)))
	Arredi.festone(c, Vector3(-9.0, 3.4, 3.4), Vector3(-2.75, 3.2, 1.9), 12, 0.5)
	Arredi.festone(c, Vector3(2.75, 3.2, 1.9), Vector3(9.0, 3.4, 3.4), 12, 0.5)
	if not Gioco.vale("perla_mercato"):
		c.sfera(0.1, "biolume", Color("9fd8ff"), Arredi.T(Vector3(-9.0, 0.45, 3.0)))
		c.alone(Vector3(-9.0, 0.5, 3.1), 1.2, Color(0.6, 0.85, 1, 0.5))

func _cantiere() -> void:
	c.zona = 22
	# la lampada grande come una vasca, su un cavalletto
	var o := Arredi.T(Vector3(13.2, 0.3, 2.9))
	for s: float in [-1.0, 1.0]:
		c.tratto(o * Vector3(s * 1.2, 0, -0.5), o * Vector3(s * 0.7, 1.4, 0), 0.08, 0.08, "legno", Arredi.TRAVE)
		c.tratto(o * Vector3(s * 1.2, 0, 0.5), o * Vector3(s * 0.7, 1.4, 0), 0.08, 0.08, "legno", Arredi.TRAVE)
	c.cilindro(1.05, 0.75, 1.1, "metallo", Color("d8a848"), o * Arredi.T(Vector3(0, 1.8, 0)), 16)
	c.cilindro(0.95, 0.95, 0.12, "lume", Color("fff0c0"), o * Arredi.T(Vector3(0, 2.36, 0)), 16)
	c.anello(0.98, 1.16, "metallo", Color("f0c868"), o * Arredi.T(Vector3(0, 2.36, 0)))
	c.blocca(Vector2(13.2, 2.9), Vector2(1.2, 0.6))
	Arredi.cassa(c, 15.0, 4.2, 0.3, 0.8, 0.2)

func _terrazza() -> void:
	c.zona = 23
	# il palazzo della Compagnia
	c.scatola(Vector3(9.4, 6.4, 3.4), "intonaco", Color("f8ecd2"), Arredi.T(Vector3(0, ALTO + 3.2, -7.6)))
	c.scatola(Vector3(10.0, 0.4, 4.0), "pietra", Color("d8a848"), Arredi.T(Vector3(0, ALTO + 6.4, -7.6)))
	c.scatola(Vector3(3.4, 0.3, 1.2), "pietra", Color("d8a848"), Arredi.T(Vector3(0, ALTO + 3.1, -5.6)))
	for x: float in [-3.6, -2.2, 2.2, 3.6]:
		c.scatola(Vector3(0.7, 1.5, 0.1), "vetro", Color("ffe2a0"), Arredi.T(Vector3(x, ALTO + 1.6, -5.88)))
		c.scatola(Vector3(0.7, 1.5, 0.1), "vetro", Color("ffe2a0"), Arredi.T(Vector3(x, ALTO + 4.4, -5.88)))
	for x: float in [-1.5, 1.5]:
		c.cilindro(0.18, 0.22, 3.0, "pietra", Color("fff4dc"), Arredi.T(Vector3(x, ALTO + 1.5, -5.2)), 12)
		c.blocca_tondo(Vector2(x, -5.2), 0.25)
	c.scatola(Vector3(1.6, 2.4, 0.12), "assi", Color("7a2f34"), Arredi.T(Vector3(0, ALTO + 1.2, -5.88)))
	c.cilindro(0.5, 0.5, 0.1, "lume", Color("ffe0a0"), Arredi.T(Vector3(0, ALTO + 4.4, -5.86), Vector3(PI / 2, 0, 0)), 16)
	for x: float in [-10.6, -5.6, 5.6, 10.6]:
		Arredi.globo(c, x, -1.6, ALTO, absf(x) < 6)
	c.scatola(Vector3(1.4, 1.0, 0.08), "assi", Color("e8dcc0"), Arredi.T(Vector3(-5.2, ALTO + 1.5, -5.6)))
	c.scatola(Vector3(1.6, 0.1, 0.12), "legno", Arredi.TRAVE, Arredi.T(Vector3(-5.2, ALTO + 2.05, -5.6)))
	for s: float in [-0.7, 0.7]:
		c.cilindro(0.06, 0.06, 2.0, "legno", Arredi.TRAVE, Arredi.T(Vector3(-5.2 + s, ALTO + 1.0, -5.62)), 6)
	# il banco dell'usciere
	c.scatola(Vector3(1.6, 0.9, 0.7), "assi", Color("8f5f46"), Arredi.T(Vector3(-2.6, ALTO + 0.45, -3.5)))
	c.scatola(Vector3(0.5, 0.3, 0.4), "tela", Color("f4ead2"), Arredi.T(Vector3(-2.8, ALTO + 1.05, -3.5)))
	c.blocca(Vector2(-2.6, -3.5), Vector2(0.8, 0.35))

func _gente() -> void:
	persona("usciere", Vector2(-2.6, -4.3), recita.bind("usciere"), "giu")
	if not Gioco.vale("sandro"):
		persona("sandro", Vector2(1.7, -3.7), recita.bind("sandro_attesa"), "sx", "Parla", "sandro_visto")
	persona("ada", Vector2(9.4, 6.4), recita.bind("ada"), "su")
	persona("mercante", Vector2(6.0, 3.7), recita.bind("mercante"), "giu")
	persona("pescivendola", Vector2(-7.0, 3.7), recita.bind("pescivendola"), "giu")
	persona("teo", Vector2(12.2, 4.2), recita.bind("teo"), "giu")
	metti("latta", Vector2(14.2, 4.4), "sx", 0.95)
	c.blocca_tondo(Vector2(14.2, 4.4), 0.5)
	persona("oreste", Vector2(-12.4, 6.2), recita.bind("oreste"), "dx")
	persona("cittadino", Vector2(1.2, 6.6), recita.bind("cittadino_1"), "sx")
	persona("cittadina", Vector2(8.6, -3.4), recita.bind("cittadina_2"), "sx")
	var b := Vector2(-4.0, 7.6)
	c.cilindro(0.2, 0.24, 0.8, "legno", Arredi.TRAVE, Arredi.T(Vector3(b.x, 0.7, b.y)), 9)
	c.blocca_tondo(b, 0.3)
	var f := metti("baccala", b, "sx", 0.8)
	f.position.y = 1.1
	f.suona("cappello")
	punto(b, 1.7, "Saluta", recita.bind("baccala_citta"), "", 2.0)
	punto(Vector2(-5.2, -5.2), 1.7, "Leggi", recita.bind("avviso_muro"), "", 2.4)
	punto(Vector2(3.5, 2.3), 1.6, "Guarda", recita.bind("lettera_3"), "!lettera_lampada", 1.0)
	punto(Vector2(-13.4, 3.6), 1.6, "Apri", recita.bind("scrigno_lanterna"), "!scrigno_lanterna", 1.6)
	punto(Vector2(-9.0, 3.0), 1.7, "Raccogli", recita.bind("perla_mercato"), "!perla_mercato", 0.8)
	punto(Vector2(-8.4, 8.2), 1.8, "Barca", recita.bind("lanterna_addio"), "patto", 1.6)

func _process(dt: float) -> void:
	super(dt)
	_fasci.rotation.y += dt * 0.2
