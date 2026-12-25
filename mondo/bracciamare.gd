extends Luogo
## Bracciamare: un paese di zattere, appoggiato dove si è fermata l'acqua. Di giorno colori e bucato, la sera un fuoco solo.

const PONTE := 0.42
const FUOCO := Vector2(0.6, 4.4)
var sera := false
var _n := FastNoiseLite.new()

func _init() -> void:
	_n.seed = 63
	_n.frequency = 0.02

func quota(_x: float, _z: float) -> float:
	return PONTE

func _fondo(x: float, z: float) -> float:
	return -0.3 + _n.get_noise_2d(x * 5.0, z * 5.0) * 0.5 - smoothstep(-10.0, -20.0, z) * 1.2

func costruisci() -> void:
	sera = Gioco.vale("nave_presa")
	limiti = Rect2(-17.0, -4.2, 37.6, 12.0)
	limiti_cam = Rect2(-11.0, 0.2, 25.0, 4.8)
	if pos == Vector2.ZERO:
		pos = Vector2(-15.2, 2.4)
	if sera:
		ambiente({"alto": Color("060a26"), "mezzo": Color("16244e"), "basso": Color("3a4a7c"), "sole_col": Color("c4d0ff"), "sole": Vector3(-0.35, 0.34, -1), "stelle": 1.7, "ambiente": Color("7080cc"), "forza_ambiente": 0.5, "nebbia": Color("1e2c58"), "luce": Color("94a8f4"), "forza": 0.5, "angolo": Vector3(-44, -32, 0)})
	else:
		ambiente({"alto": Color("3f7fb0"), "mezzo": Color("92c8cc"), "basso": Color("f4e8c4"), "sole_col": Color("fff4cc"), "sole": Vector3(-0.4, 0.24, -1), "stelle": 0.0, "ambiente": Color("c0d4dc"), "forza_ambiente": 0.9, "nebbia": Color("a8ccc8"), "luce": Color("ffe8bc"), "forza": 1.75, "angolo": Vector3(-42, -40, 0), "da": 26.0, "a": 100.0})
	Costruttore.distesa(self, Costruttore.assi(-20, 24, 0.7, 200), Costruttore.assi(-14, 12, 0.7, 200), _fondo, func(x: float, z: float, y: float) -> Color: return Color("6f8f88").lerp(Color("d8d4b0"), smoothstep(-0.5, 0.0, y + _n.get_noise_2d(x * 12.0, z * 12.0) * 0.1)), "sabbia", 5)
	var a := Costruttore.acqua(self, Costruttore.assi(-20, 24, 0.7, 200), Costruttore.assi(-14, 12, 0.7, 200), _fondo, 3)
	(get_node("Acqua") as Node3D).position.y = -0.22
	a.set_shader_parameter("quota", -0.22)
	a.set_shader_parameter("cielo", Color("4a62b0") if sera else Color("c4e4dc"))
	a.set_shader_parameter("basso", Color("1d4a6a") if sera else Color("4aaca8"))
	a.set_shader_parameter("fondo", Color("0c1c3c") if sera else Color("1f6480"))
	_zattere()
	_tende()
	_albero()
	_buonanotte()
	Arredi.polvere(self, Vector3(16, 2, 6), Vector3(1, 2, 2), Color(1, 0.95, 0.8, 0.5) if not sera else Color(0.8, 0.9, 1, 0.4), 45)
	if sera:
		_fuoco()
		_gente_sera()
	else:
		_gente_giorno()
	Suoni.musica("bracciamare_sera" if sera else "bracciamare")
	_arrivo()

func _arrivo() -> void:
	if not Gioco.vale("braccia_vista"):
		Gioco.segna("braccia_vista")
		cartello("Bracciamare", "Dove si è fermata l'acqua")
		Gioco.dopo = "braccia_inizio"

func _zattere() -> void:
	var g := RandomNumberGenerator.new()
	g.seed = 17
	for r in 4:
		for k in 8:
			c.zona = 10 + k / 2
			var p := Vector3(-16.0 + k * 5.0 + (r % 2) * 0.8, PONTE, -4.2 + r * 3.7)
			var ry := g.randf_range(-0.025, 0.025)
			var o := Arredi.T(p, Vector3(0, ry, 0))
			var tinta := Arredi.LEGNO.lerp(Color("c8a888"), g.randf()).darkened(g.randf() * 0.15)
			for i in 6:
				c.scatola(Vector3(4.75, 0.14, 0.55), "assi", tinta.darkened(fposmod(i * 0.37 + r * 0.2, 0.14)), o * Arredi.T(Vector3(0, -0.08, -1.47 + i * 0.59)))
			for q: float in [-1.9, 1.9]:
				c.scatola(Vector3(0.2, 0.2, 3.7), "legno", Arredi.TRAVE, o * Arredi.T(Vector3(q, -0.22, 0)))
			if r == 3:
				for i in 4:
					c.cilindro(0.34, 0.34, 1.0, "assi", Arredi.LEGNO, o * Arredi.T(Vector3(-1.7 + i * 1.14, -0.42, 1.7), Vector3(0, 0, PI / 2)), 10)
			# le corde fra una zattera e l'altra
			if k > 0:
				c.tratto(p + Vector3(-2.6, 0.02, 1.2), p + Vector3(-2.2, 0.02, 1.2), 0.05, 0.05, "tela", Arredi.CORDA)
	c.zona = 20
	for x in range(-17, 22, 4):
		c.cilindro(0.09, 0.11, 1.1, "legno", Arredi.TRAVE, Arredi.T(Vector3(x, 0.8, 8.3)), 7)
		if x < 19:
			var a := Vector3(x, 1.2, 8.3)
			var b := Vector3(x + 4, 1.2, 8.3)
			var m := (a + b) * 0.5 - Vector3(0, 0.35, 0)
			c.tratto(a, m, 0.03, 0.03, "tela", Arredi.CORDA, 5)
			c.tratto(m, b, 0.03, 0.03, "tela", Arredi.CORDA, 5)

func _tende() -> void:
	var tinte := [Color("d8604c"), Color("3f9a94"), Color("e0a040"), Color("8a5a9c"), Color("d8604c"), Color("4a7fb0")]
	for q: Array in [[-13.6, -3.6, 0], [-8.4, -4.0, 1], [4.8, -4.0, 2], [9.2, -4.4, 3]]:
		c.zona = 30 + int(q[2])
		Arredi.tenda(c, Vector3(q[0], PONTE, q[1]), 2.0, 3.3, tinte[q[2]])
		c.blocca_tondo(Vector2(q[0], q[1]), 1.9)
	c.zona = 36
	for i in 7:
		Arredi.tenda(c, Vector3(-19.0 + i * 5.6, PONTE - 0.2, -9.6 - (i % 3) * 2.4), 1.9, 3.0 + (i % 2) * 0.6, tinte[(i * 2 + 1) % 6])
		c.scatola(Vector3(5.0, 0.2, 5.0), "assi", Arredi.LEGNO, Arredi.T(Vector3(-19.0 + i * 5.6, PONTE - 0.3, -9.6 - (i % 3) * 2.4)))
	# bucato e pesci messi ad asciugare
	c.zona = 37
	Arredi.festone(c, Vector3(-12.0, 3.4, -2.4), Vector3(-2.0, 4.4, -2.0), 18, 0.8, false)
	Arredi.festone(c, Vector3(1.0, 4.4, -2.0), Vector3(10.0, 3.6, -2.8), 16, 0.8, false)
	for q: Vector2 in [Vector2(-10.6, 6.4), Vector2(10.6, 6.2)]:
		for s: float in [-1.0, 1.0]:
			c.cilindro(0.05, 0.07, 1.7, "legno", Arredi.TRAVE, Arredi.T(Vector3(q.x + s, PONTE + 0.85, q.y)), 6)
		c.scatola(Vector3(2.3, 0.06, 0.06), "legno", Arredi.TRAVE, Arredi.T(Vector3(q.x, PONTE + 1.6, q.y)))
		for i in 6:
			c.scafo(0.42, 0.12, 0.09, 1.0, Color("a8c0d0"), Arredi.T(Vector3(q.x - 0.85 + i * 0.34, PONTE + 1.32, q.y), Vector3(0, 0, PI / 2)))
		c.blocca(q, Vector2(1.1, 0.12))
	for q: Array in [[-15.4, -1.4], [7.4, -1.8], [6.7, -2.2], [-5.6, 7.0]]:
		Arredi.barile(c, q[0], q[1], PONTE)
	Arredi.cassa(c, 8.4, 7.0, PONTE, 0.8, 0.3)
	Arredi.cassa(c, -11.8, -1.8, PONTE, 0.7, -0.2)

## L'albero con la corda dei nodi, bianchi e neri.
func _albero() -> void:
	c.zona = 40
	var p := Vector3(-0.6, PONTE, -2.2)
	c.cilindro(0.2, 0.34, 7.6, "legno", Arredi.TRAVE, Arredi.T(p + Vector3(0, 3.8, 0)), 10)
	for i in 72:
		var a := i * TAU / 12.0
		var y := 0.5 + i * 0.045
		var q := p + Vector3(cos(a) * 0.44, y, sin(a) * 0.44)
		var b := a + TAU / 12.0
		c.tratto(q, p + Vector3(cos(b) * 0.44, y + 0.045, sin(b) * 0.44), 0.04, 0.04, "tela", Arredi.CORDA, 5)
		if i % 2 == 0:
			c.sfera(0.085, "tela", Color("f8f4e8") if i % 4 == 0 else Color("23202e"), Arredi.T(q + Vector3(cos(a), 0, sin(a)) * 0.05), 7)
	c.scatola(Vector3(2.0, 1.2, 0.04), "tela", Color("3f9a94"), Arredi.T(p + Vector3(1.1, 6.6, 0)))
	c.anello(0.2, 0.3, "tela", Color("f4e8c8"), Arredi.T(p + Vector3(1.1, 6.6, 0.03), Vector3(PI / 2, 0, 0)))
	c.blocca_tondo(Vector2(p.x, p.z), 0.55)

## Il traghetto di Dragan, incagliato e storto.
func _buonanotte() -> void:
	c.zona = 44
	var o := Arredi.T(Vector3(15.6, 3.5, -4.6), Vector3(0.1, 0.06, -0.09))
	c.scafo(13.0, 5.4, 3.6, -1.0, Color("a85a40"), o)
	c.scatola(Vector3(10.6, 0.14, 4.0), "assi", Arredi.LEGNO, o * Arredi.T(Vector3(0, 0.1, 0)))
	c.scatola(Vector3(3.6, 2.0, 2.6), "assi", Color("e8d8b4"), o * Arredi.T(Vector3(-2.2, 1.2, -0.4)))
	c.scatola(Vector3(4.0, 0.2, 3.0), "legno", Arredi.VERDE, o * Arredi.T(Vector3(-2.2, 2.3, -0.4)))
	for i in 3:
		c.scatola(Vector3(0.6, 0.6, 0.06), "tela", Color("3a4560"), o * Arredi.T(Vector3(-3.3 + i * 1.1, 1.4, 0.92)))
	c.cilindro(0.42, 0.5, 2.6, "metallo", Color("c25a44"), o * Arredi.T(Vector3(1.4, 1.6, -0.4), Vector3(0, 0, 0.12)), 12)
	c.cilindro(0.44, 0.44, 0.4, "metallo", Color("f1e6cc"), o * Arredi.T(Vector3(1.3, 2.4, -0.4), Vector3(0, 0, 0.12)), 12)
	c.cilindro(0.1, 0.16, 5.6, "legno", Arredi.TRAVE, o * Arredi.T(Vector3(3.8, 2.8, -0.3), Vector3(0, 0, -0.1)), 8)
	for i in 6:   # puntelli
		var x := 10.6 + i * 2.0
		c.tratto(Vector3(x, PONTE, -1.9), Vector3(x + 0.2, 2.2, -2.9), 0.08, 0.07, "legno", Arredi.TRAVE, 6)
	for i in 9:   # ammaccature
		c.cilindro(0.2 + 0.05 * (i % 3), 0.2, 0.04, "scafo", Color("7a4032"), Arredi.T(Vector3(10.8 + i * 0.95, 2.0 + (i * 7 % 4) * 0.4, -2.16 - 0.04 * (i % 2)), Vector3(PI / 2 - 0.4, 0, 0)), 9)
	c.scatola(Vector3(2.2, 0.5, 0.05), "assi", Color("f1e6cc"), Arredi.T(Vector3(15.4, 2.9, -1.86), Vector3(-0.28, 0, -0.06)))
	c.scafo(1.3, 0.8, 0.2, 1.0, Color("1c2430"), Arredi.T(Vector3(19.0, 1.7, -2.2), Vector3(PI / 2 - 0.3, 0, 0)))
	c.blocca(Vector2(15.6, -3.6), Vector2(6.0, 1.5))

func _gente_giorno() -> void:
	persona("marosa", Vector2(-3.4, -0.6), recita.bind("marosa"), "dx")
	punto(Vector2(-0.6, -1.5), 1.9, "Guarda", recita.bind("corda"), "", 2.4)
	persona("pepe", Vector2(3.6, 3.8), recita.bind("pepe"), "sx")
	persona("tessitrice", Vector2(-8.0, -0.8), recita.bind("tessitrice"), "giu")
	persona("nomade", Vector2(-11.6, 3.4), recita.bind("nomade"), "dx")
	persona("dragan", Vector2(13.0, 0.9), recita.bind("dragan"), "sx")
	punto(Vector2(10.8, -1.4), 1.6, "Guarda", recita.bind("nave_scafo"), "", 1.8)
	punto(Vector2(15.4, -1.4), 1.6, "Leggi", recita.bind("nave_targa"), "", 2.8)
	punto(Vector2(19.0, -1.4), 1.6, "Guarda", recita.bind("nave_stiva"), "", 1.8)
	var p := Vector2(-7.4, 5.4)
	c.zona = 50
	c.cilindro(0.05, 0.07, 1.9, "legno", Arredi.TRAVE, Arredi.T(Vector3(p.x, PONTE + 0.95, p.y)), 6)
	c.cilindro(0.1, 0.1, 0.34, "vetro", Color("5fae8a"), Arredi.T(Vector3(p.x + 0.2, PONTE + 1.45, p.y)), 8)
	c.blocca_tondo(p, 0.15)
	punto(p, 1.7, "Leggi", recita.bind("braccia_lettera"), "!lettera_restituita", 2.2)
	if not Gioco.vale("lettera_restituita"):
		c.alone(Vector3(p.x + 0.2, PONTE + 1.5, p.y + 0.2), 1.4, Color(0.7, 1, 0.8, 0.4))
	p = Vector2(6.4, 5.6)
	punto(p, 1.6, "Raccogli", recita.bind("braccia_perla"), "!braccia_perla", 0.7)
	if not Gioco.vale("braccia_perla"):
		c.sfera(0.12, "lume", Color("bfe8ff"), Arredi.T(Vector3(p.x, PONTE + 0.12, p.y)), 9)
		c.alone(Vector3(p.x, PONTE + 0.2, p.y + 0.2), 1.5, Color(0.6, 0.85, 1, 0.5))
	for q: Array in [["nomade", -13.8, 5.8, "dx"], ["tessitrice", 9.0, 2.6, "sx"], ["nomade", 7.6, 0.6, "dx"]]:
		metti(q[0], Vector2(q[1], q[2]), q[3])
		c.blocca_tondo(Vector2(q[1], q[2]), 0.4)
	_verso_isola()
	seguaci(["lina", "ulisse", "rocco", "sandro", "iride"])
	var b := metti("baccala", Vector2(11.2, 3.4), "sx", 0.8)
	b.name = "Baccala"
	b.suona("cappello" if Gioco.vale("reso") else "fermo")

## Il palo con la freccia, e in fondo lo scoglio con una città in cima.
func _verso_isola() -> void:
	c.zona = 54
	var p := Vector3(-14.6, PONTE, 7.0)
	c.cilindro(0.07, 0.09, 2.3, "legno", Arredi.TRAVE, Arredi.T(p + Vector3(0, 1.15, 0)), 7)
	c.scatola(Vector3(1.9, 0.5, 0.07), "assi", Color("f4e6c8"), Arredi.T(p + Vector3(-0.3, 1.95, 0.08)))
	c.scatola(Vector3(0.36, 0.36, 0.07), "assi", Color("f4e6c8"), Arredi.T(p + Vector3(-1.25, 1.95, 0.08), Vector3(0, 0, PI / 4)))
	insegna("Isola Piccola", p + Vector3(-0.3, 1.95, 0.13), 34)
	c.blocca_tondo(Vector2(p.x, p.z), 0.2)
	punto(Vector2(p.x, 6.4), 1.7, "Segui la freccia", recita.bind("ip_cartello"), "", 2.8)
	c.zona = 55
	var q := Vector3(-34.0, -1.0, -62.0)
	for i in 7:
		c.roccia(q + Vector3(-9.0 + i * 3.0, 1.5 + (i % 2), (i % 3) * 1.5), 5.0, Color("8f8a94"), i + 9, 1.3)
	for i in 12:
		var x := -9.0 + (i % 6) * 3.3 + (i / 6) * 1.6
		Citta.palazzo(c, q + Vector3(x, 6.0 + (i / 6) * 2.6 + sin((x + 9.0) / 18.0 * PI) * 1.5, 1.0 - (i / 6) * 3.4), 3.0, 3.0, 2 + i % 2, i, {"porta": false, "cieca": true, "fronte": i % 3 == 0, "accese": 0, "sfondo": true})

func _fuoco() -> void:
	c.zona = 52
	var p := Vector3(FUOCO.x, PONTE, FUOCO.y)
	c.cilindro(0.8, 0.9, 0.12, "pietra", Color("7a7880"), Arredi.T(p + Vector3(0, 0.06, 0)), 14)
	for i in 7:
		var a := i * TAU / 7
		c.tratto(p + Vector3(cos(a) * 0.45, 0.1, sin(a) * 0.45), p + Vector3(0, 0.65, 0), 0.08, 0.05, "brace" if i % 2 else "legno", Color("d8602a") if i % 2 else Arredi.TRAVE)
	c.alone(p + Vector3(0, 0.6, 0.5), 5.0, Color(1, 0.6, 0.3, 0.6))
	c.luce(p + Vector3(0, 1.2, 0.6), Color("ff9a50"), 4.0, 11.0)
	c.blocca_tondo(FUOCO, 0.9)
	Arredi.polvere(self, Vector3(0.4, 0.4, 0.4), p + Vector3(0, 0.8, 0), Color(1, 0.6, 0.25, 0.9), 26, 0.07).gravity = Vector3(0, 0.5, 0)
	for q: Vector2 in [Vector2(-12.0, 1.0), Vector2(13.0, 3.4)]:
		Arredi.lanterna(c, Vector3(q.x, PONTE + 0.2, q.y))
		c.luce(Vector3(q.x, PONTE + 0.6, q.y + 0.3), Color("ffb25a"), 1.8, 6.0)
		c.blocca_tondo(q, 0.2)

func _gente_sera() -> void:
	punto(FUOCO, 2.1, "Siediti", recita.bind("sera_fuoco"), "", 1.8)
	persona("iride", Vector2(-1.8, 5.6), recita.bind("sera_iride"), "dx")
	persona("pepe", Vector2(3.0, 5.8), recita.bind("sera_pepe"), "sx")
	persona("marosa", Vector2(-3.4, 1.4), recita.bind("sera_marosa"), "dx")
	persona("ulisse", Vector2(3.6, 2.4), recita.bind("sera_ulisse"), "sx")
	persona("lina", Vector2(-6.2, 4.4), recita.bind("sera_lina"), "dx")
	persona("rocco", Vector2(8.0, 4.4), recita.bind("sera_rocco"), "sx")
	persona("sandro", Vector2(-9.2, 1.2), recita.bind("sera_sandro"), "giu")
	persona("ada", Vector2(-13.4, 3.2), recita.bind("sera_ada"), "giu")
	persona("dragan", Vector2(11.0, 1.4), recita.bind("sera_dragan"), "sx")
	persona("oreste", Vector2(15.8, 0.6), recita.bind("sera_oreste"), "su")
	for q: Array in [["nomade", -0.8, 7.2, "dx"], ["tessitrice", 1.6, 7.0, "sx"]]:
		metti(q[0], Vector2(q[1], q[2]), q[3])
		c.blocca_tondo(Vector2(q[1], q[2]), 0.4)
	punto(Vector2(5.4, -1.9), 1.8, "Dormi", recita.bind("sera_dormi"), "oreste_bordo", 2.2)

## Il pellicano parte con il biglietto.
func parte_baccala() -> void:
	dialogo.nascondi()
	var f: Figura = get_node("Baccala")
	var da := f.position
	f.verso = "sx"
	Suoni.fx("tira", 1.4)
	var w := create_tween()
	w.tween_method(func(t: float) -> void: f.position = da + Vector3(-t * 9.0, t * t * 6.0 + absf(sin(t * 14.0)) * 0.25, -t * 3.0), 0.0, 1.0, 1.5)
	await w.finished
	f.visible = false

func viene_sera() -> void:
	dialogo.chiudi()
	Gioco.dopo = "br_sera"
	Gioco.vai("bracciamare", Vector2(5.4, 0.4))
	await mai
