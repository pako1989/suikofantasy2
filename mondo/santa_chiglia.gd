extends Luogo
## Santa Chiglia: un villaggio di navi capovolte sulla spiaggia della Marea Lunga.

const POZZE := [Vector4(-3.6, 6.8, 2.9, 1.5), Vector4(5.6, 7.6, 3.6, 1.2), Vector4(-6.6, 3.9, 1.6, 0.9), Vector4(1.2, -0.75, 6.0, 1.25), Vector4(-12.6, 7.0, 2.2, 1.1), Vector4(13.4, 0.9, 1.8, 0.9)]
enum {TRAMONTO, FESTA, BUIO, MATTINA, VUOTO, CENA, DOMANI, RIFUGIO, SEDIA, PRIMAVERA}
const SEDUTI := [["orso", 12.2, 6.8], ["mirta", 10.9, 7.4], ["tino", 13.4, 7.2]]
var ora := TRAMONTO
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
	ora = PRIMAVERA if Gioco.vale("ep") else SEDIA if Gioco.vale("c4_cena") else RIFUGIO if Gioco.vale("c4_rifugio") else DOMANI if Gioco.vale("cap1") else CENA if Gioco.vale("tecla") else VUOTO if Gioco.vale("nave_fine") else MATTINA if Gioco.vale("notte_fine") else BUIO if Gioco.vale("dormito") else FESTA if Gioco.vale("campana") else TRAMONTO
	notte = ora in [FESTA, BUIO, CENA, SEDIA]
	limiti = Rect2(-15.4, -4.5, 31.4, 14.2)
	limiti_cam = Rect2(-9.5, -0.6, 19.0, 6.6)
	if pos == Vector2.ZERO:
		pos = Vector2(-10.6, 4.6)
	if ora == BUIO:
		ambiente({"alto": Color("060920"), "mezzo": Color("141d44"), "basso": Color("2c3c6c"), "sole_col": Color("a8b8f0"), "sole": Vector3(-0.35, 0.34, -1), "stelle": 1.4, "ambiente": Color("6c7ec8"), "forza_ambiente": 0.5, "nebbia": Color("1a2650"), "luce": Color("8ea4f4"), "forza": 0.5, "angolo": Vector3(-44, -32, 0)})
	elif ora in [MATTINA, DOMANI, RIFUGIO]:
		ambiente({"alto": Color("7f93ac"), "mezzo": Color("c2ccd0"), "basso": Color("f4e0cc"), "sole_col": Color("fff0dc"), "sole": Vector3(0.5, 0.08, -1), "stelle": 0.05, "ambiente": Color("c4cedc"), "forza_ambiente": 0.8, "nebbia": Color("ccd2d2"), "luce": Color("ffeedc"), "forza": 1.3, "angolo": Vector3(-34, 50, 0), "densita": 0.85})
	elif ora == PRIMAVERA:
		ambiente({"alto": Color("2f74c0"), "mezzo": Color("6eb4e4"), "basso": Color("c4e6ec"), "sole_col": Color("fffbe8"), "sole": Vector3(0.4, 0.5, -1), "stelle": 0.0, "ambiente": Color("d4e4ee"), "forza_ambiente": 0.85, "nebbia": Color("9cd0e4"), "luce": Color("fff0d0"), "forza": 1.45, "angolo": Vector3(-46, 40, 0), "densita": 0.7})
	elif ora == VUOTO:
		ambiente({"alto": Color("2a2f5c"), "mezzo": Color("8a5468"), "basso": Color("e09a70"), "sole_col": Color("ffcf9a"), "sole": Vector3(-0.42, 0.04, -1), "stelle": 0.35, "ambiente": Color("b4a4bc"), "forza_ambiente": 0.8, "nebbia": Color("9a7078"), "luce": Color("f0a078"), "forza": 1.5, "angolo": Vector3(-30, -62, 0)})
	elif notte:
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
	elif ora in [MATTINA, DOMANI, RIFUGIO]:
		a.set_shader_parameter("cielo", Color("dce4e4"))
		a.set_shader_parameter("basso", Color("6aa8a6"))
	elif ora == PRIMAVERA:
		a.set_shader_parameter("cielo", Color("a8dcf0"))
		a.set_shader_parameter("basso", Color("4ab0b0"))
	else:
		a.set_shader_parameter("cielo", Color("ff9d68"))
	var accese := ora not in [BUIO, VUOTO]
	Arredi.casa(c, -7.6, -3.6, 0.1, Arredi.BLU, 8.0, 4.8, 2.5, 1.95, 0.16, true, accese)
	Arredi.casa(c, 2.2, -5.6, 0.1, Arredi.ROSSO, 9.4, 5.2, 3.0, 2.4, 0.0, true, accese)
	Arredi.casa(c, 11.2, -3.2, 0.1, Arredi.VERDE, 7.4, 4.6, 2.4, 1.95, -0.3, true, accese)
	Arredi.casa(c, -14.2, 1.6, 0.1, Arredi.OCRA, 6.8, 4.4, 2.3, 1.9, 0.75, true, accese)
	Arredi.casa(c, -3.6, -12.4, 0.0, Arredi.VERDE, 7.4, 4.6, 2.4, 1.95, 0.1, false, accese)
	Arredi.casa(c, 9.6, -12.0, 0.0, Arredi.OCRA, 7.4, 4.6, 2.4, 1.95, -0.2, false, accese)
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
	if ora == VUOTO:
		_sigilli()
	for p: Vector2 in [Vector2(-5.4, -1.6), Vector2(7.4, -1.2), Vector2(-11.0, 2.6)]:
		c.cilindro(0.09, 0.14, 4.7, "legno", Arredi.TRAVE, Arredi.T(Vector3(p.x, 2.3, p.y)), 8)
		c.blocca_tondo(p, 0.15)
	Arredi.festone(c, Vector3(-5.4, 4.5, -1.6), Vector3(7.4, 4.5, -1.2), 20, 0.9, accese)
	Arredi.festone(c, Vector3(-5.4, 4.5, -1.6), Vector3(-11.0, 4.4, 2.6), 12, 0.7, accese)
	if accese:
		c.luce(Vector3(1.0, 3.2, -0.6), Color("ffbe70"), 1.4, 6.5)
	for q: Array in [[-4.3, -1.7], [8.0, -1.0], [8.7, -0.7], [-11.6, 5.2]]:
		Arredi.barile(c, q[0], q[1], 0.12)
	Arredi.cassa(c, 13.2, 1.9 + 0.6, 0.1, 0.9, 0.3)
	Arredi.cassa(c, 12.6, -0.2, 0.1, 0.8, -0.2)
	Arredi.cassa(c, -12.6, 4.6, 0.1, 0.7, 0.5)
	_tavola_di_zita()
	_molo()
	if Gioco.nome_barca() != "":
		_barca_di_beppe()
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
	Suoni.musica(["villaggio", "notte", "silenzio", "villaggio", "silenzio", "notte", "villaggio", "villaggio", "notte", "primavera"][ora])
	if ora == DOMANI and not Gioco.vale("c2"):
		Gioco.dopo = "c2_inizio"
	if ora == VUOTO and not Gioco.vale("ritorno_visto"):
		Gioco.dopo = "ritorno_inizio"
	if not Gioco.vale("arrivo"):
		Gioco.segna("arrivo")
		cartello("Santa Chiglia", "Arcipelago delle Secche. Diciotto anni dopo")
		Gioco.dopo = "apertura"

func _tavola_di_zita() -> void:
	var p := Vector3(-9.6, 0.15, -0.2)
	c.cilindro(0.75, 0.75, 0.08, "legno", Arredi.LEGNO, Arredi.T(p + Vector3(0, 0.78, 0)), 14)
	c.cilindro(0.1, 0.2, 0.78, "legno", Arredi.TRAVE, Arredi.T(p + Vector3(0, 0.39, 0)), 8)
	for s: float in [-1.0, 1.0]:
		if ora == VUOTO and s > 0:
			continue   # la sedia vuota l'hanno portata via
		c.cilindro(0.2, 0.16, 0.03, "intonaco", Color("f6f2e8"), Arredi.T(p + Vector3(s * 0.38, 0.84, 0.05)), 12)
		c.cilindro(0.06, 0.05, 0.14, "intonaco", Color("bfe0e4"), Arredi.T(p + Vector3(s * 0.24, 0.89, -0.3)), 8)
		c.scatola(Vector3(0.5, 0.08, 0.5), "legno", Arredi.LEGNO, Arredi.T(p + Vector3(s * 1.25, 0.5, 0)))
		c.scatola(Vector3(0.07, 0.75, 0.5), "legno", Arredi.TRAVE, Arredi.T(p + Vector3(s * 1.48, 0.85, 0)))
		for q: float in [-0.2, 0.2]:
			c.scatola(Vector3(0.06, 0.5, 0.06), "legno", Arredi.TRAVE, Arredi.T(p + Vector3(s * 1.25, 0.25, q)))
	c.cilindro(0.035, 0.04, 0.18, "intonaco", Color("f6f2e8"), Arredi.T(p + Vector3(0, 0.9, 0)), 6)
	c.sfera(0.045, "lume", Arredi.LUME, Arredi.T(p + Vector3(0, 1.03, 0)), 6)
	c.blocca(Vector2(p.x, p.z), Vector2(1.45, 0.6))

## La barca del porto, dopo che Nora le ha dato un nome: finalmente in acqua, anche se è una pozza.
func _barca_di_beppe() -> void:
	c.zona += 1
	var p := Vector3(5.9, -0.42, 8.9)
	Arredi.barchetta(c, p, -0.08, false)
	Arredi.nome_barca(self, p, -0.08).text = Gioco.nome_barca()
	c.blocca(Vector2(p.x, p.z), Vector2(2.4, 0.9))
	punto(Vector2(p.x, p.z - 1.4), 2.3, "Guarda", recita.bind("bp_barca"), "", 1.3)

func _molo() -> void:
	# la scala che scende al fondale
	c.zona += 1
	for i in 7:
		c.scatola(Vector3(1.0, 0.2, 2.4), "pietra", Arredi.PIETRA, Arredi.T(Vector3(16.0 + i * 0.75, 0.16 - i * 0.12, 5.2 - 2.0)))
	for s: float in [-1.35, 1.35]:
		c.cilindro(0.12, 0.16, 2.4, "legno", Arredi.TRAVE, Arredi.T(Vector3(15.6, 1.1, 3.2 + s)), 8)
	c.scatola(Vector3(0.16, 0.5, 2.9), "assi", Color("d8b070"), Arredi.T(Vector3(15.6, 2.35, 3.2)))
	Arredi.festone(c, Vector3(15.6, 2.2, 1.85), Vector3(15.6, 2.2, 4.55), 6, 0.25, false)

func _sigilli() -> void:
	c.zona += 1
	for q: Array in [[-7.6, -3.6, 4.8, 0.16, 1.55], [2.2, -5.6, 5.2, 0.0, 1.55], [11.2, -3.2, 4.6, -0.3, 1.5], [-14.2, 1.6, 4.4, 0.75, 1.5]]:
		var o := Arredi.T(Vector3(q[0], 0.1, q[1]), Vector3(0, q[3], 0))
		Arredi.sigillo(c, o * Vector3(0, q[4] - 0.2, q[2] * 0.37 + 0.2), q[3])

func _navi_mute() -> void:
	c.zona += 1
	for i in 9:
		Arredi.nave_muta(c, Vector3(-38 + i * 9.4, 0.4, -40.0 - (i * 5 % 4) * 6.0), 10.0, 0.4 - i * 0.1)

## Gli abitanti nelle ore del capitolo 1.
func _gente_buio() -> void:
	_navi_mute()
	persona("ulisse", Vector2(-3.0, 3.6), recita.bind("n_ulisse"), "dx")
	persona("lina", Vector2(3.6, 1.4), recita.bind("n_lina"), "su")
	persona("orso", Vector2(1.0, -1.9), recita.bind("n_orso"), "giu")
	persona("zita", Vector2(-9.6, 1.0), recita.bind("n_zita"), "giu")
	persona("mirta", Vector2(8.4, 4.0), recita.bind("n_mirta"), "sx", "Parla", "n_lina")
	persona("berto", Vector2(4.2, 6.4), func() -> void: pass, "dx", "", "mai", "soldato")
	persona("soldato", Vector2(-4.6, -2.0), recita.bind("n_soldato"), "su", "Ferma", "!n_soldato")
	for q: Array in [[12.4, 0.6, "sx"], [13.4, 1.2, "sx"], [14.6, 1.0, "su"], [9.0, -0.8, "su"], [-12.0, 3.8, "su"], [6.4, -1.2, "su"]]:
		metti("soldato", Vector2(q[0], q[1]), q[2])
		c.blocca_tondo(Vector2(q[0], q[1]), 0.4)
	_baccala(Vector2(-6.6, 6.7))

func _gente_mattina() -> void:
	persona("orso", Vector2(3.0, -2.1), recita.bind("m_orso"), "giu")
	persona("mirta", Vector2(7.4, 4.5), recita.bind("m_mirta"), "sx")
	persona("tino", Vector2(-3.4, 4.6), recita.bind("m_tino"), "dx")
	persona("zita", Vector2(-9.6, 1.0), recita.bind("m_zita"), "giu")
	persona("lina", Vector2(12.8, 4.9), recita.bind("m_lina"), "sx")
	metti("ulisse", Vector2(13.9, 5.8), "sx")
	c.blocca_tondo(Vector2(13.9, 5.8), 0.45)
	_baccala(Vector2(-6.6, 6.7))
	for q: Array in [[-7.4, -0.9], [2.3, -2.6], [10.6, -0.7], [-12.4, 3.1]]:
		c.scatola(Vector3(0.6, 0.2, 0.45), "tela", Color("4a5a9a"), Arredi.T(Vector3(q[0], 0.38, q[1]), Vector3(0, q[0], 0)))
		c.scatola(Vector3(0.6, 0.06, 0.46), "tela", Color("7f90c8"), Arredi.T(Vector3(q[0], 0.44, q[1]), Vector3(0, q[0], 0)))
	var p := Vector2(14.6, 2.3)
	punto(p, 1.8, "Raccogli", recita.bind("orologio"), "!orologio", 0.8)
	if not Gioco.vale("orologio"):
		c.cilindro(0.13, 0.13, 0.05, "metallo", Color("7fa890"), Arredi.T(Vector3(p.x, quota(p.x, p.y) + 0.1, p.y), Vector3(0.6, 0, 0.3)), 12)
		c.alone(Vector3(p.x, quota(p.x, p.y) + 0.25, p.y + 0.2), 1.4, Color(1, 0.9, 0.6, 0.5))

func _gente_vuoto() -> void:
	persona("zita", Vector2(-9.6, 1.0), recita.bind("r_zita"), "giu")
	punto(Vector2(2.2, -3.2), 1.9, "Leggi", recita.bind("porta_sigillo"), "", 2.4)
	punto(Vector2(-7.4, -1.2), 1.7, "Leggi", recita.bind("porta_sigillo"), "", 2.4)
	c.zona += 1
	Arredi.carro(c, 13.6, -0.4, 0.15, 0.2)
	Arredi.carro(c, 9.4, -0.6, 0.15, -0.15)
	if not Gioco.vale("esattori"):
		for q: Array in [["esattore", 6.4, 2.0], ["esattore", 6.2, 4.0], ["lampista", 7.6, 3.0]]:
			metti(q[0], Vector2(q[1], q[2]), "sx")
			c.blocca_tondo(Vector2(q[1], q[2]), 0.4)
	innesco(Rect2(3.4, -5, 1.6, 16), "prima_zita", "ritorno_visto !r_zita")
	innesco(Rect2(3.4, -5, 1.6, 16), "esattori", "ritorno_visto r_zita !esattori")
	innesco(Rect2(9.2, -5, 1.4, 16), "tecla", "esattori !tecla_visto")
	innesco(Rect2(9.2, -5, 1.4, 16), "tecla_ancora", "esattori tecla_visto !tecla")
	metti("tecla", Vector2(12.6, 3.6), "sx")
	c.blocca_tondo(Vector2(12.6, 3.6), 0.4)
	for q: Array in [["esattore", 14.4, 4.8], ["esattore", 14.6, 2.6]]:
		metti(q[0], Vector2(q[1], q[2]), "sx")
		c.blocca_tondo(Vector2(q[1], q[2]), 0.4)
	for q: Array in SEDUTI:
		metti(q[0], Vector2(q[1], q[2]), "sx")
		c.blocca_tondo(Vector2(q[1], q[2]), 0.4)
	seguaci(["lina", "ulisse", "rocco", "sandro"])

func _gente_cena() -> void:
	c.zona += 1
	# una tavola lunga fatta con le porte, e il fuoco
	c.scatola(Vector3(5.6, 0.12, 1.1), "assi", Arredi.LEGNO, Arredi.T(Vector3(-4.6, 0.95, 3.6)))
	for x: float in [-6.8, -4.6, -2.4]:
		c.scatola(Vector3(0.14, 0.9, 0.9), "legno", Arredi.TRAVE, Arredi.T(Vector3(x, 0.5, 3.6)))
	for i in 9:
		c.cilindro(0.19, 0.15, 0.04, "intonaco", [Color("f6f2e8"), Color("bfe0e4"), Color("e8c8a8")][i % 3], Arredi.T(Vector3(-7.0 + i * 0.6, 1.04, 3.6 + (0.28 if i % 2 else -0.28))), 12)
	for x: float in [-6.2, -3.2]:
		c.forma(Arredi._uovo(), "sabbia", Color("cf8f46"), Arredi.T(Vector3(x, 1.12, 3.6)))
		Arredi.lanterna(c, Vector3(x + 0.8, 1.24, 3.6))
	c.luce(Vector3(-4.6, 2.0, 4.2), Color("ffb860"), 2.2, 7.0)
	c.blocca(Vector2(-4.6, 3.6), Vector2(2.9, 0.6))
	var p := Vector3(2.6, 0.2, 3.4)
	for i in 7:
		var a := i * TAU / 7
		c.roccia(p + Vector3(cos(a) * 0.6, 0, sin(a) * 0.6), 0.2, Color("8a8490"), i)
		c.tratto(p + Vector3(cos(a) * 0.4, 0, sin(a) * 0.4), p + Vector3(0, 0.5, 0), 0.07, 0.05, "brace" if i % 2 else "legno", Color("d8602a") if i % 2 else Arredi.TRAVE)
	c.alone(p + Vector3(0, 0.5, 0.5), 4.0, Color(1, 0.6, 0.3, 0.6))
	c.luce(p + Vector3(0, 1.0, 0.6), Color("ff9a50"), 3.0, 8.0)
	c.blocca_tondo(Vector2(p.x, p.z), 0.8)
	Arredi.polvere(self, Vector3(0.4, 0.4, 0.4), p + Vector3(0, 0.7, 0), Color(1, 0.6, 0.25, 0.9), 24, 0.07).gravity = Vector3(0, 0.5, 0)
	persona("orso", Vector2(0.9, 1.5), recita.bind("cena_orso"), "giu")
	persona("rocco", Vector2(4.6, 2.4), recita.bind("cena_rocco"), "sx")
	persona("sandro", Vector2(4.2, 5.0), recita.bind("cena_sandro"), "sx")
	persona("mirta", Vector2(-1.0, 4.0), recita.bind("cena_mirta"), "sx")
	persona("ulisse", Vector2(1.0, 5.2), recita.bind("cena_ulisse"), "dx")
	persona("zita", Vector2(-9.6, 1.0), recita.bind("cena_zita"), "giu")
	persona("tino", Vector2(-4.4, 5.0), recita.bind("cena_tino"), "su")
	persona("lina", Vector2(-7.9, 5.0), recita.bind("cena_lina"), "dx")
	_baccala(Vector2(-6.6, 6.9), func() -> void: await recita("cena_baccala" if mancano(3) else "cena_baccala_2"))
	punto(Vector2(14.8, 3.2), 2.2, "Strada", recita.bind("riva"), "cena", 1.6)

## Il giorno dopo: capitolo 2.
func _gente_domani() -> void:
	persona("orso", Vector2(3.0, -2.1), recita.bind("c2_orso"), "giu")
	persona("mirta", Vector2(7.4, 4.5), recita.bind("c2_mirta"), "sx")
	persona("tino", Vector2(-3.4, 4.6), recita.bind("c2_tino"), "dx")
	persona("zita", Vector2(-9.6, 1.0), recita.bind("c2_zita"), "giu")
	persona("rocco", Vector2(10.6, 1.2), recita.bind("c2_rocco"), "dx")
	persona("sandro", Vector2(2.6, 1.4), recita.bind("c2_sandro"), "giu")
	persona("ulisse", Vector2(4.2, 6.4), recita.bind("c2_ulisse"), "dx")
	persona("lina", Vector2(12.8, 4.9), recita.bind("c2_lina"), "sx")
	var p := Vector2(-6.6, 6.7)
	c.cilindro(0.2, 0.24, 1.0, "legno", Arredi.TRAVE, Arredi.T(Vector3(p.x, 0.5, p.y)), 9)
	c.blocca_tondo(p, 0.3)

## Trentuno case e quattrocento persone: chi c'era e chi è arrivato.
func _gente_rifugio() -> void:
	persona("orso", Vector2(3.0, -2.1), recita.bind("sr_orso"), "giu")
	persona("brando", Vector2(4.4, -2.0), recita.bind("sr_orso"), "sx")
	persona("mirta", Vector2(7.0, 4.7), recita.bind("sr_mirta"), "dx")
	persona("berto", Vector2(8.7, 4.9), recita.bind("sr_mirta"), "sx")
	c.scatola(Vector3(1.3, 0.02, 0.8), "tela", Color("8a9a90"), Arredi.T(Vector3(7.85, 0.32, 5.0)))
	persona("tino", Vector2(-3.4, 4.6), recita.bind("sr_tino"), "dx")
	metti("pia", Vector2(-2.6, 5.0), "sx")
	c.blocca_tondo(Vector2(-2.6, 5.0), 0.35)
	persona("zita", Vector2(-9.6, 1.2), recita.bind("sr_zita"), "giu")
	persona("marosa", Vector2(2.4, 7.0), recita.bind("sr_marosa"), "sx")
	persona("iride", Vector2(3.6, 6.4), recita.bind("sr_marosa"), "sx")
	persona("nives", Vector2(-6.0, 0.9), recita.bind("sr_nives"), "giu", "Parla", "", "dottoressa")
	persona("rocco", Vector2(10.6, 1.2), recita.bind("sr_rocco"), "dx")
	persona("ulisse", Vector2(13.9, 5.8), recita.bind("sr_ulisse"), "sx")
	persona("dragan", Vector2(-10.9, 4.4), recita.bind("sr_dragan"), "dx")
	persona("dragan_la", Vector2(-9.8, 4.8), recita.bind("sr_dragan"), "sx")
	persona("salaia", Vector2(8.6, 0.4), recita.bind("sr_punta"), "giu")
	persona("lina", Vector2(-0.4, 2.6), recita.bind("sr_lina_l"), "giu")
	if Gioco.vale("cs_fatto"):
		persona("bice", Vector2(-11.4, 6.6), recita.bind("sr_bice"), "dx")
		for i in 6:   # la sbarra del casello, appoggiata su due casse
			c.scatola(Vector3(0.42, 0.14, 0.34), "assi", Color("c8483c") if i % 2 else Color("f8f0dc"), Arredi.T(Vector3(-12.4 + i * 0.42, 0.62, 7.7)))
		for x: float in [-12.2, -10.6]:
			Arredi.cassa(c, x, 7.7, 0.1, 0.46, 0.1)
	if Gioco.vale("ps_fatto"):   # lo sportello di tutte e due le rive
		var t := Vector2(5.4, 6.6)
		var yt := quota(t.x, t.y)
		c.scatola(Vector3(2.4, 0.1, 0.7), "assi", Color("4f7f9c"), Arredi.T(Vector3(t.x, yt + 0.72, t.y)))
		for x: float in [-0.8, 0.8]:
			Arredi.cassa(c, t.x + x, t.y, yt, 0.6, 0.0)
		persona("olimpia", t + Vector2(-0.55, -0.7), recita.bind("ps_due"), "giu")
		persona("olimpia_la", t + Vector2(0.55, -0.7), recita.bind("ps_due"), "giu")
		persona("remigio", t + Vector2(2.0, 0.2), recita.bind("ps_due"), "sx")
	if Gioco.vale("sandro_dentro"):
		persona("sandro", Vector2(2.4, 2.2), recita.bind("sr_sandro"), "sx")
	punto(Vector2(0.0, 8.6), 1.8, "Leggi", recita.bind("sr_lettera"), "!lettera_due_mani", 0.9)
	punto(Vector2(12.8, 7.6), 1.7, "Raccogli", recita.bind("sr_perla"), "!sr_perla", 0.8)
	c.zona += 1
	for q: Array in [["abitante", -13.0, 4.0, "dx"], ["abitante_f", -7.6, 5.0, "dx"], ["abitante", 5.8, 2.4, "sx"], ["profugo", -8.4, 1.6, "sx"], ["profuga", 12.4, 3.2, "su"], ["abitante_f", 1.2, -1.9, "dx"], ["milo", -4.6, 7.4, "dx"], ["abitante", 11.6, 5.2, "sx"], ["nico", -4.8, 5.8, "dx"]]:
		var f := metti(q[0], Vector2(q[1], q[2]), q[3])
		f.name = "%s%d" % [q[0], int(q[1] * 10)]
		c.blocca_tondo(Vector2(q[1], q[2]), 0.36)
	for q: Array in [[-13.6, 8.0, 1.7, "b8683e"], [9.8, 8.6, 1.6, "4f7f8a"], [-16.0, 5.4, 1.4, "8a7a4a"]]:
		Arredi.tenda(c, Vector3(q[0], quota(q[0], q[1]), q[1]), q[2], 2.4, Color(q[3]))
		c.blocca_tondo(Vector2(q[0], q[1]), q[2])
	for i in 14:   # scarpe in fila davanti alle case
		c.scatola(Vector3(0.14, 0.12, 0.3), "tela", [Color("5a3a2a"), Color("3a3a50"), Color("8a5a3a")][i % 3], Arredi.T(Vector3(-9.0 + (i % 7) * 0.34 + (10.4 if i > 6 else 0.0), 0.22, -1.2 - (1.0 if i > 6 else 0.0))))
	if not Gioco.vale("lettera_due_mani"):
		c.cilindro(0.07, 0.1, 0.36, "vetro", Color("bfe8d8"), Arredi.T(Vector3(0.0, 0.5, 8.7), Vector3(0, 0, 1.4)), 8)
	if not Gioco.vale("sr_perla"):
		c.sfera(0.1, "intonaco", Color("e8d8b0"), Arredi.T(Vector3(12.8, quota(12.8, 7.6) + 0.14, 7.6)))
		c.alone(Vector3(12.8, quota(12.8, 7.6) + 0.2, 7.7), 1.1, Color(1, 0.9, 0.6, 0.5))
	_baccala(Vector2(-6.6, 6.7), recita.bind("cena_baccala_2"))
	if not Gioco.vale("sr_inizio"):
		cartello("Santa Chiglia", "Trentuno case, quattrocento ospiti")
		Gioco.dopo = "sr_inizio"

## La tavola che comincia da Zita e finisce nell'acqua.
func _gente_sedia() -> void:
	c.zona += 1
	for i in 6:
		var x := -9.0 + i * 3.0
		c.scatola(Vector3(2.9, 0.12, 1.1), "assi", [Arredi.LEGNO, Color("5a90b0"), Arredi.OCRA, Arredi.LEGNO, Color("8a4a3a"), Arredi.VERDE][i], Arredi.T(Vector3(x, 0.95 - 0.02 * (i % 2), 3.4), Vector3(0, 0.02 * (i % 3 - 1), 0)))
		for s: float in [-1.2, 1.2]:
			c.scatola(Vector3(0.12, 0.9, 0.8), "legno", Arredi.TRAVE, Arredi.T(Vector3(x + s, 0.5, 3.4)))
		for k in 5:
			c.cilindro(0.18, 0.14, 0.04, "intonaco", [Color("f6f2e8"), Color("bfe0e4"), Color("e8c8a8")][(i + k) % 3], Arredi.T(Vector3(x - 1.2 + k * 0.6, 1.04, 3.4 + (0.3 if k % 2 else -0.3))), 12)
		if i % 2 == 0:
			Arredi.lanterna(c, Vector3(x + 0.8, 1.24, 3.4))
			c.luce(Vector3(x + 0.8, 2.0, 4.2), Color("ffb860"), 2.2, 7.0)
	c.blocca(Vector2(-1.5, 3.4), Vector2(9.0, 0.6))
	for q: Array in [["zita", -9.4, 2.4, "giu"], ["orso", -7.2, 2.4, "giu"], ["mirta", -5.2, 2.4, "giu"], ["berto", -4.2, 2.4, "giu"], ["delia", -0.6, 2.4, "giu"], ["elio", 0.6, 2.4, "giu"], ["brando", 4.4, 2.4, "giu"], ["tino", 2.0, 2.5, "giu"], ["pia", 2.8, 2.5, "giu"], ["marosa", 5.8, 2.4, "giu"],
			["dragan", -8.4, 4.5, "su"], ["dragan_la", -7.4, 4.5, "su"], ["gemma", 1.8, 4.5, "su"], ["ulisse", 3.0, 4.5, "su"], ["profugo", -2.6, 2.4, "giu"]]:
		var f := metti(q[0], Vector2(q[1], q[2]), q[3])
		f.name = "Tavola_" + q[0]
	persona("lina", Vector2(-2.6, 5.2), func() -> void: pass, "dx", "", "mai")
	persona("rocco", Vector2(-3.8, 5.4), func() -> void: pass, "dx", "", "mai")
	persona("cala", Vector2(-0.2, 6.2), func() -> void: pass, "dx", "", "mai")
	persona("teo", Vector2(5.6, 4.6), func() -> void: pass, "dx", "", "mai")
	persona("latta", Vector2(4.4, 5.2), func() -> void: pass, "dx", "", "mai")
	persona("riparatore", Vector2(7.8, 5.4), func() -> void: pass, "sx", "", "mai")
	Arredi.sedia(c, Arredi.T(Vector3(6.7, 0.16, 4.8), Vector3(0, 1.2, 0.09)))
	if not Gioco.vale("sedia_offerta"):
		Gioco.dopo = "sd_inizio"
	cam_fissa = Vector2(3.6, 4.6)

## Sei mesi dopo, due giorni di marea bassa: una tavola sola per due paesi.
func _gente_primavera() -> void:
	c.zona += 1
	for i in 4:
		_asse(-7.0 + i * 3.0, 3.4, i)
	c.blocca(Vector2(-2.5, 3.4), Vector2(6.0, 0.6))
	for q: Array in [["zita", -10.7, 1.7, "dx", "ep_zita"], ["zita_la", -11.5, 1.9, "dx", "ep_zita"], ["orso", 3.0, -2.1, "giu", "ep_orso"], ["brando", 4.4, -2.0, "sx", "ep_orso"], ["mirta", 7.2, 4.7, "dx", "ep_mirta"], ["berto", 8.3, 4.9, "sx", "ep_mirta"], ["ulisse", -2.8, 1.4, "dx", "ep_ulisse"], ["ada", -1.9, 1.5, "sx", "ep_ulisse"],
			["rocco", 10.6, 1.2, "dx", "ep_rocco"], ["falco", 11.5, 1.4, "sx", "ep_rocco"], ["gemma", -6.6, 1.2, "dx", "ep_gemma"], ["nives", -5.7, 1.1, "sx", "ep_gemma"], ["iride", 3.4, 7.2, "giu", "ep_iride"], ["marosa", 2.2, 7.4, "dx", "ep_iride"], ["dragan", -10.9, 4.6, "dx", "ep_dragan"], ["dragan_la", -9.8, 5.0, "sx", "ep_dragan"],
			["sandro", 8.9, 2.5, "dx", "ep_sandro"], ["tecla", 9.8, 2.7, "sx", "ep_sandro"], ["anselmo", -12.6, 6.6, "sx", "ep_anselmo"], ["diciassette", -13.5, 6.8, "dx", "ep_anselmo"], ["riparatore", 6.2, 0.6, "sx", "ep_teo"], ["teo", 5.3, 0.7, "dx", "ep_teo"], ["latta", 5.8, 1.5, "su", "ep_teo"], ["lina", 0.9, 1.2, "giu", "ep_lina"], ["lina_la", 1.8, 1.3, "sx", "ep_lina"],
			["delia", -5.6, 4.8, "su", "ep_delia"], ["elio", -4.4, 5.0, "sx", "ep_elio"], ["cala", 2.4, 4.9, "sx", "ep_cala"], ["tino", 13.4, 4.9, "sx", "ep_tino"], ["pia", 14.1, 5.2, "sx", "ep_tino"]]:
		persona(q[0], Vector2(q[1], q[2]), recita.bind(q[4]), q[3], "Parla", "", "dottoressa" if q[0] == "nives" else "")
	for q: Array in [["abitante", -8.4, 0.9, "dx"], ["abitante_f", 14.4, 1.0, "sx"], ["profugo", 12.2, 8.4, "dx"], ["profuga", -2.6, 7.0, "dx"], ["milo", -4.0, 7.6, "dx"], ["nico", -3.2, 7.9, "sx"], ["abitante", 5.6, -1.6, "sx"]]:
		var f := metti(q[0], Vector2(q[1], q[2]), q[3])
		f.name = "%s%d" % [q[0], int(q[1] * 10)]
		c.blocca_tondo(Vector2(q[1], q[2]), 0.36)
	for i in 9:   # le sedie portate da casa, arrivate prima dei proprietari
		Arredi.sedia(c, Arredi.T(Vector3(13.0 + (i % 3) * 0.8, 0.12, 7.2 + 0.8 * (i / 3)), Vector3(0, i * 1.3, 0)))
	_baccala(Vector2(-6.6, 6.9), recita.bind("ep_baccala"))
	punto(Vector2(-1.0, 4.3), 1.8, "A tavola", recita.bind("ep_tavolata"), "ep_inizio", 2.0)
	if not Gioco.vale("ep_inizio"):
		cartello("Santa Chiglia", "Sei mesi dopo")
		Gioco.dopo = "ep_inizio"

func _asse(x: float, z: float, i: int) -> void:
	c.scatola(Vector3(2.9, 0.12, 1.1), "assi", [Arredi.LEGNO, Color("5a90b0"), Arredi.OCRA, Color("8a4a3a"), Arredi.VERDE][i % 5], Arredi.T(Vector3(x, 0.95 - 0.02 * (i % 2), z), Vector3(0, 0.02 * (i % 3 - 1), 0)))
	for s: float in [-1.2, 1.2]:
		c.scatola(Vector3(0.12, 0.9, 0.8), "legno", Arredi.TRAVE, Arredi.T(Vector3(x + s, 0.5, z)))
	for k in 5:
		c.cilindro(0.18, 0.14, 0.04, "intonaco", [Color("f6f2e8"), Color("bfe0e4"), Color("e8c8a8")][(i + k) % 3], Arredi.T(Vector3(x - 1.2 + k * 0.6, 1.04, z + (0.3 if k % 2 else -0.3))), 12)
	if i % 2 == 0:
		c.forma(Arredi._uovo(), "sabbia", Color("cf8f46"), Arredi.T(Vector3(x + 0.4, 1.12, z)))
	else:
		c.cilindro(0.1, 0.12, 0.3, "vetro", Color("9ad0d8"), Arredi.T(Vector3(x + 0.3, 1.15, z)), 9)

## Tutti a tavola: due file, una di fronte all'altra.
func siedi_tutti() -> void:
	dialogo.nascondi()
	await Gioco.velo(1.0, 0.7)
	var dietro := ["zita", "zita_la", "orso", "brando", "mirta", "berto", "delia", "elio", "ulisse", "marosa", "rocco", "falco", "gemma"]
	for i in dietro.size():
		var f: Figura = gente[dietro[i]].fig
		f.position = Vector3(-8.0 + i * 0.9, suolo(Vector2(-8.0 + i * 0.9, 2.5)), 2.5)
		f.verso = "giu"
	var davanti := {"dragan": -8.0, "dragan_la": -7.2, "tino": -6.2, "pia": -5.5, "lina": -2.0, "lina_la": -1.2, "cala": 0.6, "teo": 1.6, "riparatore": 2.6, "latta": 3.5}
	for id: String in davanti:
		var f: Figura = gente[id].fig
		f.position = Vector3(davanti[id], suolo(Vector2(davanti[id], 4.6)), 4.6)
		f.verso = "su"
	pos = Vector2(-0.3, 4.6)
	nora.position = Vector3(pos.x, suolo(pos), pos.y)
	nora.verso = "su"
	cam_fissa = Vector2(-1.8, 3.8)
	for i in 40:
		_camera(1.0)
	Suoni.musica("nodo_finale")
	await Gioco.velo(0.0, 0.9)

func epilogo() -> void:
	dialogo.chiudi()
	Gioco.punto = Vector2.INF
	Gioco.chiudi_storia("nodo")
	await mai

func teo_via() -> void:
	dialogo.nascondi()
	Suoni.musica("silenzio")
	await cammina("riparatore", Vector2(8.2, 8.8), 1.8)
	await cammina("riparatore", Vector2(14.8, 9.4), 1.8)
	gente.riparatore.fig.visible = false

## Alla fine del capitolo 1 si possono avere solo le prime tre.
func pagine_perse(_fino := 3) -> void:
	await super(3)

## Cambia ora del giorno ricaricando il villaggio, e continua con un'altra scena.
func _nuova_ora(scena: String, p: Vector2) -> void:
	dialogo.chiudi()
	Gioco.dopo = scena
	Gioco.vai("santa_chiglia", p)
	await mai

func alba() -> void:
	await _nuova_ora("mattino", Vector2(-0.6, 4.4))

func sera() -> void:
	await _nuova_ora("dopo_tecla", Vector2(-0.6, 5.6))

func prepara_duello() -> void:
	dialogo.chiudi()
	Gioco.dopo = "duello_prima"
	Gioco.vai("strada")
	await mai

func _gente() -> void:
	if ora == BUIO:
		return _gente_buio()
	if ora == MATTINA:
		return _gente_mattina()
	if ora == VUOTO:
		return _gente_vuoto()
	if ora == CENA:
		return _gente_cena()
	if ora == DOMANI:
		return _gente_domani()
	if ora == RIFUGIO:
		return _gente_rifugio()
	if ora == SEDIA:
		return _gente_sedia()
	if ora == PRIMAVERA:
		return _gente_primavera()
	if notte:
		persona("orso", Vector2(-1.7, 3.4), recita.bind("festa_orso"), "dx")
		persona("mirta", Vector2(2.6, 4.5), recita.bind("festa_mirta"), "sx")
		persona("tino", Vector2(-0.9, 5.2), recita.bind("festa_tino"), "dx")
		persona("zita", Vector2(-9.6, 1.0), recita.bind("festa_zita"), "giu")
		persona("lina", Vector2(2.4, 2.4), recita.bind("festa_lina"), "sx")
		persona("ulisse", Vector2(4.2, 3.0), recita.bind("festa_ulisse"), "sx")
		_baccala(Vector2(-2.9, 4.6))
		if Gioco.nome_barca() != "":
			persona("beppe", Vector2(3.0, 7.6), recita.bind("bp_festa"), "dx")
			persona("pina", Vector2(2.2, 8.0), recita.bind("bp_festa"), "dx")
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

func _baccala(p: Vector2, fa := Callable()) -> void:
	c.cilindro(0.2, 0.24, 1.0, "legno", Arredi.TRAVE, Arredi.T(Vector3(p.x, 0.5, p.y)), 9)
	c.anello(0.18, 0.26, "tela", Arredi.CORDA, Arredi.T(Vector3(p.x, 0.75, p.y)))
	c.blocca_tondo(p, 0.3)
	var f := metti("baccala", p, "dx", 0.8)
	f.position.y = 1.0
	f.suona("cappello" if Gioco.vale("reso") else "fermo")
	f.name = "Baccala"
	punti.append({"pos": p, "r": 1.6, "testo": "Saluta", "fa": fa if fa.is_valid() else recita.bind("baccala"), "alto": 2.0})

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
	Gioco.segna("dormito")
	await _nuova_ora("risveglio", Vector2(-10.6, 4.6))

func _process(dt: float) -> void:
	super(dt)
	fascio.rotation.y += dt * 0.25
	if berretto and berretto.visible:
		berretto.rotation.y += dt
		berretto.position.y = sin(Time.get_ticks_msec() * 0.002) * 0.03
