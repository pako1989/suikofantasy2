extends Luogo
## L'archivio sotto il palazzo: diciannove inverni di lettere, e una macchina che rifà i conti da sola.

const MACCHINA := Vector2(6.4, -1.2)
var carte: Node3D

func costruisci() -> void:
	limiti = Rect2(-11.6, -2.4, 23.2, 7.6)
	limiti_cam = Rect2(-6.6, 0.2, 13.2, 2.4)
	cam_pitch = 14.0
	cam_dist = 14.2
	cam_alza = 2.3
	if pos == Vector2.ZERO:
		pos = Vector2(-9.6, 3.4)
	ambiente({"alto": Color("1a1016"), "mezzo": Color("2a1a1e"), "basso": Color("3a2626"), "sole_col": Color("3a2626"), "sole": Vector3(0, -0.5, -1), "stelle": 0.0, "ambiente": Color("d8b89c"), "forza_ambiente": 0.72, "nebbia": Color("2e1e20"), "luce": Color("ffe4bc"), "forza": 0.9, "angolo": Vector3(-44, 24, 0), "da": 22.0, "a": 80.0})
	c.zona = 1
	for i in 13:
		for k in 13:
			c.scatola(Vector3(1.96, 0.2, 0.94), "assi", Color("8a5f44").darkened(fposmod(i * 0.41 + k * 0.29, 0.18)), Arredi.T(Vector3(-12.0 + i * 2.0 + (0.5 if k % 2 else 0.0), -0.1, -3.6 + k * 0.96)))
	c.scatola(Vector3(27.0, 0.1, 14.0), "assi", Color("3a261e"), Arredi.T(Vector3(0, -0.2, 2.6)))
	var g := RandomNumberGenerator.new()
	g.seed = 19
	Arredi.scaffale(c, Vector3(0, 0, -4.2), 26.0, 7.8, g)
	c.zona = 2
	for s: float in [-1.0, 1.0]:
		Arredi.scaffale(c, Vector3(s * 12.4, 0, 0.0), 8.4, 6.4, g, -s * PI / 2)
	c.zona = 3
	for x: float in [-7.0, 0.0, 7.0]:
		c.cilindro(0.12, 0.5, 0.3, "metallo", Color("c8963c"), Arredi.T(Vector3(x, 4.6, 0.0)), 12)
		c.sfera(0.18, "lume", Color("ffe8b0"), Arredi.T(Vector3(x, 4.36, 0.0)), 8)
		c.tratto(Vector3(x, 4.7, 0.0), Vector3(x, 9.0, 0.0), 0.02, 0.02, "metallo", Arredi.FERRO, 4)
		c.alone(Vector3(x, 4.36, 0.2), 2.8, Color(1, 0.86, 0.6, 0.45))
		c.luce(Vector3(x, 3.9, 0.4), Color("ffd8a0"), 2.6, 9.0)
	_mobili(g)
	carte = Node3D.new()
	add_child(carte)
	var k := Costruttore.new()
	for i in 18:
		k.scatola(Vector3(0.34, 0.01, 0.26), "tela", Color("f4ead2"), Arredi.T(Vector3(g.randf_range(2.5, 10.0), g.randf_range(0.5, 5.4), g.randf_range(-2.8, 0.4)), Vector3(g.randf_range(-1, 1), g.randf() * TAU, g.randf_range(-1, 1))))
	k.posa(carte)
	Arredi.polvere(self, Vector3(11, 3, 4), Vector3(0, 2, 0), Color(1, 0.88, 0.6, 0.5), 40, 0.04)
	_gente()
	Suoni.musica("archivio")
	if not Gioco.vale("arc_inizio"):
		cartello("L'archivio sotto", "Lanterna Prima. Non aperto al pubblico")
		Gioco.dopo = "arc_inizio"

func _mobili(g: RandomNumberGenerator) -> void:
	c.zona = 4
	# il tavolo delle lettere
	c.scatola(Vector3(3.2, 0.12, 1.3), "assi", Arredi.LEGNO, Arredi.T(Vector3(-5.4, 0.94, 0.4)))
	for x: float in [-6.8, -4.0]:
		c.scatola(Vector3(0.16, 0.9, 1.1), "legno", Arredi.TRAVE, Arredi.T(Vector3(x, 0.45, 0.4)))
	c.blocca(Vector2(-5.4, 0.4), Vector2(1.7, 0.7))
	for i in 9:
		var h := g.randf_range(0.1, 0.4)
		c.scatola(Vector3(0.36, h, 0.26), "tela", Color("f4ead2").darkened(g.randf() * 0.1), Arredi.T(Vector3(-6.7 + (i % 5) * 0.62, 1.0 + h * 0.5, 0.12 + 0.5 * (i / 5)), Vector3(0, g.randf_range(-0.2, 0.2), 0)))
	c.cilindro(0.2, 0.2, 0.3, "metallo", Color("4f7fae"), Arredi.T(Vector3(-4.2, 1.15, 0.7)), 14)   # la scatola dei biscotti
	# il leggio del registro nero
	c.zona = 5
	c.cilindro(0.08, 0.2, 1.1, "legno", Arredi.TRAVE, Arredi.T(Vector3(-0.6, 0.55, -2.0)), 8)
	c.scatola(Vector3(0.9, 0.08, 0.6), "assi", Color("7a4a34"), Arredi.T(Vector3(-0.6, 1.15, -1.95), Vector3(0.4, 0, 0)))
	if not Gioco.vale("arc_registro"):
		c.scatola(Vector3(0.6, 0.08, 0.42), "tela", Color("2a2430"), Arredi.T(Vector3(-0.6, 1.24, -1.92), Vector3(0.4, 0, 0)))
		c.scatola(Vector3(0.08, 0.09, 0.43), "tela", Color("c8963c"), Arredi.T(Vector3(-0.42, 1.245, -1.92), Vector3(0.4, 0, 0)))
	c.blocca_tondo(Vector2(-0.6, -2.0), 0.4)
	# casse d'olio
	for q: Array in [[10.6, 3.2, 1.0], [10.8, 4.4, 0.8], [9.6, 4.4, 0.8]]:
		Arredi.cassa(c, q[0], q[1], 0.0, q[2], q[0])
	Arredi.barile(c, 9.4, 3.2, 0.0)
	# il cassetto senza etichetta, con la lampada da comodino spenta
	c.scatola(Vector3(0.9, 0.9, 0.7), "assi", Color("a8744a"), Arredi.T(Vector3(-10.6, 0.45, -1.6)))
	c.sfera(0.06, "metallo", Color("e0b44c"), Arredi.T(Vector3(-10.6, 0.6, -1.2)), 6)
	c.cilindro(0.1, 0.14, 0.22, "metallo", Color("c8963c"), Arredi.T(Vector3(-10.6, 1.0, -1.6)), 10)
	c.cilindro(0.12, 0.24, 0.24, "tela", Color("d8b8a0"), Arredi.T(Vector3(-10.6, 1.24, -1.6)), 12)
	c.blocca(Vector2(-10.6, -1.6), Vector2(0.55, 0.45))
	if not Gioco.vale("arc_perla"):
		c.sfera(0.1, "intonaco", Color("c8c0dc"), Arredi.T(Vector3(2.4, 0.12, 4.6)))
		c.alone(Vector3(2.4, 0.2, 4.7), 1.1, Color(0.8, 0.76, 1, 0.5))

func _gente() -> void:
	seguaci(["lina", "ulisse", "rocco", "iride"] + (["sandro"] if Gioco.vale("sandro_dentro") else []))
	var m := metti("contabile", MACCHINA, "sx", 0.95)
	m.name = "Contabile"
	c.blocca(MACCHINA, Vector2(1.7, 0.7))
	persona("tecla", Vector2(9.6, 1.4), func() -> void: pass, "sx", "", "mai")
	var c_e := Gioco.vale("arc_provato")
	gente.tecla.fig.visible = c_e
	if not c_e:
		gente.tecla.ingombro.c = Vector2.INF
	if Gioco.dopo == "arc_vince":
		m.suona("ko")
		carte.visible = false
	punto(Vector2(-5.4, 1.4), 1.9, "Leggi", recita.bind("arc_lettere"), "", 1.8)
	punto(Vector2(-0.6, -1.2), 1.7, "Registro", recita.bind("arc_registro"), "", 1.8)
	punto(Vector2(10.0, 2.6), 1.8, "Guarda", recita.bind("arc_olio"), "", 1.6)
	punto(Vector2(-10.6, -0.9), 1.7, "Apri", recita.bind("arc_prima"), "", 1.8)
	punto(Vector2(2.4, 4.6), 1.6, "Raccogli", recita.bind("arc_perla"), "!arc_perla", 0.8)
	punto(MACCHINA + Vector2(-0.6, 1.2), 2.2, "Macchina", func() -> void: await recita("arc_ancora" if Gioco.vale("arc_provato") else "arc_macchina"), "!arc_vinto", 3.4)

func entra_tecla() -> void:
	dialogo.nascondi()
	gente.tecla.fig.visible = true
	gente.tecla.fig.position = Vector3(11.0, 0, 1.8)
	cam_fissa = Vector2(5.6, 0.8)
	await cammina("tecla", Vector2(9.0, 1.4), 2.2)
	gente.tecla.fig.verso = "sx"

func _process(dt: float) -> void:
	super(dt)
	carte.position.y = sin(Time.get_ticks_msec() * 0.0009) * 0.12
	carte.rotation.y = sin(Time.get_ticks_msec() * 0.0004) * 0.04
