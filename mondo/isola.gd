extends Luogo
## Isola Piccola: una capitale in cima a uno scoglio, con il mare andato via. La strada alta, la piazza, e un molo che finisce nel vuoto.

const SU := 1.6          # la strada alta
const FONDO := -11.0     # il fondo del mare, laggiù
const PANCA := Vector2(19.6, -1.5)
const CAPRE := [["contessa", 20.8, 1.6], ["capra", 22.2, 0.4], ["capra_nera", 22.4, 2.8], ["capra", 23.6, 1.6], ["capra_nera", 24.6, 0.4], ["capra", 24.8, 2.9]]
var _capre: Array[Figura] = []
var _barche: Array[Node3D] = []
var _t := 0.0

func quota(x: float, z: float) -> float:
	if z > 6.6:
		return -7.0
	if x < -11.0:
		return SU
	if x < -7.8:
		return SU - ceilf((x + 11.0) / 0.4) * 0.2
	return 0.0

func costruisci() -> void:
	limiti = Rect2(-20.4, -3.0, 46.4, 8.9)
	limiti_cam = Rect2(-14.0, 0.4, 33.0, 3.4)
	cam_su = 1.0
	if pos == Vector2.ZERO:
		pos = Vector2(-18.8, 3.0)
	ambiente({"alto": Color("3a86cc"), "mezzo": Color("94cfe4"), "basso": Color("fdf0d0"), "sole_col": Color("fff6dc"), "sole": Vector3(0.4, 0.36, -1), "stelle": 0.0, "ambiente": Color("ccd6e8"), "forza_ambiente": 0.88, "nebbia": Color("cfe4e0"), "luce": Color("ffe8bc"), "forza": 1.75, "angolo": Vector3(-46, 34, 0), "da": 44.0, "a": 230.0, "densita": 0.55})
	_fondale()
	_roccia()
	_strada_alta()
	_piazza()
	_molo()
	_gente()
	Arredi.polvere(self, Vector3(24, 4, 6), Vector3(3, 4, 2), Color(1.0, 0.97, 0.86, 0.5), 50, 0.05)
	Suoni.musica("ponteluce_giorno")
	if not Gioco.vale("ip_visto"):
		cartello("Isola Piccola", "Capitale: Isola Piccola")
		Gioco.dopo = "ip_inizio"

## Il mare senza mare: sabbia, pozze, la strada antica e le tende di Bracciamare, piccole come biglie.
func _fondale() -> void:
	var n := FastNoiseLite.new()
	n.seed = 71
	n.frequency = 0.012
	var h := func(x: float, z: float) -> float: return FONDO + n.get_noise_2d(x * 3.0, z * 3.0) * 1.5
	Costruttore.distesa(self, Costruttore.assi(-70, 100, 2.4, 420), Costruttore.assi(-120, -6, 2.4, 420), h, func(x: float, z: float, y: float) -> Color: return Color("7fb0a4").lerp(Color("f0deb0"), smoothstep(FONDO - 0.9, FONDO + 0.5, y + n.get_noise_2d(x * 11.0, z * 11.0) * 0.4)), "sabbia", 5)
	var a := Costruttore.acqua(self, Costruttore.assi(-70, 100, 3.0, 420), Costruttore.assi(-120, -6, 3.0, 420), h, 3)
	(get_node("Acqua") as Node3D).position.y = FONDO - 0.45
	a.set_shader_parameter("quota", FONDO - 0.45)
	a.set_shader_parameter("cielo", Color("c4e8ec"))
	a.set_shader_parameter("basso", Color("5abcb4"))
	a.set_shader_parameter("fondo", Color("2a7a90"))
	c.zona = 60
	for i in 34:   # la strada antica, che va al largo
		var x := 6.0 + i * 1.9 + sin(i * 0.3) * 2.0
		var z := -26.0 - i * 1.5
		c.scatola(Vector3(1.9, 0.5, 2.2), "ciottoli", Color("cfc6b4").darkened(fposmod(i * 0.37, 0.14)), Arredi.T(Vector3(x, h.call(x, z) + 0.2, z), Vector3(0, 0.67, 0)))
		if i % 6 == 2:
			c.cilindro(0.5, 0.6, 4.6 - (i % 4), "pietra", Color("d8d0c4"), Arredi.T(Vector3(x, h.call(x, z) + 1.6, z - 2.4)), 9)
	c.zona = 61
	var tinte := [Color("d8604c"), Color("3f9a94"), Color("e0a040"), Color("8a5a9c"), Color("4a7fb0")]
	for i in 15:
		var x := 40.0 + (i % 5) * 4.6 + (i / 5) * 1.8
		var z := -46.0 - (i / 5) * 5.0
		c.scatola(Vector3(4.2, 0.4, 4.2), "assi", Arredi.LEGNO, Arredi.T(Vector3(x, FONDO + 0.7, z)))
		c.cilindro(0.1, 1.8, 3.2, "tela", tinte[i % 5], Arredi.T(Vector3(x, FONDO + 2.4, z)), 8)
	c.zona = 62
	for i in 16:   # la Schiena, all'orizzonte
		c.roccia(Vector3(-30.0 + i * 9.0, FONDO + 1.0, -118.0 - (i % 3) * 5.0), 8.0 + (i * 5 % 4) * 1.6, Color("4a4a66"), i, 0.8)
	for i in 13:
		var x := -40.0 + (i * 37 % 90)
		var z := -22.0 - (i * 23 % 40)
		c.roccia(Vector3(x, h.call(x, z), z), 1.0 + (i % 4) * 0.5, Color("9a8f94"), i + 40, 0.7)

func _roccia() -> void:
	c.zona = 1   # lo scoglio, sotto i muri: scuro e incrostato dove arrivava l'acqua
	for i in 11:
		var x := -25.0 + i * 3.4
		c.roccia(Vector3(x, -7.4 + (i % 3) * 0.6, -13.0), 5.2, Color("a89c94").lerp(Color("5f6a72"), 0.3 * (i % 2)), i, 1.1)
	for i in 9:
		c.roccia(Vector3(-23.0 + i * 3.6, -5.6, 7.8), 3.0, Color("9c9088").darkened(0.08 * (i % 3)), i + 20, 1.0)
	c.scatola(Vector3(16.6, 9.0, 0.5), "pietra", Color("b8a898"), Arredi.T(Vector3(-16.4, SU - 4.8, 6.5)))
	c.scatola(Vector3(17.6, 9.0, 0.5), "pietra", Color("b0a090"), Arredi.T(Vector3(0.6, -4.8, 6.5)))

func _lastre(x0: float, x1: float, y: float, z0: float, z1: float) -> void:
	var nx := roundi((x1 - x0) / 1.6)
	var nz := roundi((z1 - z0) / 1.5)
	var w := (x1 - x0) / nx
	var d := (z1 - z0) / nz
	for i in nx:
		for k in nz:
			var col := Color("e2d2b4").darkened(fposmod(i * 0.37 + k * 0.23, 0.15))
			c.scatola(Vector3(w - 0.05, 0.5, d - 0.05), "pietra" if (i + k) % 3 else "ciottoli", col, Arredi.T(Vector3(x0 + (i + 0.5) * w, y - 0.25, z0 + (k + 0.5) * d)))
	c.scatola(Vector3(x1 - x0, 0.4, z1 - z0), "pietra", Color("86786a"), Arredi.T(Vector3((x0 + x1) * 0.5, y - 0.32, (z0 + z1) * 0.5)))

func _strada_alta() -> void:
	c.zona = 3
	_lastre(-25.0, -11.0, SU, -5.0, 6.4)
	for i in 8:
		var y := SU - (i + 1) * 0.2
		c.scatola(Vector3(0.42, 0.2, 8.6), "pietra", Color("f0e2c4").darkened(0.06 * (i % 2)), Arredi.T(Vector3(-10.8 + i * 0.4, y - 0.1, 2.1)))
		c.scatola(Vector3(0.42, y + 1.6, 8.5), "pietra", Color("b8a890"), Arredi.T(Vector3(-10.8 + i * 0.4, (y - 1.8) * 0.5, 2.1)))
	c.scatola(Vector3(3.6, 6.0, 0.5), "pietra", Color("b4a494"), Arredi.T(Vector3(-9.4, SU - 4.0, 6.4)))
	c.scatola(Vector3(3.8, 4.0, 3.4), "pietra", Color("c4b49c"), Arredi.T(Vector3(-9.4, SU - 1.8, -4.0)))
	c.blocca(Vector2(-9.4, -3.6), Vector2(1.7, 1.4))
	Citta.muretto(c, Vector2(-24.0, 6.2), Vector2(-11.3, 6.2), SU)
	c.zona = 4
	Citta.palazzo(c, Vector3(-18.2, SU, -5.6), 4.8, 4.0, 3, 1, {"porta": 0.9, "tetto": Citta.TETTI[2], "accese": 0})
	Citta.palazzo(c, Vector3(-13.4, SU, -5.8), 4.2, 4.0, 4, 3, {"porta": -0.6, "fronte": true, "tetto": Citta.TETTI[0], "accese": 0})
	c.zona = 5   # il latte davanti alla porta di chi torna subito
	c.scatola(Vector3(0.44, 0.3, 0.03), "tela", Color("f8f0dc"), Arredi.T(Vector3(-17.3, SU + 1.5, -3.5), Vector3(0, 0, 0.05)))
	c.cilindro(0.09, 0.11, 0.34, "vetro", Color("fbf8f0"), Arredi.T(Vector3(-16.6, SU + 0.17, -3.1)), 9)
	Citta.lampione(c, Vector3(-15.7, SU, -2.9))
	Citta.albero(c, Vector3(-22.6, SU, -1.6), 4.4, Citta.FOGLIA, 2, Color("f8d0dc"))
	# la testa della scala, con le cozze
	for s: float in [1.0, 5.0]:
		c.scatola(Vector3(0.5, 1.5, 0.5), "pietra", Color("d8ccb4"), Arredi.T(Vector3(-20.6, SU + 0.75, s)))
		c.sfera(0.3, "pietra", Color("f0e6d0"), Arredi.T(Vector3(-20.6, SU + 1.7, s)), 10)
		for k in 9:
			c.sfera(0.08, "vetro", Color("2a2f50"), Arredi.T(Vector3(-20.34, SU + 0.12 + (k / 3) * 0.13, s - 0.16 + (k % 3) * 0.16)).scaled_local(Vector3(0.7, 1.3, 0.8)), 6)

func _piazza() -> void:
	c.zona = 10
	_lastre(-7.8, 9.0, 0.0, -5.0, 6.4)
	Citta.muretto(c, Vector2(-7.4, 6.2), Vector2(8.8, 6.2), 0.0)
	# il municipio, con l'orologio e il portico
	Citta.palazzo(c, Vector3(-1.2, 0, -6.6), 7.0, 4.4, 3, 2, {"porta": 0.0, "fronte": true, "tetto": Citta.TETTI[1], "accese": 0})
	Citta.portico(c, Vector3(-4.6, 0, -3.9), 6.8, 4, Citta.TETTI[1])
	c.scatola(Vector3(2.4, 0.5, 0.08), "assi", Color("f4e6c8"), Arredi.T(Vector3(-1.2, 3.42, -3.4)))
	insegna("Municipio", Vector3(-1.2, 3.42, -3.34), 46)
	c.zona = 11
	Citta.campanile(c, Vector3(4.4, 0, -6.6), 2.6, 7.6, Citta.TETTI[3])
	_bandiera(Vector3(2.7, 0, -4.2), 5.2)
	c.zona = 12
	Citta.palazzo(c, Vector3(-6.7, 0, -6.4), 3.6, 4.0, 3, 4, {"porta": 0.0, "tetto": Citta.TETTI[4], "accese": 0})
	Citta.palazzo(c, Vector3(8.0, 0, -6.8), 4.0, 3.8, 2, 0, {"porta": -0.8, "fronte": true, "tetto": Citta.TETTI[0], "accese": 0, "anta": Color("4a8ab0")})
	for i in 11:   # la città dei novecento, su per lo scoglio
		c.zona = 13 + i / 4
		var x := -26.0 + i * 3.5
		Citta.palazzo(c, Vector3(x, 2.6 + (i % 2) * 1.3 + 1.6 * sin(clampf((x + 26.0) / 34.0, 0, 1) * PI), -12.0 - (i % 2) * 2.4), 3.9, 3.8, 2 + (i * 5) % 3, i + 1, {"porta": false, "cieca": true, "fronte": i % 3 == 1, "accese": 0, "sfondo": true})
	c.zona = 18
	for i in 6:
		Citta.palazzo(c, Vector3(-19.0 + i * 3.6, 6.4 + (i % 2) * 0.9, -18.5), 3.7, 3.6, 2 + i % 2, i + 3, {"porta": false, "cieca": true, "fronte": i % 2 == 0, "accese": 0, "sfondo": true})
	# l'articolo uno, inchiodato accanto alla porta
	c.zona = 20
	var testo := "Isola Piccola\nè circondata dal mare"
	if Gioco.vale("ip_art1"):
		testo = "Isola Piccola\nè circondata dal mare,\nquando c'è"
	elif Gioco.vale("ip_art2"):
		testo = "Isola Piccola\nè circondata"
	for x: float in [-7.3, -5.3]:
		c.scatola(Vector3(0.12, 1.9, 0.12), "legno", Citta.TRAVE, Arredi.T(Vector3(x, 0.95, -2.9)))
	c.scatola(Vector3(2.5, 1.0, 0.1), "assi", Color("f4e6c8"), Arredi.T(Vector3(-6.3, 1.5, -2.86)))
	insegna(testo, Vector3(-6.3, 1.5, -2.79), 28)
	c.blocca(Vector2(-6.3, -2.9), Vector2(1.2, 0.2))
	# il pozzo, monumento nazionale
	c.zona = 21
	var p := Vector3(3.6, 0, 3.6)
	for i in 14:
		var a := i * TAU / 14
		c.scatola(Vector3(0.42, 0.74, 0.28), "pietra", Color("e0d4bc").darkened(0.07 * (i % 3)), Arredi.T(p + Vector3(sin(a) * 0.86, 0.37, cos(a) * 0.86), Vector3(0, a, 0)))
	c.cilindro(0.76, 0.76, 0.05, "vetro", Color("3f8aa0"), Arredi.T(p + Vector3(0, 0.42, 0)), 16)
	for s: float in [-1.0, 1.0]:
		c.scatola(Vector3(0.14, 2.2, 0.14), "legno", Citta.TRAVE, Arredi.T(p + Vector3(s * 0.92, 1.1, 0)))
	Citta.falda(c, Arredi.T(p + Vector3(0, 2.6, 0)), 2.4, 0.9, 0.7, Citta.TETTI[2], 3, false)
	c.cilindro(0.09, 0.09, 2.0, "legno", Arredi.LEGNO, Arredi.T(p + Vector3(0, 1.95, 0), Vector3(0, 0, PI / 2)), 8)
	for i in 10:   # la ringhiera d'onore
		var a := i * TAU / 10 + 0.31
		var b := a + TAU / 10
		var q := p + Vector3(sin(a) * 1.5, 0, cos(a) * 1.35)
		c.cilindro(0.05, 0.05, 0.7, "metallo", Color("c89a4a"), Arredi.T(q + Vector3(0, 0.35, 0)), 7)
		c.sfera(0.08, "metallo", Color("f0c860"), Arredi.T(q + Vector3(0, 0.74, 0)), 7)
		c.tratto(q + Vector3(0, 0.6, 0), p + Vector3(sin(b) * 1.5, 0.6, cos(b) * 1.35), 0.03, 0.03, "tela", Color("c8433a"), 5)
	c.blocca_tondo(Vector2(p.x, p.z), 1.5)
	Citta.lampione(c, Vector3(-4.6, 0, 4.9))
	Citta.lampione(c, Vector3(7.6, 0, -2.9))
	for q: Array in [[-7.0, 4.8], [7.6, 5.0], [6.2, -3.2]]:
		c.cilindro(0.3, 0.22, 0.44, "intonaco", Color("c8704a"), Arredi.T(Vector3(q[0], 0.22, q[1])), 10)
		for k in 7:
			c.sfera(0.17, "tela", Citta.FOGLIA.darkened(0.1 * (k % 2)), Arredi.T(Vector3(q[0] + cos(k * 0.9) * 0.18, 0.56, q[1] + sin(k * 0.9) * 0.14)), 6)
			c.sfera(0.09, "tela", Citta.FIORI[(k + int(q[0] + 30)) % 5], Arredi.T(Vector3(q[0] + cos(k * 0.9 + 0.4) * 0.24, 0.7, q[1] + 0.08 + sin(k * 0.9) * 0.14)), 6)
	Arredi.festone(c, Vector3(-9.4, 4.6, -3.0), Vector3(-4.6, 4.2, -3.2), 9, 0.7, false)
	Arredi.festone(c, Vector3(5.9, 5.4, -4.8), Vector3(12.4, 4.4, -2.4), 12, 0.9, false)

## L'ombrello, lo scoglio e le corna.
func _bandiera(p: Vector3, h: float) -> void:
	drappo(c, p, h)

static func drappo(d: Costruttore, p: Vector3, h: float, k := 1.0) -> void:
	d.cilindro(0.06 * k, 0.08 * k, h, "legno", Color("f4ecd8"), Arredi.T(p + Vector3(0, h * 0.5, 0)), 8)
	d.sfera(0.12 * k, "metallo", Color("f0c850"), Arredi.T(p + Vector3(0, h, 0)), 8)
	var o := p + Vector3(0, h - 0.7 * k, 0)
	for i in 8:
		d.scatola(Vector3(0.25, 1.2, 0.04) * k, "tela", Color("3f8ab8") if i < 7 else Color("f4ecd8"), Arredi.T(o + Vector3((0.16 + i * 0.24) * k, -0.02 * i * k, sin(i * 0.9) * 0.06 * k), Vector3(0, cos(i * 0.9) * 0.25, 0)))
	var m := o + Vector3(1.0 * k, -0.05 * k, 0.12 * k)
	for i in 7:   # la cupola dell'ombrello
		var a := PI * (i + 0.5) / 7.0
		d.scatola(Vector3(0.09, 0.3 * sin(a) + 0.06, 0.03) * k, "tela", Color("f4ecd8") if i % 2 else Color("d8604c"), Arredi.T(m + Vector3(cos(a) * 0.32, 0.14 * sin(a) + 0.04, 0) * k))
	d.scatola(Vector3(0.04, 0.42, 0.03) * k, "legno", Color("f4ecd8"), Arredi.T(m + Vector3(0, -0.16, 0) * k))
	d.scatola(Vector3(0.6, 0.12, 0.03) * k, "pietra", Color("8a7a70"), Arredi.T(m + Vector3(0, -0.4, 0) * k))
	for s: float in [-1.0, 1.0]:
		d.tratto(m + Vector3(s * 0.12, -0.34, 0.02) * k, m + Vector3(s * 0.3, -0.12, 0.02) * k, 0.045 * k, 0.015 * k, "tela", Color("f0d890"), 5)

## Il molo: assi, pali altissimi, e le barche appese dove prima galleggiavano.
func _molo() -> void:
	c.zona = 30
	for i in 29:
		c.scatola(Vector3(0.6, 0.16, 7.0), "assi", Color("b88a5c").darkened(fposmod(i * 0.37, 0.16)), Arredi.T(Vector3(9.3 + i * 0.62, -0.08, 1.2), Vector3(0, 0, 0)))
	for s: float in [-2.1, 4.5]:
		c.scatola(Vector3(18.0, 0.3, 0.3), "legno", Arredi.TRAVE, Arredi.T(Vector3(18.0, -0.3, s)))
	c.zona = 31
	for i in 7:
		var x := 9.8 + i * 2.8
		for z: float in [-2.2, 4.6]:
			c.cilindro(0.24, 0.3, 12.0, "legno", Arredi.TRAVE.lerp(Color("4a5a50"), 0.25), Arredi.T(Vector3(x, -5.1 if z > 0 else -5.3, z)), 9)
			for k in 5:
				c.sfera(0.13, "vetro", Color("2a2f50"), Arredi.T(Vector3(x + cos(k * 1.3) * 0.24, -1.7 - k * 0.32, z + absf(sin(k * 1.3)) * 0.24)), 6)
		if i < 6:
			c.tratto(Vector3(x, -1.0, 4.6), Vector3(x + 2.8, -5.0, 4.6), 0.09, 0.09, "legno", Arredi.TRAVE, 6)
	for q: Array in [[9.8, 25.8, 4.75], [9.8, 18.0, -2.3]]:   # la corda, dal lato del vuoto
		var x: float = q[0]
		while x < q[1]:
			c.cilindro(0.07, 0.09, 0.9, "legno", Arredi.TRAVE, Arredi.T(Vector3(x, 0.45, q[2])), 7)
			if x + 2.0 <= q[1]:
				var a := Vector3(x, 0.8, q[2])
				var b := Vector3(x + 2.0, 0.8, q[2])
				var m := (a + b) * 0.5 - Vector3(0, 0.2, 0)
				c.tratto(a, m, 0.03, 0.03, "tela", Arredi.CORDA, 5)
				c.tratto(m, b, 0.03, 0.03, "tela", Arredi.CORDA, 5)
			x += 2.0
	c.blocca(Vector2(18.0, 5.4), Vector2(9.2, 0.8))
	c.blocca(Vector2(17.6, -2.9), Vector2(8.4, 0.8))
	# le gru, e le barche che pendono
	for q: Array in [[11.4, Arredi.ROSSO, 0.10], [15.4, Color("3f8ab8"), -0.14]]:
		c.zona += 1
		var x: float = q[0]
		c.cilindro(0.12, 0.16, 4.4, "legno", Arredi.TRAVE, Arredi.T(Vector3(x - 1.5, 2.2, -2.5)), 8)
		c.tratto(Vector3(x - 1.5, 4.2, -2.5), Vector3(x + 1.7, 4.5, -3.6), 0.1, 0.08, "legno", Arredi.TRAVE, 7)
		c.tratto(Vector3(x - 1.5, 3.0, -2.5), Vector3(x - 0.2, 4.3, -3.0), 0.06, 0.06, "legno", Arredi.TRAVE, 6)
		var n := Node3D.new()
		var d := Costruttore.new()
		d.scafo(2.9, 1.1, 0.6, -0.5, q[1], Arredi.T(Vector3(0, -3.0, 0)))
		d.scatola(Vector3(0.5, 0.06, 0.9), "assi", Arredi.LEGNO, Arredi.T(Vector3(0, -2.85, 0)))
		d.tratto(Vector3.ZERO, Vector3(-1.2, -2.7, 0), 0.03, 0.03, "tela", Arredi.CORDA, 5)
		d.tratto(Vector3.ZERO, Vector3(1.2, -2.7, 0), 0.03, 0.03, "tela", Arredi.CORDA, 5)
		d.posa(n)
		n.position = Vector3(x + 0.9, 4.4, -3.4)
		n.rotation = Vector3(0, 0.25, q[2])
		add_child(n)
		_barche.append(n)
	# la pensilina e la panca dei quaranta cuscini
	c.zona = 36
	var o := Vector3(PANCA.x, 0, PANCA.y)
	for x: float in [-2.6, 0.0, 2.6]:
		c.scatola(Vector3(0.16, 2.6, 0.16), "legno", Citta.TRAVE, Arredi.T(o + Vector3(x, 1.3, -0.7)))
	c.scatola(Vector3(5.4, 1.7, 0.08), "assi", Color("5a9ab0"), Arredi.T(o + Vector3(0, 1.2, -0.72)))
	Citta.falda(c, Arredi.T(o + Vector3(0, 3.0, -0.2)), 6.0, 1.2, 0.5, Citta.TETTI[2], 5, false)
	c.scatola(Vector3(5.2, 0.12, 0.6), "assi", Arredi.LEGNO, Arredi.T(o + Vector3(0, 0.5, -0.3)))
	for x: float in [-2.4, 0.0, 2.4]:
		c.scatola(Vector3(0.14, 0.5, 0.5), "legno", Citta.TRAVE, Arredi.T(o + Vector3(x, 0.25, -0.3)))
	for i in 13:
		c.scatola(Vector3(0.34, 0.12, 0.42), "tela", Citta.FIORI[i % 5].lerp(Citta.TETTI[i % 5], 0.35), Arredi.T(o + Vector3(-2.36 + i * 0.393, 0.62, -0.28), Vector3(0, 0.1 * (i % 3 - 1), 0)))
	c.scatola(Vector3(1.9, 0.44, 0.08), "assi", Color("f4e6c8"), Arredi.T(o + Vector3(0, 2.4, 0.45)))
	insegna("Traghetto", o + Vector3(0, 2.4, 0.51), 40)
	c.blocca(Vector2(o.x, o.z - 0.4), Vector2(2.8, 0.6))
	c.scatola(Vector3(1.0, 1.3, 0.08), "assi", Color("f4e6c8"), Arredi.T(Vector3(16.0, 1.6, -1.72)))   # l'orario
	c.scatola(Vector3(0.12, 2.2, 0.12), "legno", Citta.TRAVE, Arredi.T(Vector3(16.0, 1.1, -1.8)))
	for i in 5:
		c.scatola(Vector3(0.7 - 0.1 * (i % 2), 0.05, 0.02), "tela", Arredi.TRAVE, Arredi.T(Vector3(16.0, 2.0 - i * 0.2, -1.67)))
	# la bitta con la cima arrotolata
	c.zona = 37
	var b := Vector3(24.6, 0, -1.2)
	c.cilindro(0.2, 0.26, 0.6, "metallo", Arredi.FERRO, Arredi.T(b + Vector3(0, 0.3, 0)), 12)
	c.cilindro(0.32, 0.26, 0.16, "metallo", Arredi.FERRO, Arredi.T(b + Vector3(0, 0.66, 0)), 12)
	for i in 4:
		c.anello(0.42 - i * 0.05, 0.56 - i * 0.05, "tela", Color("d8b888").darkened(0.06 * (i % 2)), Arredi.T(b + Vector3(-0.8, 0.05 + i * 0.07, 0.3)))
	c.blocca_tondo(Vector2(b.x, b.z), 0.35)
	c.blocca_tondo(Vector2(b.x - 0.8, b.z + 0.3), 0.5)
	for i in 7:   # la rampa che scende alla sabbia
		c.scatola(Vector3(0.6, 0.12, 2.4), "assi", Arredi.LEGNO.darkened(0.08 * (i % 2)), Arredi.T(Vector3(27.3 + i * 0.5, -0.3 - i * 0.36, 1.6), Vector3(0, 0, -0.6)))
	c.blocca(Vector2(27.0, 1.2), Vector2(0.8, 4.0))

func _process(dt: float) -> void:
	super(dt)
	_t += dt
	for i in _barche.size():   # si alza un filo di vento
		_barche[i].rotation.z = (0.10 if i == 0 else -0.14) + sin(_t * 0.9 + i * 2.0) * 0.05

func _comparsa(id: String, x: float, z: float, verso := "giu") -> void:
	metti(id, Vector2(x, z), verso)
	c.blocca_tondo(Vector2(x, z), 0.38)

func _gente() -> void:
	var tornate := Gioco.vale("ip_capre")
	persona("ottavio", Vector2(-13.6, 0.2), recita.bind("ip_ottavio"), "sx")
	persona("celeste", Vector2(0.4, -1.4), recita.bind("ip_celeste"), "giu")
	persona("assunta", Vector2(6.0, 0.4), recita.bind("ip_assunta"), "dx")
	persona("lello", Vector2(-3.2, 4.6), recita.bind("ip_lello"), "giu")
	persona("geremia", Vector2(18.2, -0.4), recita.bind("ip_geremia"), "giu")
	punto(Vector2(-17.3, -2.6), 1.6, "Leggi", recita.bind("ip_porta"), "", 2.2)
	punto(Vector2(3.2, 1.7), 2.1, "Leggi", recita.bind("ip_pozzo"), "", 2.4)
	punto(Vector2(13.4, -1.4), 1.6, "Guarda", recita.bind("ip_vista"), "", 1.6)
	punto(Vector2(16.0, -0.8), 1.8, "Leggi", recita.bind("ip_orario"), "", 2.4)
	punto(Vector2(24.2, -0.2), 1.4, "Guarda", recita.bind("ip_bitta"), "", 1.4)
	punto(Vector2(25.4, 2.4), 1.7, "Chiama", recita.bind("ip_chiama"), "!ip_capre", 1.4)
	punto(Vector2(-19.8, 3.0), 1.6, "Scendi", recita.bind("ip_uscita"), "", 1.4)
	for q: Array in [["abitante_f", -15.4, 4.8, "dx"], ["abitante", 7.4, 3.0, "sx"]]:
		_comparsa(q[0], q[1], q[2], q[3])
	if tornate:   # hanno ripreso servizio
		for q: Array in [["contessa", 1.9, -1.2], ["capra", 5.0, -2.2], ["capra_nera", 8.0, 1.2], ["capra", -7.0, 2.4], ["capra_nera", 12.0, 2.6]]:
			_comparsa(q[0], q[1], q[2], "sx")
	for q: Array in ([["capra", 9.6, 6.15, -6.0], ["capra_nera", -8.2, 4.9, -4.6]] if tornate else []):   # e i tetti
		var f := metti(q[0], Vector2(q[1], 0), "sx")
		f.position = Vector3(q[1], q[2], q[3])
	seguaci(["lina", "ulisse", "rocco", "sandro", "iride"])

# --- regia ---------------------------------------------------------------------

## Salgono dalla rampa, una dopo l'altra, senza fretta e senza paura.
func salgono() -> void:
	dialogo.nascondi()
	cam_fissa = Vector2(19.0, 1.4)
	var w := create_tween().set_parallel()
	for i in CAPRE.size():
		var q: Array = CAPRE[i]
		var f := metti(q[0], Vector2(27.0, 1.6), "sx")
		f.position.y = -2.2
		f.suona("cammina")
		_capre.append(f)
		w.tween_property(f, "position", Vector3(q[1], 0, q[2]), 1.5).set_delay(i * 0.22)
	Suoni.fx("tonfo", 1.3, 0.5)
	await w.finished
	for f in _capre:
		f.suona("fermo")
	cam_fissa = null

## Tutti in piazza, seduti in cerchio davanti al municipio.
func assemblea() -> void:
	dialogo.nascondi()
	await Gioco.velo(1.0, 0.4)
	for q: Array in [["ottavio", -2.4, -1.0, "dx"], ["celeste", -0.4, -1.8, "giu"], ["assunta", 2.8, 0.2, "sx"], ["lello", -3.6, 1.6, "dx"], ["geremia", 1.8, 1.8, "su"]]:
		_sposta(q[0], Vector2(q[1], q[2]), q[3])
	for q: Array in [["abitante", -5.0, 0.4, "dx"], ["cittadina", -5.4, 2.6, "dx"], ["abitante_f", -4.6, 3.8, "su"], ["pescivendola", -2.4, 4.4, "su"], ["cittadino", 4.4, -1.2, "sx"], ["abitante", 5.2, 1.2, "sx"], ["profugo", 0.6, 4.6, "su"]]:
		metti(q[0], Vector2(q[1], q[2]), q[3])
	pos = Vector2(-0.9, 1.4)
	nora.position = Vector3(pos.x, 0, pos.y)
	nora.verso = "su"
	for i in scia.size():
		scia[i] = pos
	for i in compagni.size():
		compagni[i].position = Vector3(-2.2 + i * 0.75, 0, 2.7 + 0.35 * (i % 2))
		compagni[i].verso = "su"
	cam_fissa = Vector2(-0.6, 1.0)
	_camera(1.0)
	await Gioco.velo(0.0, 0.5)
