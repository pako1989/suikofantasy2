extends Luogo
## L'officina sotto la diga: ogni attrezzo al suo posto, e un argano che gira da solo.

const ARGANO := Vector3(2.0, 0, -4.0)
var filo: Node3D
var ruota := 0.0

func costruisci() -> void:
	limiti = Rect2(-11.4, -2.6, 22.8, 8.4)
	limiti_cam = Rect2(-6.4, 0.2, 12.8, 2.6)
	cam_pitch = 14.0
	cam_dist = 14.6
	cam_alza = 2.4
	if pos == Vector2.ZERO:
		pos = Vector2(-9.4, 3.6)
	ambiente({"alto": Color("0a0e18"), "mezzo": Color("141c2a"), "basso": Color("202c3c"), "sole_col": Color("202c3c"), "sole": Vector3(0, -0.5, -1), "stelle": 0.0, "ambiente": Color("9aa8c0"), "forza_ambiente": 0.72, "nebbia": Color("182030"), "luce": Color("d8dcf0"), "forza": 0.7, "angolo": Vector3(-58, 22, 0), "da": 22.0, "a": 60.0})
	c.zona = 1
	for i in 13:
		for k in 5:
			c.scatola(Vector3(1.94, 0.2, 1.94), "metallo", Color("5e6874").darkened(fposmod(i * 0.41 + k * 0.23, 0.16)), Arredi.T(Vector3(-12.0 + i * 2.0, -0.1, -2.6 + k * 1.96)))
	c.scatola(Vector3(26.0, 0.1, 9.8), "metallo", Color("2a323c"), Arredi.T(Vector3(0, -0.2, 1.3)))
	var g := RandomNumberGenerator.new()
	g.seed = 5
	Arredi.parete_officina(c, -5.6, 13.0, g)
	c.zona = 3
	for s: float in [-1.0, 1.0]:   # i fianchi, con i tubi che vanno verso la diga
		for i in 6:
			c.scatola(Vector3(0.5, 7.0, 1.96), "metallo", Color("414d5e").darkened(fposmod(i * 0.31, 0.18)), Arredi.T(Vector3(s * 13.1, 2.4, -4.6 + i * 2.0)))
		for k in 2:
			c.cilindro(0.16, 0.16, 12.0, "metallo", Color("8a6a4a") if k else Color("6a7688"), Arredi.T(Vector3(s * 12.7, 3.4 + k * 0.5, 0.4), Vector3(PI / 2, 0, 0)), 10)
	c.zona = 4
	Arredi.argano(c, ARGANO, false)
	c.blocca(Vector2(ARGANO.x, ARGANO.z), Vector2(2.3, 1.4))
	filo = Node3D.new()
	add_child(filo)
	if not Gioco.vale("off_undici"):
		_filo_teso()
	# il banco con le teste, le minestre impilate
	c.zona = 5
	c.scatola(Vector3(5.0, 0.14, 1.0), "assi", Arredi.LEGNO, Arredi.T(Vector3(-5.6, 0.94, -3.4)))
	for x: float in [-7.8, -3.4]:
		c.scatola(Vector3(0.2, 0.9, 0.8), "legno", Arredi.TRAVE, Arredi.T(Vector3(x, 0.45, -3.4)))
	c.blocca(Vector2(-5.6, -3.4), Vector2(2.6, 0.6))
	for i in 10:
		var p := Vector3(-7.7 + i * 0.47, 1.2, -3.3)
		c.scatola(Vector3(0.32, 0.34, 0.3), "metallo", Color("8a8c92").lerp(Color("e8e8ec"), i / 9.0), Arredi.T(p, Vector3(0, 0, (0.34 - i * 0.036) * (1 if i % 2 else -1))))
		for s: float in [-0.07, 0.07]:
			c.sfera(0.04, "metallo", Color("2a3440"), Arredi.T(p + Vector3(s, 0.03, 0.16)), 5)
		c.scatola(Vector3(0.24, 0.14, 0.02), "tela", Color("f0e4c4"), Arredi.T(Vector3(p.x, 0.86, -2.88)))
	for i in 11:
		c.cilindro(0.24, 0.16, 0.08, "intonaco", Color("e0d8c8"), Arredi.T(Vector3(-10.4, 0.06 + i * 0.09, 1.4), Vector3(0.02 * (i % 3 - 1), 0, 0)), 12)
	c.blocca_tondo(Vector2(-10.4, 1.4), 0.35)
	c.zona = 6
	for q: Array in [[-10.6, -1.6, 0.9], [9.8, -1.4, 1.0], [10.6, -0.4, 0.7], [10.4, 4.6, 0.9]]:
		Arredi.cassa(c, q[0], q[1], 0.0, q[2], q[0])
	for x: float in [-6.0, 7.0]:
		c.cilindro(0.5, 0.2, 0.3, "metallo", Arredi.FERRO, Arredi.T(Vector3(x, 4.2, -1.6)), 12)
		c.sfera(0.16, "lume", Color("ffe8b0"), Arredi.T(Vector3(x, 4.0, -1.6)), 8)
		c.alone(Vector3(x, 4.0, -1.4), 2.4, Color(1, 0.86, 0.6, 0.45))
		c.luce(Vector3(x, 3.6, -0.8), Color("ffd8a0"), 2.4, 9.0)
	Arredi.polvere(self, Vector3(10, 3, 4), Vector3(0, 2, 0), Color(1, 0.88, 0.6, 0.5), 40, 0.04)
	_gente()
	Suoni.musica("officina")
	if not Gioco.vale("off_inizio"):
		Gioco.dopo = "off_inizio"

func _filo_teso() -> void:
	var k := Costruttore.new()
	for i in 7:
		k.anello(0.8, 0.9, "lume", Color("ffd97a"), Arredi.T(ARGANO + Vector3(-0.8 + i * 0.26, 3.0, 0), Vector3(0, 0, PI / 2)))
	k.tratto(ARGANO + Vector3(0, 3.2, 0.8), ARGANO + Vector3(1.4, 16.0, 0.4), 0.05, 0.05, "lume", Color("ffd97a"), 5)
	k.alone(ARGANO + Vector3(0, 3.2, 1.2), 5.0, Color(1, 0.85, 0.5, 0.5))
	k.luce(ARGANO + Vector3(0, 3.0, 2.0), Color("ffd97a"), 2.4, 8.0)
	k.posa(filo)

func _gente() -> void:
	seguaci(["cala", "lina", "iride", "rocco", "sandro"])
	punto(Vector2(-5.6, -2.4), 1.9, "Guarda", recita.bind("off_banco"), "", 1.9)
	punto(Vector2(-10.0, 1.4), 1.5, "Guarda", recita.bind("off_piatto"), "", 1.4)
	punto(Vector2(ARGANO.x, -2.0), 2.2, "Argano", _argano, "!off_undici", 3.0)
	var vinti := Gioco.vale("off_provini")
	for i in 5:
		var f := metti("provino", Vector2(5.2 + i * 1.15, -1.6 - 0.4 * (i % 2)) if vinti else Vector2([-1.4, 5.4, 6.8, 8.2, 9.0][i], [-3.2, -3.4, -2.6, -3.3, 0.2][i]), "sx")
		f.name = "Provino%d" % i
		if vinti:
			f.suona("ko")
	persona("riparatore", Vector2(5.0, 0.6), func() -> void: pass, "sx", "", "mai")
	persona("undici", Vector2(7.2, 0.2), func() -> void: pass, "sx", "", "mai")
	for id: String in ["riparatore", "undici"]:
		gente[id].fig.visible = Gioco.vale("off_teo")
		if not Gioco.vale("off_teo"):
			gente[id].ingombro.c = Vector2.INF

func _argano() -> void:
	await recita("off_ancora" if Gioco.vale("off_teo") else "off_provini_ancora" if Gioco.vale("off_provati") else "off_argano")

func entra_teo() -> void:
	dialogo.nascondi()
	var f: Figura = gente.riparatore.fig
	f.visible = true
	f.position = Vector3(10.4, 0, 1.6)
	cam_fissa = Vector2(3.4, 0.6)
	await cammina("riparatore", Vector2(5.0, 0.6), 2.2)
	f.verso = "sx"

func filo_salta() -> void:
	dialogo.nascondi()
	if Gioco.opzioni.lampi:
		await Gioco.velo(0.6, 0.08)
	filo.queue_free()
	Suoni.fx("schianto", 0.8)
	await Gioco.velo(0.0, 0.5)
