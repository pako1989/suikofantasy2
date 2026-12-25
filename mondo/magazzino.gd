extends Luogo
## Il Magazzino Nove: quattrocento brande in fila sotto ventidue lampade. Si comanda chi ha un numero addosso.

func costruisci() -> void:
	eroe = "cala"
	limiti = Rect2(-13.4, -2.8, 26.8, 8.4)
	limiti_cam = Rect2(-8.0, 0.2, 16.0, 2.4)
	cam_pitch = 15.0
	cam_dist = 14.4
	cam_alza = 2.0
	if pos == Vector2.ZERO:
		pos = Vector2(-4.0, 2.4)
	ambiente({"alto": Color("3a3224"), "mezzo": Color("5a4a34"), "basso": Color("6a5a40"), "sole_col": Color("6a5a40"), "sole": Vector3(0, -0.5, -1), "stelle": 0.0, "ambiente": Color("fff0d0"), "forza_ambiente": 0.95, "nebbia": Color("8a7450"), "luce": Color("fff4dc"), "forza": 1.1, "angolo": Vector3(-68, 14, 0), "da": 20.0, "a": 70.0})
	c.zona = 1
	for i in 15:
		for k in 6:
			c.scatola(Vector3(1.96, 0.2, 1.96), "pietra", Color("c8b898").darkened(fposmod(i * 0.41 + k * 0.23, 0.12)), Arredi.T(Vector3(-14.0 + i * 2.0, -0.1, -3.4 + k * 1.98)))
	c.scatola(Vector3(30.0, 0.1, 12.4), "pietra", Color("8a7c64"), Arredi.T(Vector3(0, -0.2, 1.4)))
	c.scatola(Vector3(30.0, 6.6, 0.4), "assi", Color("d8c8a4"), Arredi.T(Vector3(0, 3.3, -7.0)))
	for i in 8:
		c.scatola(Vector3(0.34, 6.6, 0.5), "legno", Arredi.TRAVE, Arredi.T(Vector3(-14.0 + i * 4.0, 3.3, -6.7)))
		c.scatola(Vector3(0.3, 0.3, 11.0), "legno", Arredi.TRAVE, Arredi.T(Vector3(-14.0 + i * 4.0, 6.0, -1.4)))
	c.scatola(Vector3(3.0, 1.6, 0.1), "tela", Color("f4ead2"), Arredi.T(Vector3(2.0, 4.3, -6.6)))
	c.cilindro(0.5, 0.5, 0.06, "tela", Color("9a2f38"), Arredi.T(Vector3(2.0, 4.3, -6.5), Vector3(PI / 2, 0, 0)), 20)
	c.cilindro(0.3, 0.3, 0.07, "tela", Color("f4ead2"), Arredi.T(Vector3(2.0, 4.4, -6.49), Vector3(PI / 2, 0, 0)), 20)
	c.zona = 2
	for s: float in [-1.0, 1.0]:
		c.scatola(Vector3(0.4, 6.6, 12.0), "assi", Color("c8b892"), Arredi.T(Vector3(s * 14.4, 3.3, -1.0)))
	# il portone, a destra
	c.scatola(Vector3(0.2, 4.0, 3.4), "assi", Color("7a2f34"), Arredi.T(Vector3(14.1, 2.0, 2.6)))
	c.scatola(Vector3(0.24, 0.24, 3.8), "legno", Arredi.TRAVE, Arredi.T(Vector3(14.0, 4.1, 2.6)))
	# le lampade: ventidue, in due file
	c.zona = 3
	for i in 11:
		for z: float in [-3.4, 1.0]:
			var p := Vector3(-13.0 + i * 2.6, 4.7, z)
			c.tratto(p, p + Vector3(0, 1.4, 0), 0.02, 0.02, "metallo", Arredi.FERRO, 4)
			c.cilindro(0.12, 0.42, 0.24, "metallo", Color("c8963c"), Arredi.T(p), 12)
			c.sfera(0.19, "lume", Color("fff4d8"), Arredi.T(p - Vector3(0, 0.2, 0)), 8)
			c.alone(p - Vector3(0, 0.2, -0.2), 2.0, Color(1, 0.92, 0.7, 0.45))
	for x: float in [-9.0, 0.0, 9.0]:
		c.luce(Vector3(x, 4.2, 0.0), Color("fff0d0"), 2.0, 11.0)
	_brande()
	_tavola()
	_gente()
	Suoni.musica("magazzino")
	if not Gioco.vale("mag_inizio"):
		cartello("Magazzino Nove", "Lanterna Prima. Notte, dicono")
		Gioco.dopo = "mag_inizio"

func _brande() -> void:
	var g := RandomNumberGenerator.new()
	g.seed = 7
	for r in 2:
		for i in 10:
			c.zona = 4 + r
			var p := Vector2(-12.4 + i * 2.75, -5.4 + r * 2.1)
			if r == 1 and i in [3, 6]:
				continue
			_branda(p, g.randf() < 0.7, g)
	for i in 5:
		var p := Vector2([-12.0, -9.4, 5.2, 8.0, 10.8][i], 5.2)
		_branda(p, i % 2 == 0, g)
	# la casa sotto le brande: coperte appese ai lati
	c.zona = 6
	for i in 3:
		c.scatola(Vector3(1.5, 0.62, 0.04), "tela", [Color("5a6a9a"), Color("9a5a4a"), Color("6a7a5a")][i], Arredi.T(Vector3(-9.6 + i * 1.7, 0.36, -2.3), Vector3(0, 0, 0.03 * (i - 1))))

func _branda(p: Vector2, piena: bool, g: RandomNumberGenerator) -> void:
	for a: float in [-0.75, 0.75]:
		for b: float in [-0.36, 0.36]:
			c.scatola(Vector3(0.07, 0.6, 0.07), "legno", Arredi.TRAVE, Arredi.T(Vector3(p.x + a, 0.3, p.y + b)))
	c.scatola(Vector3(1.7, 0.08, 0.84), "tela", Color("e8dcc0"), Arredi.T(Vector3(p.x, 0.56, p.y)))
	c.scatola(Vector3(0.3, 0.12, 0.6), "tela", Color("fbf4e4"), Arredi.T(Vector3(p.x - 0.64, 0.66, p.y)))
	if piena:
		var col: Color = [Color("6a7aa8"), Color("8a6a74"), Color("6f8a7a")][g.randi() % 3]
		c.scatola(Vector3(1.24, 0.2, 0.76), "tela", col, Arredi.T(Vector3(p.x + 0.2, 0.7, p.y)))
		c.sfera(0.17, "tela", [Color("5a4636"), Color("8a8490"), Color("3a3036")][g.randi() % 3], Arredi.T(Vector3(p.x - 0.62, 0.78, p.y)), 8)
	c.scatola(Vector3(0.26, 0.16, 0.02), "tela", Color("fffaf0"), Arredi.T(Vector3(p.x + 0.6, 0.42, p.y + 0.44)))
	c.blocca(p, Vector2(0.85, 0.45))

func _tavola() -> void:
	c.zona = 7
	Arredi.cassa(c, 0.0, 0.6, 0.0, 1.1, 0.0)
	Arredi.cassa(c, 1.05, 0.6, 0.0, 1.0, 0.1)
	for i in 4:
		c.cilindro(0.2, 0.15, 0.04, "intonaco", [Color("f6f2e8"), Color("bfe0e4")][i % 2], Arredi.T(Vector3(-0.3 + i * 0.44, 1.13 - 0.05 * float(i > 1), 0.6 + (0.2 if i % 2 else -0.15))), 14)
	for q: Array in [[12.6, -1.6, 0.9], [12.9, -0.6, 0.7]]:
		Arredi.cassa(c, q[0], q[1], 0.0, q[2], 0.3)

func _gente() -> void:
	persona("delia", Vector2(0.4, -0.8), recita.bind("mag_delia"), "giu")
	persona("elio", Vector2(-3.4, -1.6), recita.bind("mag_elio"), "su")
	persona("pia", Vector2(-7.9, -1.4), recita.bind("mag_bambini"), "giu")
	persona("nives", Vector2(10.4, 1.6), recita.bind("mag_nives"), "dx", "Parla", "", "dottoressa")
	if Gioco.vale("sl_specchi"):
		persona("fosco", Vector2(-6.0, 0.4), recita.bind("mag_fosco"), "su")
	persona("anselmo", Vector2(12.8, 2.6), func() -> void: pass, "sx", "", "mai")
	gente.anselmo.fig.visible = false
	gente.anselmo.ingombro.c = Vector2.INF
	for q: Array in [["esattore", 13.0, 4.2, "sx"], ["abitante", -11.4, 0.6, "dx"], ["abitante_f", -10.4, 1.2, "sx"], ["riparatore", 6.4, -1.4, "giu"], ["brando", 3.4, 2.8, "sx"], ["profugo", -1.6, 4.4, "su"]]:
		var f := metti(q[0], Vector2(q[1], q[2]), q[3])
		c.blocca_tondo(Vector2(q[1], q[2]), 0.4)
		if q[0] == "esattore":
			dorme(f)

func entra_anselmo() -> void:
	dialogo.nascondi()
	gente.anselmo.fig.visible = true
	await cammina("cala", Vector2(1.9, 1.9), 3.0)
	nora.verso = "dx"
	await cammina("anselmo", Vector2(3.9, 1.6), 2.6)
	gente.anselmo.fig.verso = "sx"
