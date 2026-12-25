extends Luogo
## La sala del Provveditore: un interno, con una finestra piena di faro.

func costruisci() -> void:
	limiti = Rect2(-6.6, -3.3, 13.2, 8.0)
	limiti_cam = Rect2(-2.4, -0.4, 4.8, 2.6)
	cam_dist = 13.4
	cam_pitch = 16.0
	cam_alza = 2.0
	if pos == Vector2.ZERO:
		pos = Vector2(0, 3.8)
	ambiente({"alto": Color("ffe8b8"), "mezzo": Color("ffe8b8"), "basso": Color("fff2d0"), "sole_col": Color("fff6dc"), "sole": Vector3(0, 0.1, -1), "stelle": 0.0, "ambiente": Color("f0d8c0"), "forza_ambiente": 0.7, "nebbia": Color("ffe8c0"), "luce": Color("fff0d0"), "forza": 0.9, "angolo": Vector3(-58, 16, 0), "da": 60.0, "a": 200.0})
	c.zona = 1
	for i in 15:
		for k in 13:
			c.scatola(Vector3(0.98, 0.2, 0.98), "assi", Color("8a5a40").lightened(0.07 if (i + k) % 2 else 0.0), Arredi.T(Vector3(-7.0 + i, -0.1, -4.0 + k)))
	c.scatola(Vector3(15.0, 0.1, 13.0), "legno", Color("4a2c24"), Arredi.T(Vector3(0, -0.2, 2.0)))
	# pareti con zoccolo e cornice
	for x: float in [-5.4, 5.4]:
		c.scatola(Vector3(4.0, 5.0, 0.3), "intonaco", Color("4f6f6a"), Arredi.T(Vector3(x, 2.5, -4.4)))
	c.scatola(Vector3(7.0, 1.0, 0.3), "intonaco", Color("4f6f6a"), Arredi.T(Vector3(0, 0.5, -4.4)))
	c.scatola(Vector3(7.0, 0.6, 0.3), "intonaco", Color("4f6f6a"), Arredi.T(Vector3(0, 4.7, -4.4)))
	for s: float in [-1.0, 1.0]:
		c.scatola(Vector3(0.3, 7.4, 13.4), "intonaco", Color("46625e"), Arredi.T(Vector3(s * 7.4, 3.7, 2.0)))
	# sopra la cornice: il fregio con una fila di fari, e le travi del soffitto
	c.scatola(Vector3(15.0, 2.4, 0.3), "intonaco", Color("3d5652"), Arredi.T(Vector3(0, 6.2, -4.4)))
	for i in 15:
		var x := -7.0 + i
		c.scatola(Vector3(0.2, 0.5, 0.06), "legno", Color("e8dcc0"), Arredi.T(Vector3(x, 4.75, -4.22)))
		c.sfera(0.1, "lume", Color("ffd060"), Arredi.T(Vector3(x, 5.08, -4.2)), 7)
	for x: float in [-6.0, -3.0, 0.0, 3.0, 6.0]:
		c.scatola(Vector3(0.34, 0.4, 8.0), "legno", Color("5a362c"), Arredi.T(Vector3(x, 5.75, -0.6)))
	c.scatola(Vector3(15.0, 0.12, 8.0), "assi", Color("7a4c3a"), Arredi.T(Vector3(0, 6.05, -0.6)))
	c.scatola(Vector3(15.0, 0.9, 0.1), "assi", Color("6a3f34"), Arredi.T(Vector3(0, 0.45, -4.2)))
	c.scatola(Vector3(15.0, 0.12, 0.2), "legno", Color("d8a848"), Arredi.T(Vector3(0, 0.96, -4.18)))
	c.scatola(Vector3(15.0, 0.16, 0.3), "legno", Color("d8a848"), Arredi.T(Vector3(0, 4.3, -4.2)))
	# la finestra: vetri che sono quasi solo luce, e il profilo del faro
	c.zona = 2
	c.scatola(Vector3(6.8, 3.5, 0.05), "vetro", Color("fff0c4"), Arredi.T(Vector3(0, 2.7, -4.6)))
	c.cilindro(0.5, 0.8, 3.4, "lume", Color("fffbe8"), Arredi.T(Vector3(1.2, 2.7, -4.56)), 14)
	for i in 5:
		c.scatola(Vector3(0.1, 3.5, 0.14), "legno", Color("6a3f34"), Arredi.T(Vector3(-3.4 + i * 1.7, 2.7, -4.36)))
	c.scatola(Vector3(6.9, 0.1, 0.14), "legno", Color("6a3f34"), Arredi.T(Vector3(0, 3.1, -4.36)))
	c.alone(Vector3(1.2, 3.0, -3.9), 7.0, Color(1, 0.92, 0.7, 0.5))
	for s: float in [-1.0, 1.0]:
		c.scatola(Vector3(0.9, 3.7, 0.16), "tela", Color("9a3a3a"), Arredi.T(Vector3(s * 3.8, 2.6, -4.1)))
	# il tappeto con dei rancori
	c.zona = 3
	c.scatola(Vector3(7.0, 0.04, 4.2), "tela", Color("8a2f38"), Arredi.T(Vector3(0, 0.02, 0.6)))
	c.scatola(Vector3(6.4, 0.05, 3.6), "tela", Color("c89a4a"), Arredi.T(Vector3(0, 0.02, 0.6)))
	c.scatola(Vector3(6.0, 0.06, 3.2), "tela", Color("7a2a34"), Arredi.T(Vector3(0, 0.02, 0.6)))
	# scrivania, carte, biscotti
	c.scatola(Vector3(3.2, 0.14, 1.2), "legno", Color("7a4a34"), Arredi.T(Vector3(0, 0.98, -1.2)))
	for s: float in [-1.0, 1.0]:
		c.scatola(Vector3(0.8, 0.94, 1.0), "assi", Color("6a3f30"), Arredi.T(Vector3(s * 1.1, 0.48, -1.2)))
	c.scatola(Vector3(1.4, 0.5, 0.08), "assi", Color("6a3f30"), Arredi.T(Vector3(0, 0.7, -0.72)))
	for i in 4:
		c.scatola(Vector3(0.42, 0.05 + i * 0.05, 0.55), "tela", Color("f4ead2"), Arredi.T(Vector3(-1.2 + i * 0.16, 1.1, -1.2 - i * 0.05), Vector3(0, i * 0.3, 0)))
	c.cilindro(0.3, 0.24, 0.08, "intonaco", Color("bfe0e4"), Arredi.T(Vector3(0.8, 1.1, -1.0)), 14)
	for i in 6:
		c.cilindro(0.08, 0.08, 0.05, "sabbia", Color("d89a50"), Arredi.T(Vector3(0.8 + cos(i * 1.05) * 0.15, 1.18, -1.0 + sin(i * 1.05) * 0.15)), 8)
	c.blocca(Vector2(0, -1.2), Vector2(1.7, 0.65))
	# la mappa delle Secche
	c.zona = 4
	c.scatola(Vector3(2.9, 2.0, 0.06), "tela", Color("ead9b0"), Arredi.T(Vector3(-5.3, 2.5, -4.16)))
	c.scatola(Vector3(3.1, 0.14, 0.12), "legno", Color("6a3f34"), Arredi.T(Vector3(-5.3, 3.54, -4.14)))
	c.scatola(Vector3(3.1, 0.14, 0.12), "legno", Color("6a3f34"), Arredi.T(Vector3(-5.3, 1.46, -4.14)))
	var g := RandomNumberGenerator.new()
	g.seed = 4
	for i in 12:
		var p := Vector3(-6.4 + (i % 4) * 0.72 + g.randf_range(-0.15, 0.15), 1.85 + (i / 4) * 0.58 + g.randf_range(-0.1, 0.1), -4.1)
		c.sfera(0.22, "tela", Color("9fb08a"), Arredi.T(p - Vector3(0, 0, 0.17)), 8)
		c.sfera(0.05, "lume", Color("ffd060"), Arredi.T(p + Vector3(0, 0.04, 0.05)), 6)
	# piedistallo con la pietra
	c.cilindro(0.34, 0.42, 1.0, "pietra", Color("e8dcc8"), Arredi.T(Vector3(4.6, 0.5, -1.8)), 12)
	c.cilindro(0.42, 0.36, 0.1, "pietra", Color("d8a848"), Arredi.T(Vector3(4.6, 1.02, -1.8)), 12)
	c.blocca_tondo(Vector2(4.6, -1.8), 0.45)
	c.sfera(0.24, "biolume", Color("c8b8ff"), Arredi.T(Vector3(4.6, 1.32, -1.8)), 6)
	c.alone(Vector3(4.6, 1.35, -1.6), 2.0, Color(0.75, 0.65, 1.0, 0.5))
	# scaffali
	for s: float in [-1.0, 1.0]:
		c.scatola(Vector3(0.5, 3.0, 3.0), "assi", Color("6a3f30"), Arredi.T(Vector3(s * 6.95, 1.5, 1.4)))
		for k in 3:
			for i in 9:
				c.scatola(Vector3(0.2, 0.55 + (i * 3 % 4) * 0.06, 0.22), "tela", [Arredi.ROSSO, Arredi.BLU, Arredi.VERDE, Arredi.OCRA, Color("e8dcc0")][(i + k) % 5], Arredi.T(Vector3(s * 6.65, 0.7 + k * 0.85, 0.2 + i * 0.29)))
		c.blocca(Vector2(s * 6.9, 1.4), Vector2(0.4, 1.6))
	for q: Vector2 in [Vector2(-4.4, 3.2), Vector2(4.4, 3.2)]:
		Arredi.globo(c, q.x, q.y, 0.0)
	persona("anselmo", Vector2(0, -2.4), recita.bind("anselmo"), "giu")
	gente.anselmo.fig.scale = Vector3.ONE * 1.02
	for x in punti:
		if x.get("chi", "") == "anselmo":
			x.r = 3.0
	metti("sandro", Vector2(2.6, -2.2), "sx")
	c.blocca_tondo(Vector2(2.6, -2.2), 0.4)
	punto(Vector2(4.6, -1.8), 1.8, "Guarda", recita.bind("pietra"), "", 2.0)
	punto(Vector2(-5.3, -3.4), 1.9, "Guarda", recita.bind("mappa_sala"), "", 3.2)
	punto(Vector2(3.4, -3.5), 1.7, "Guarda", recita.bind("finestra_sala"), "", 2.6)
	punto(Vector2(0, 4.6), 1.9, "Esci", recita.bind("sala_esci"), "", 1.4)
	seguaci(["lina", "ulisse", "rocco"])
	Suoni.musica("lanterna")
	if not Gioco.vale("sala_vista"):
		Gioco.segna("sala_vista")
		Gioco.dopo = "sala_inizio"
