extends Luogo
## Secca dei Pali: una distesa all'asciutto fra il villaggio e la città. Si percorre da sinistra a destra.

const POZZE := [Vector4(-19, -3.6, 3.4, 1.4), Vector4(-7.5, 1.4, 4.2, 2.6), Vector4(-1.0, 6.6, 3.0, 1.1), Vector4(6.0, -3.2, 3.6, 1.2), Vector4(18.6, 3.4, 2.8, 1.3), Vector4(26, -3.4, 3.6, 1.2)]
var _n := FastNoiseLite.new()

func _init() -> void:
	_n.seed = 71
	_n.frequency = 0.02

func quota(x: float, z: float) -> float:
	var h := 0.2 + _n.get_noise_2d(x * 4.0, z * 6.0) * 0.18 + sin(z * 3.2 + _n.get_noise_2d(x * 5.0, z * 5.0) * 5.0) * 0.025
	for p: Vector4 in POZZE:
		var d := Vector2((x - p.x) / p.z, (z - p.y) / p.w).length() + _n.get_noise_2d(x * 26.0, z * 26.0) * 0.22
		h -= smoothstep(1.12, 0.45, d) * (0.62 if p.x != -7.5 else 0.3)
	h -= smoothstep(-7.5, -13.0, z + _n.get_noise_2d(x * 7.0, 9.0) * 4.0) * 0.55
	h -= smoothstep(9.0, 14.0, z) * 1.6
	return h

func colore_suolo(x: float, z: float, y: float) -> Color:
	var k := _n.get_noise_2d(x * 9.0 + 50.0, z * 9.0) * 0.5 + 0.5
	var a := Color("ecd2a0").lerp(Color("fff0cc"), k)
	a = a.lerp(Color("a9ba84"), smoothstep(0.66, 0.84, _n.get_noise_2d(x * 14.0, z * 14.0 + 80.0) * 0.5 + 0.5) * 0.5)
	return Color("a08c74").lerp(a, smoothstep(-0.1, 0.18, y))

func costruisci() -> void:
	limiti = Rect2(-25.4, -4.4, 55.4, 12.0)
	limiti_cam = Rect2(-19, -0.4, 43, 5.4)
	if pos == Vector2.ZERO:
		pos = Vector2(-23.6, 2.4)
	ambiente({"alto": Color("5f86ac"), "mezzo": Color("b4ccd0"), "basso": Color("f6e4c2"), "sole_col": Color("fff4d8"), "sole": Vector3(0.45, 0.16, -1), "stelle": 0.0, "ambiente": Color("bccedc"), "forza_ambiente": 0.85, "nebbia": Color("ccd8d0"), "luce": Color("fff0d0"), "forza": 1.55, "angolo": Vector3(-40, 42, 0), "da": 22.0, "a": 95.0, "densita": 0.85})
	Costruttore.distesa(self, Costruttore.assi(-31, 36, 0.42, 200), Costruttore.assi(-16, 12, 0.42, 200), quota, colore_suolo, "sabbia", 7)
	var a := Costruttore.acqua(self, Costruttore.assi(-31, 36, 0.6, 200), Costruttore.assi(-16, 12, 0.6, 200), quota, 4)
	a.set_shader_parameter("cielo", Color("d4e2e2"))
	a.set_shader_parameter("basso", Color("5cb4ac"))
	a.set_shader_parameter("fondo", Color("2a6478"))
	var g := RandomNumberGenerator.new()
	g.seed = 14
	var zone := func(x: float) -> void: c.zona = 100 + int((x + 40.0) / 13.0)
	# la fila dei pali segna la via, e continua fino all'orizzonte
	for i in 9:
		var x := -21.0 + i * 6.0
		zone.call(x)
		Arredi.palo_secca(c, x, -1.6 - (i % 2) * 0.5, quota(x, -1.8), i)
	for i in 16:
		var x := -30.0 + i * 4.6
		var z := -13.0 - (i * 5 % 7) * 3.2
		c.zona = 90
		Arredi.palo_secca(c, x, z, quota(x, z), i + 20)
	for i in 26:
		var x := g.randf_range(-29, 33)
		var z := g.randf_range(-10, -5.2) if i % 3 else g.randf_range(8.2, 10.0)
		zone.call(x)
		var r := g.randf_range(0.3, 1.1) if z < 0 else g.randf_range(0.2, 0.5)
		c.roccia(Vector3(x, quota(x, z) + r * 0.15, z), r, Color("cdbfae").lightened(g.randf() * 0.12), i, 0.7)
		c.blocca_tondo(Vector2(x, z), r * 0.9)
	for i in 40:
		var x := g.randf_range(-28, 34)
		var z := g.randf_range(-6, 9)
		if absf(z - 2.2) < 1.3:
			continue
		zone.call(x)
		Arredi.alga(c, x, z, quota(x, z), g.randf_range(0.35, 0.9), Color("86a85e") if i % 4 else Color("b0688a"), i)
	for i in 70:
		var x := g.randf_range(-28, 34)
		var z := g.randf_range(-5, 9)
		zone.call(x)
		c.roccia(Vector3(x, quota(x, z), z), 0.05 + g.randf() * 0.13, Color("f8ecd8") if i % 2 else Color("a09a94"), i)
	for i in 5:
		zone.call(-26.0 + i * 13.0)
		Arredi.corallo(c, -26.0 + i * 13.0, 8.4, quota(-26.0 + i * 13.0, 8.4), 0.8, Color("ea8f7c"), i)
	_barca_ancorata()
	_carena()
	_strada()
	_citta_lontana()
	_cose()
	Arredi.polvere(self, Vector3(28, 2, 6), Vector3(3, 2, 2), Color(1, 1, 0.94, 0.55), 50, 0.05)
	seguaci(["lina", "ulisse"] + (["rocco"] if Gioco.vale("rocco") else []))
	Suoni.musica("fondale")
	if not Gioco.vale("secca_vista"):
		Gioco.segna("secca_vista")
		cartello("Secca dei Pali", "Mezza giornata all'asciutto")
		Gioco.dopo = "secca_inizio"

func _barca_ancorata() -> void:
	c.zona = 80
	Arredi.barca(c, -28.0, 5.2, -0.1, 0.2)
	c.tratto(Vector3(-25.6, 1.4, 5.4), Vector3(-24.0, 0.1, 6.4), 0.03, 0.03, "tela", Arredi.CORDA)

func _carena() -> void:
	# lo scafo rovesciato su cui siede Rocco
	c.zona = 81
	c.scafo(5.4, 2.4, 1.3, 1.0, Color("7a6a66"), Arredi.T(Vector3(19.8, 0.0, 0.0), Vector3(0.05, 0.12, 0.04)))
	c.blocca(Vector2(19.8, 0.0), Vector2(2.7, 1.2), 0.12)

func _strada() -> void:
	c.zona = 82
	var g := RandomNumberGenerator.new()
	g.seed = 5
	for i in 13:
		for k in 3:
			if g.randf() < 0.16:
				continue
			var x := 9.4 + k * 1.02 + i * 0.12
			var z := 5.4 - i * 0.95
			c.scatola(Vector3(0.94, 0.24, 0.88), "pietra", Color("c0bfc6").darkened(g.randf() * 0.18), Arredi.T(Vector3(x, quota(x, z) + 0.02, z), Vector3(g.randf_range(-0.04, 0.04), g.randf_range(-0.05, 0.05), g.randf_range(-0.05, 0.05))))

func _citta_lontana() -> void:
	c.zona = 83
	var p := Vector3(46, 0, -46)
	for i in 26:
		var a := i * 0.62
		var r := 13.0 - i * 0.36
		Arredi.torre(c, p + Vector3(cos(a) * r, i * 0.42 - 1.0, sin(a) * r * 0.7), 3.0, 3.4 + (i * 7 % 4) * 0.7, Color("f2e4c8"), 0.0, i, false)
	c.cilindro(2.2, 3.4, 26.0, "pietra", Color("f6ecd8"), Arredi.T(p + Vector3(0, 13, 0)), 18)
	c.cilindro(2.0, 2.0, 3.0, "lume", Color("fff4d0"), Arredi.T(p + Vector3(0, 27.5, 0)), 14)
	c.cilindro(0.2, 2.9, 2.6, "scafo", Arredi.ROSSO, Arredi.T(p + Vector3(0, 30.4, 0)), 14)
	c.alone(p + Vector3(0, 27.5, 4), 30.0, Color(1.0, 0.92, 0.7, 0.9))

func _cose() -> void:
	c.zona = 84
	innesco(Rect2(-20.4, -5, 2.0, 14), "perle_spiega", "reso_orologio !perle_spiega")
	punto(Vector2(-15.0, -1.6), 1.9, "Leggi", recita.bind("palo_spento"), "", 2.4)
	if not Gioco.vale("secca1"):
		for p: Vector2 in [Vector2(-7.0, 0.4), Vector2(-5.6, 2.8)]:
			var f := metti("medusa", p, "sx", 0.9)
			f.mat.set_shader_parameter("acqua", 0.0)
	innesco(Rect2(-11.6, -5, 3.0, 14), "secca_scontro1", "!secca1")
	bottiglia(Vector2(-17.6, 5.8), "lettera_1", "conta_sale")
	bottiglia(Vector2(7.4, 5.9), "lettera_2", "strada")
	punto(Vector2(2.6, -3.4), 1.7, "Raccogli", recita.bind("chiave_L"), "!chiave_L", 0.8)
	if not Gioco.vale("chiave_L"):
		c.tratto(Vector3(2.4, 0.3, -3.4), Vector3(2.9, 0.42, -3.5), 0.05, 0.05, "metallo", Color("b06a44"))
		c.alone(Vector3(2.6, 0.5, -3.2), 1.4, Color(1, 0.8, 0.5, 0.4))
	# la nassa
	var n := Vector2(-3.4, 5.4)
	var y := quota(n.x, n.y)
	for i in 5:
		c.anello(0.36, 0.42, "legno", Arredi.CORDA, Arredi.T(Vector3(n.x - 0.5 + i * 0.25, y + 0.38, n.y), Vector3(0, 0, PI / 2)))
	for i in 8:
		var a := i * TAU / 8
		c.tratto(Vector3(n.x - 0.5, y + 0.38 + sin(a) * 0.4, n.y + cos(a) * 0.4), Vector3(n.x + 0.5, y + 0.38 + sin(a) * 0.4, n.y + cos(a) * 0.4), 0.025, 0.025, "legno", Arredi.CORDA, 4)
	c.blocca_tondo(n, 0.45)
	punto(n, 1.7, "Apri", recita.bind("scrigno_secca"), "!scrigno_secca", 1.1)
	punto(Vector2(11.2, 2.2), 1.9, "Guarda", recita.bind("strada_affiora"), "!strada_affiora", 0.8)
	if not Gioco.vale("rocco"):
		persona("rocco", Vector2(17.4, 1.9), func() -> void: await recita("rocco_ancora" if Gioco.vale("rocco_visto") else "rocco_incontro"), "dx")
		if Gioco.dopo != "rocco_dopo":
			innesco(Rect2(14.6, -5, 1.4, 14), "rocco_incontro", "!rocco_visto")
			innesco(Rect2(14.6, -5, 1.4, 14), "rocco_ancora", "rocco_visto !rocco")
	punto(Vector2(28.6, 2.2), 2.4, "Prosegui", recita.bind("secca_uscita"), "", 1.8)

func bottiglia(p: Vector2, scena: String, id: String) -> void:
	var y := quota(p.x, p.y)
	if id not in Gioco.lettere:
		c.cilindro(0.09, 0.09, 0.3, "vetro", Color("5fae8a"), Arredi.T(Vector3(p.x, y + 0.12, p.y), Vector3(1.2, 0.4, 0)), 8)
		c.alone(Vector3(p.x, y + 0.3, p.y + 0.2), 1.5, Color(0.7, 1, 0.8, 0.45))
	punto(p, 1.7, "Leggi", recita.bind(scena), "!lettera_" + id, 0.8)

func rocco_segue() -> void:
	gente.rocco.ingombro.c = Vector2.INF
	unisci_seguace("rocco")
