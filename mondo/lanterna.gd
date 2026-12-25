extends Luogo
## Lanterna Prima: moli in basso, una scala, la terrazza con gli uffici. Sopra tutto, il faro. Non è mai buio.

const ALTO := 2.1
const FARO := Vector3(0, 0, -34)
enum {LUCE, PIEDE, NOTTE}
var ora := LUCE        # NOTTE: la città spenta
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
	ora = NOTTE if Gioco.vale("nl_inizio") else PIEDE if Gioco.vale("c4") else LUCE
	c.spento = ora == NOTTE
	limiti = Rect2(-15.4, -5.0, 30.8, 13.8)
	limiti_cam = Rect2(-9.5, -2.6, 19, 8.0)
	cam_su = 0.8
	if pos == Vector2.ZERO:
		pos = Vector2(-8.4, 7.6)
	if ora == NOTTE:
		ambiente({"alto": Color("050820"), "mezzo": Color("101a48"), "basso": Color("2a3c78"), "sole_col": Color("d0dcff"), "sole": Vector3(-0.5, 0.36, -1), "stelle": 2.4, "ambiente": Color("8494dc"), "forza_ambiente": 0.62, "nebbia": Color("162254"), "luce": Color("b0c0f4"), "forza": 0.85, "angolo": Vector3(-42, 40, 0), "da": 30.0, "a": 120.0})
	else:
		ambiente({"alto": Color("4a5f9c"), "mezzo": Color("e8a878"), "basso": Color("ffe2a8"), "sole_col": Color("fff0c0"), "sole": Vector3(0.0, 0.22, -1), "stelle": 0.0, "ambiente": Color("e8d8c8"), "forza_ambiente": 0.95, "nebbia": Color("f0cfa4"), "luce": Color("ffe4b4"), "forza": 1.05, "angolo": Vector3(-52, 20, 0), "da": 26.0, "a": 120.0, "densita": 0.6})
	var a := Costruttore.acqua(self, Costruttore.assi(-20, 20, 0.8, 200), Costruttore.assi(9, 16, 0.6, 60), func(_x: float, _z: float) -> float: return -1.4, 2)
	a.set_shader_parameter("cielo", Color("ffd8a0"))
	a.set_shader_parameter("basso", Color("4a9a9c"))
	a.set_shader_parameter("fondo", Color("2a5a78"))
	if ora == NOTTE:
		a.set_shader_parameter("cielo", Color("4a62b4"))
		a.set_shader_parameter("basso", Color("1a3a6c"))
		a.set_shader_parameter("fondo", Color("0a1638"))
	_piani()
	_citta()
	_moli()
	_mercato()
	_cantiere()
	_terrazza()
	_faro()
	_arco()
	if ora != LUCE:
		_magazzino()
	if ora == NOTTE:
		_fasci.visible = false
		_gente_notte()
		return
	if ora == PIEDE:
		_gente_piede()
		return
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
	Citta.palazzo(c, Vector3(-13.4, ALTO, -7.8), 4.4, 3.6, 3, 1, {"porta": 0.5, "accese": 1, "tetto": Citta.TETTI[3]})
	Citta.palazzo(c, Vector3(-8.4, ALTO, -7.6), 4.0, 3.4, 2, 2, {"porta": -0.5, "accese": 1, "fronte": true, "tetto": Citta.TETTI[2]})
	Citta.palazzo(c, Vector3(8.4, ALTO, -7.6), 4.0, 3.4, 3, 3, {"porta": 0.5, "accese": 1, "tetto": Citta.TETTI[1]})
	Citta.palazzo(c, Vector3(13.4, ALTO, -7.8), 4.6, 3.6, 2, 4, {"porta": 0.0, "accese": 1, "fronte": true, "tetto": Citta.TETTI[0]})
	for i in 46:
		c.zona = 5 + i / 8
		var a := i * 0.36 + 0.3
		var r := 24.0 - i * 0.34
		var p := FARO + Vector3(cos(a) * r, 1.0 + i * 0.42, sin(a) * r * 0.8)
		if p.z < FARO.z - 4.0:
			continue
		Citta.palazzo(c, p, 3.7 + (i % 3) * 0.5, 3.4, 2 + i * 7 % 5 / 3, i + 1, {"porta": false, "cieca": true, "accese": 1, "fronte": i % 3 == 0})
	c.zona = 12
	c.cilindro(20.0, 27.0, 14.0, "roccia", Color("c8b498"), Arredi.T(FARO + Vector3(0, 1.0, 0)), 24)

## L'arco fra due case, da cui la strada continua a salire.
func _arco() -> void:
	c.zona = 19
	var p := Vector3(-10.9, ALTO, -5.2)
	for s: float in [-0.85, 0.85]:
		c.scatola(Vector3(0.36, 2.5, 0.7), "pietra", Color("f0e2c4"), Arredi.T(p + Vector3(s, 1.25, 0)))
	for i in 7:
		var a := PI * (i + 0.5) / 7.0
		c.scatola(Vector3(0.46, 0.4, 0.76), "pietra", Color("ecdcbc").darkened(0.06 * (i % 2)), Arredi.T(p + Vector3(cos(a) * 0.86, 2.5 + sin(a) * 0.7, 0), Vector3(0, 0, a - PI / 2)))
	for i in 5:
		c.scatola(Vector3(1.5, 0.2, 0.5), "pietra", Color("d8c8a8").darkened(0.05 * (i % 2)), Arredi.T(p + Vector3(0, 0.1 + i * 0.2, -0.6 - i * 0.45)))
	c.scatola(Vector3(1.6, 0.4, 0.08), "assi", Color("f4e6c8"), Arredi.T(p + Vector3(0, 3.6, 0.42)))
	insegna("La Chiocciola", p + Vector3(0, 3.6, 0.48), 38)
	if ora != NOTTE:
		c.alone(p + Vector3(0, 1.6, -0.6), 3.4, Color(1.0, 0.88, 0.6, 0.5))
	punto(Vector2(p.x, -3.6), 1.9, "Sali", recita.bind("ch_arco"), "", 2.4)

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
	Citta.banco(c, Vector3(-7.0, 0.3, 2.6), Color("d5553f"), "frutta")
	Citta.banco(c, Vector3(6.0, 0.3, 2.6), Color("4d8fb8"), "stoffe")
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
	var oro := Color("d8a848")
	var bianca := Color("efe4d4")
	c.scatola(Vector3(9.4, 3.1, 3.4), "pietra", Color("d9c8b4"), Arredi.T(Vector3(0, ALTO + 1.55, -7.6)))
	c.scatola(Vector3(9.3, 3.3, 3.3), "intonaco", Color("e9a98a"), Arredi.T(Vector3(0, ALTO + 4.75, -7.6)))
	c.scatola(Vector3(9.8, 0.5, 3.8), "pietra", Color("a8978c"), Arredi.T(Vector3(0, ALTO + 0.2, -7.6)))
	c.scatola(Vector3(9.8, 0.26, 3.8), "pietra", bianca, Arredi.T(Vector3(0, ALTO + 3.15, -7.6)))
	c.scatola(Vector3(10.0, 0.34, 4.0), "pietra", bianca, Arredi.T(Vector3(0, ALTO + 6.35, -7.6)))
	for i in 24:   # la dentellatura sotto il cornicione
		c.scatola(Vector3(0.2, 0.2, 0.2), "pietra", oro, Arredi.T(Vector3(-4.7 + i * 0.409, ALTO + 6.08, -5.78)))
	for x: float in [-4.62, -1.62, 1.62, 4.62]:   # le lesene
		c.scatola(Vector3(0.34, 3.1, 0.16), "pietra", bianca, Arredi.T(Vector3(x, ALTO + 4.7, -5.9)))
		c.scatola(Vector3(0.5, 0.22, 0.26), "pietra", oro, Arredi.T(Vector3(x, ALTO + 6.0, -5.88)))
	Citta.falda(c, Arredi.T(Vector3(0, ALTO + 8.5, -7.6)), 10.2, 2.9, 0.8, Citta.TETTI[1], 2)
	c.cilindro(0.16, 0.16, 10.3, "scafo", Citta.TETTI[1].darkened(0.25), Arredi.T(Vector3(0, ALTO + 8.55, -7.6), Vector3(0, 0, PI / 2)), 8)
	c.scatola(Vector3(3.4, 0.3, 1.2), "pietra", oro, Arredi.T(Vector3(0, ALTO + 3.1, -5.6)))
	for i in 11:   # il balcone sopra il portone
		c.cilindro(0.06, 0.09, 0.5, "pietra", bianca, Arredi.T(Vector3(-1.6 + i * 0.32, ALTO + 3.5, -5.08)), 6)
	c.scatola(Vector3(3.5, 0.14, 0.22), "pietra", bianca, Arredi.T(Vector3(0, ALTO + 3.8, -5.08)))
	for x: float in [-3.9, -2.4, 2.4, 3.9]:
		for y: float in [1.6, 4.6]:
			c.scatola(Vector3(1.06, 1.86, 0.1), "pietra", bianca, Arredi.T(Vector3(x, ALTO + y, -5.9)))
			Citta.finestra(c, Arredi.T(Vector3(x, ALTO + y, -5.84)), 0.62, 1.36, true, y > 3.0, null, int(x + y))
			c.scatola(Vector3(1.26, 0.16, 0.26), "pietra", oro, Arredi.T(Vector3(x, ALTO + y + 0.98, -5.84)))
	for x: float in [-1.5, 1.5]:
		c.cilindro(0.18, 0.22, 3.0, "pietra", Color("fff4dc"), Arredi.T(Vector3(x, ALTO + 1.5, -5.2)), 12)
		c.blocca_tondo(Vector2(x, -5.2), 0.25)
	c.scatola(Vector3(1.6, 2.4, 0.12), "assi", Color("7a2f34"), Arredi.T(Vector3(0, ALTO + 1.2, -5.88)))
	# il faro della Compagnia, in un rosone dorato
	c.cilindro(1.0, 1.0, 0.14, "metallo", oro, Arredi.T(Vector3(0, ALTO + 5.0, -5.9), Vector3(PI / 2, 0, 0)), 24)
	c.cilindro(0.84, 0.84, 0.18, "vetro", Color("4a78b0"), Arredi.T(Vector3(0, ALTO + 5.0, -5.9), Vector3(PI / 2, 0, 0)), 24)
	for i in 8:
		c.scatola(Vector3(0.09, 0.34, 0.06), "metallo", oro, Arredi.T(Vector3(sin(i * PI / 4) * 0.6, ALTO + 5.0 + cos(i * PI / 4) * 0.6, -5.79), Vector3(0, 0, -i * PI / 4)))
	c.cilindro(0.3, 0.3, 0.24, "vetro", Color("ffd98e"), Arredi.T(Vector3(0, ALTO + 5.0, -5.9), Vector3(PI / 2, 0, 0)), 16)
	for x: float in [-13.0, -5.6, 5.6, 10.6]:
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

# --- capitolo 4 ----------------------------------------------------------------

## Il portone del Magazzino Nove, in fondo al molo.
func _magazzino() -> void:
	c.zona = 24
	c.scatola(Vector3(1.0, 5.2, 5.4), "assi", Color("d8c8a4"), Arredi.T(Vector3(16.0, 2.9, 6.4)))
	c.scatola(Vector3(1.6, 0.3, 6.0), "legno", Color("7a2f34"), Arredi.T(Vector3(15.9, 5.6, 6.4)))
	c.scatola(Vector3(0.14, 2.9, 2.4), "assi", Color("7a2f34"), Arredi.T(Vector3(15.46, 1.75, 6.6)))
	c.scatola(Vector3(0.18, 0.16, 2.6), "metallo", Arredi.FERRO, Arredi.T(Vector3(15.42, 1.7, 6.6)))
	c.scatola(Vector3(0.1, 0.9, 1.0), "tela", Color("f4ead2"), Arredi.T(Vector3(15.44, 4.1, 6.6)))
	c.blocca(Vector2(16.0, 6.4), Vector2(0.7, 2.8))

func _gente_piede() -> void:
	persona("usciere", Vector2(-2.6, -4.3), recita.bind("lp_usciere"), "giu")
	persona("ada", Vector2(9.4, 6.4), recita.bind("lp_ada"), "su")
	persona("mercante", Vector2(6.0, 3.7), recita.bind("lp_mercante"), "giu")
	persona("pescivendola", Vector2(-7.0, 3.7), recita.bind("lp_pescivendola"), "giu")
	persona("teo", Vector2(12.2, 4.2), recita.bind("lp_teo"), "giu")
	metti("latta", Vector2(14.2, 4.0), "sx", 0.95)
	c.blocca_tondo(Vector2(14.2, 4.0), 0.5)
	persona("oreste", Vector2(-12.4, 6.2), recita.bind("lp_oreste"), "dx")
	persona("cittadino", Vector2(1.2, 6.6), recita.bind("lp_cittadino"), "sx")
	persona("cittadina", Vector2(8.6, -3.4), recita.bind("lp_cittadina"), "sx")
	if not Gioco.vale("sandro_dentro"):
		persona("sandro", Vector2(1.7, -3.7), recita.bind("lp_sandro"), "giu", "Parla", "!lp_sandro !arc_chiave")
	for z: float in [5.2, 8.0]:
		metti("esattore", Vector2(14.7, z), "sx")
		c.blocca_tondo(Vector2(14.7, z), 0.4)
	punto(Vector2(-5.2, -5.2), 1.7, "Leggi", recita.bind("lp_avviso"), "", 2.4)
	punto(Vector2(-4.0, -4.6), 1.9, "Grata", recita.bind("lp_grata"), "", 0.9)
	c.zona = 25
	for i in 5:
		c.scatola(Vector3(0.08, 0.06, 0.9), "metallo", Arredi.FERRO, Arredi.T(Vector3(-4.3 + i * 0.16, ALTO + 0.03, -4.9)))
	c.scatola(Vector3(0.9, 0.05, 1.0), "metallo", Color("1a1620"), Arredi.T(Vector3(-3.98, ALTO + 0.01, -4.9)))
	seguaci(["lina", "ulisse", "rocco", "iride"] + (["sandro"] if Gioco.vale("sandro_dentro") else []))
	Suoni.musica("lanterna")
	if not Gioco.vale("lp_inizio"):
		cartello("Lanterna Prima", "Tre giorni alla marea")
		Gioco.dopo = "lp_inizio"
	elif Gioco.vale("c4_buio") and not Gioco.vale("nl_inizio"):
		Gioco.dopo = "nl_inizio"

func _gente_notte() -> void:
	for q: Array in [["usciere", -2.6, -4.3, "giu", "nl_usciere"], ["ada", 9.0, 5.4, "giu", "nl_ada"], ["mercante", 6.0, 3.7, "giu", "nl_mercante"], ["cittadino", 0.8, 6.4, "dx", "nl_cittadini"]]:
		dorme(persona(q[0], Vector2(q[1], q[2]), recita.bind(q[4]), q[3], "Guarda"))
	metti("cittadina", Vector2(1.35, 6.45), "sx")
	for q: Array in [["pescivendola", -7.0, 3.7, "giu"], ["lampista", -10.8, 5.6, "dx"], ["esattore", 14.6, 5.0, "sx"], ["esattore", 14.7, 4.4, "sx"], ["esattore", 5.4, -3.0, "giu"]]:
		var f := metti(q[0], Vector2(q[1], q[2]), q[3])
		c.blocca_tondo(Vector2(q[1], q[2]), 0.38)
		dorme(f)
	persona("oreste", Vector2(-12.4, 6.2), recita.bind("nl_oreste"), "dx")
	# la poltrona sulla terrazza, girata verso il mare
	c.zona = 25
	var p := Vector3(3.6, ALTO, -2.8)
	c.scatola(Vector3(1.1, 0.5, 0.9), "tela", Color("8a3a44"), Arredi.T(p + Vector3(0, 0.3, -0.3)))
	c.scatola(Vector3(1.1, 1.3, 0.26), "tela", Color("7a2f3a"), Arredi.T(p + Vector3(0, 0.75, -0.75)))
	for s: float in [-0.56, 0.56]:
		c.scatola(Vector3(0.22, 0.75, 0.9), "tela", Color("7a2f3a"), Arredi.T(p + Vector3(s, 0.45, -0.3)))
	dorme(persona("anselmo", Vector2(p.x, p.z), recita.bind("nl_anselmo"), "giu", "Guarda"))
	var b := metti("baccala", Vector2(-4.0, 7.6), "sx", 0.8)
	b.suona("cappello")
	c.blocca_tondo(Vector2(-4.0, 7.6), 0.3)
	punto(Vector2(-4.0, 7.6), 1.7, "Saluta", recita.bind("nl_baccala"), "", 1.3)
	persona("latta", Vector2(4.2, 7.4), recita.bind("nl_latta"), "dx", "Parla", "!nl_latta")
	var vivo := Costruttore.new()   # l'unica luce rimasta
	vivo.alone(Vector3(0, 1.1, 0.4), 2.4, Color(0.5, 0.85, 1.0, 0.7))
	vivo.luce(Vector3(0, 1.3, 0.9), Color("8fdcff"), 2.6, 6.0)
	vivo.posa(gente.latta.fig)
	var prima := not Gioco.vale("nl_vinto") and Gioco.dopo != "nl_vince"
	persona("capolampista", Vector2(12.0, 7.6), func() -> void: pass, "sx", "", "mai")
	vivo = Costruttore.new()
	if prima:
		vivo.alone(Vector3(-0.4, 1.7, 0.4), 2.8, Color(1.0, 0.75, 0.4, 0.7))
		vivo.luce(Vector3(-0.4, 1.7, 0.9), Color("ffc070"), 2.4, 6.0)
		vivo.posa(gente.capolampista.fig)
	else:
		gente.capolampista.fig.suona("ko")
		gente.capolampista.ingombro.c = Vector2.INF
	punto(Vector2(14.0, 6.8), 2.0, "Portone", recita.bind("nl_magazzino"), "!nl_vinto", 3.0)
	seguaci(["lina", "ulisse", "rocco", "iride"] + (["sandro"] if Gioco.vale("sandro_dentro") else []))
	if Gioco.vale("nl_latta"):
		unisci_seguace("latta")
	Suoni.musica("citta_buia")

func spegni_uno() -> void:
	dialogo.nascondi()
	Suoni.fx("luce", 0.6)
	var k := Costruttore.new()
	k.spento = true
	k.sfera(0.27, "lume", Color("fff0c8"), Arredi.T(Vector3(9.6, 3.2, 4.6)), 10)
	var n := Node3D.new()
	add_child(n)
	k.posa(n)
	await get_tree().create_timer(0.5).timeout

## Il buio scende per la spirale; al ritorno della vista la città dorme.
func spegni_tutto() -> void:
	dialogo.chiudi()
	Gioco.segna("nl_inizio")
	Suoni.musica("")
	var w := get_tree().get_first_node_in_group("ambiente") as WorldEnvironment
	var t := create_tween().set_parallel()
	t.tween_property(w.environment, "ambient_light_energy", 0.1, 1.8)
	t.tween_property(get_node("Sole"), "light_energy", 0.0, 1.8)
	t.tween_property(self, "cam_pitch", 5.0, 1.8)
	await t.finished
	Gioco.dopo = "nl_buio"
	Gioco.vai("lanterna", pos)
	await mai

func apre_magazzino() -> void:
	dialogo.nascondi()
	cam_fissa = Vector2(9.5, 6.6)
	Suoni.fx("schianto", 0.7)
	await cammina("nora", Vector2(10.6, 6.6), 3.0)
	var fila := [["cala", 11.9, 6.2], ["delia", 13.0, 5.8], ["elio", 13.6, 7.4], ["pia", 12.6, 7.9], ["nives", 14.6, 6.4], ["brando", 13.9, 8.4], ["profuga", 11.4, 8.4], ["riparatore", 12.4, 4.6]]
	for q: Array in fila:
		persona(q[0], Vector2(15.0, 6.6), func() -> void: pass, "sx", "", "mai", "dottoressa" if q[0] == "nives" else "")
		cammina(q[0], Vector2(q[1], q[2]), 2.4)
		await get_tree().create_timer(0.35).timeout
	await get_tree().create_timer(1.2).timeout
	for q: Array in fila:
		gente[q[0]].fig.verso = "su" if q[0] in ["pia", "profuga", "brando"] else "sx"
	var l := figura("latta")
	compagni.erase(l)
	gente["latta"] = {"fig": l, "pos": Vector2(l.position.x, l.position.z), "verso": "dx", "ingombro": {"c": Vector2.INF}}
	await cammina("latta", Vector2(10.9, 4.8), 2.6)

func _process(dt: float) -> void:
	super(dt)
	_fasci.rotation.y += dt * 0.2
