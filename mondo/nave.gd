extends Luogo
## Un ponte al buio, in mare aperto. Intermezzo: non si comanda Nora.

func quota(_x: float, _z: float) -> float:
	return 0.0

func costruisci() -> void:
	var dopo := Gioco.vale("br_dorme")   # la seconda notte, nel capitolo 2
	eroe = "cala" if dopo else "ufficiale"
	limiti = Rect2(-9.6, -2.2, 19.4, 5.2)
	limiti_cam = Rect2(-5.0, 0.0, 10.0, 2.0)
	cam_dist = 14.0
	if pos == Vector2.ZERO:
		pos = Vector2(-8.0, 0.8)
	ambiente({"alto": Color("0a0f2c"), "mezzo": Color("1a2450"), "basso": Color("33457c"), "sole_col": Color("c8d4ff"), "sole": Vector3(0.35, 0.3, -1), "stelle": 1.3, "ambiente": Color("7c8cd0"), "forza_ambiente": 0.55, "nebbia": Color("1c2850"), "luce": Color("a4b8ff"), "forza": 0.7, "angolo": Vector3(-44, 34, 0), "da": 30.0, "a": 150.0})
	var a := Costruttore.acqua(self, Costruttore.assi(-30, 30, 1.2, 260), Costruttore.assi(-20, 10, 1.2, 260), func(_x: float, _z: float) -> float: return -4.0, 3)
	(get_node("Acqua") as Node3D).position.y = -2.4
	a.set_shader_parameter("quota", -2.4)
	a.set_shader_parameter("cielo", Color("4a62b0"))
	a.set_shader_parameter("basso", Color("16305a"))
	a.set_shader_parameter("fondo", Color("0a1636"))
	a.set_shader_parameter("schiuma", Color("8fa4e0"))
	c.zona = 1
	c.scafo(27.0, 9.6, 4.0, -1.0, Color("39406a"), Arredi.T(Vector3(0, -0.1, 0.4)))
	for i in 11:
		c.scatola(Vector3(22.0 - absf(i - 5) * 0.9, 0.16, 0.6), "assi", Color("5a5470").darkened(fposmod(i * 0.37, 0.15)), Arredi.T(Vector3(0, -0.08, -2.7 + i * 0.62)))
	# parapetto
	for s: float in [-3.0, 3.7]:
		c.scatola(Vector3(20.0, 0.12, 0.14), "legno", Color("6a5a6a"), Arredi.T(Vector3(0, 1.0 if s < 0 else 0.5, s)))
		for i in 14:
			c.scatola(Vector3(0.1, 1.0 if s < 0 else 0.5, 0.1), "legno", Color("4a4260"), Arredi.T(Vector3(-9.6 + i * 1.48, 0.5 if s < 0 else 0.25, s)))
	c.zona = 2
	for x: float in [-4.6, 5.0]:
		c.cilindro(0.2, 0.3, 13.0, "legno", Color("4a4260"), Arredi.T(Vector3(x, 6.4, -1.9)), 10)
		c.scatola(Vector3(6.4, 0.18, 0.18), "legno", Color("4a4260"), Arredi.T(Vector3(x, 6.6, -1.8)))
		c.scatola(Vector3(5.8, 3.0, 0.06), "tela", Color("3f4878"), Arredi.T(Vector3(x, 5.0, -1.74)))
		c.blocca_tondo(Vector2(x, -1.9), 0.35)
		for s: float in [-1.0, 1.0]:
			c.tratto(Vector3(x, 9.0, -1.9), Vector3(x + s * 3.4, 0.9, -2.9), 0.02, 0.02, "tela", Color("6a6a80"), 4)
	# la stufa: l'unica luce
	c.zona = 3
	var p := Vector3(0.4, 0, -1.2)
	c.cilindro(0.55, 0.62, 1.1, "metallo", Color("4a4650"), Arredi.T(p + Vector3(0, 0.55, 0)), 12)
	c.scatola(Vector3(0.46, 0.3, 0.1), "brace", Color("ff8a3c"), Arredi.T(p + Vector3(0, 0.5, 0.58)))
	c.cilindro(0.44, 0.36, 0.44, "metallo", Color("6a6670"), Arredi.T(p + Vector3(0, 1.32, 0)), 12)
	c.cilindro(0.46, 0.46, 0.06, "metallo", Color("85818c"), Arredi.T(p + Vector3(0, 1.56, 0)), 12)
	c.cilindro(0.09, 0.09, 2.2, "metallo", Color("4a4650"), Arredi.T(p + Vector3(0.45, 2.0, -0.2)), 8)
	c.alone(p + Vector3(0, 0.6, 0.8), 3.2, Color(1, 0.55, 0.25, 0.5))
	c.luce(p + Vector3(0, 0.9, 1.4), Color("ff9a50"), 2.8, 7.0)
	c.blocca_tondo(Vector2(p.x, p.z), 0.75)
	for q: Vector2 in [Vector2(-1.4, -1.6), Vector2(2.2, -1.5)]:
		Arredi.cassa(c, q.x, q.y, 0.0, 0.6, q.x)
	# la cassetta di mele, con chi ci dorme
	c.zona = 4
	var m := Vector3(-4.2, 0, 1.6)
	c.scatola(Vector3(1.3, 0.1, 0.8), "assi", Arredi.LEGNO, Arredi.T(m + Vector3(0, 0.1, 0)))
	for s: float in [-1.0, 1.0]:
		c.scatola(Vector3(1.3, 0.4, 0.07), "assi", Arredi.LEGNO, Arredi.T(m + Vector3(0, 0.25, s * 0.4)))
		c.scatola(Vector3(0.07, 0.4, 0.8), "assi", Arredi.LEGNO, Arredi.T(m + Vector3(s * 0.65, 0.25, 0)))
	c.scafo(1.1, 0.66, 0.34, 1.0, Color("4a5a9a"), Arredi.T(m + Vector3(0.1, 0.26, 0)))
	c.sfera(0.17, "tela", Color("e2b08a"), Arredi.T(m + Vector3(-0.42, 0.42, 0.02)))
	c.sfera(0.175, "tela", Color("5a4030"), Arredi.T(m + Vector3(-0.47, 0.46, -0.03)))
	c.blocca(Vector2(m.x, m.z), Vector2(0.7, 0.45))
	c.zona = 5
	for i in 7:
		Arredi.nave_muta(c, Vector3(-46 + i * 15.0, -2.6, -34.0 - (i * 5 % 4) * 9.0), 10.0, 0.3 - i * 0.08)
	if dopo:
		_seconda_notte()
		return
	persona("bambino", Vector2(-4.2, 1.6), recita.bind("nave_bambino"), "giu", "Guarda", "!nave_1", "baccala")
	gente.bambino.fig.visible = false
	persona("stufa", Vector2(0.4, -1.2), recita.bind("nave_stufa"), "giu", "Guarda", "!nave_2", "baccala")
	gente.stufa.fig.visible = false
	persona("berto", Vector2(-8.6, -1.2), recita.bind("nave_berto"), "su", "Parla", "!nave_3")
	persona("soldato", Vector2(8.0, -0.6), recita.bind("nave_vedetta"), "su")
	for q: Array in [[Vector2(-1.7, -0.5), "dx"], [Vector2(2.6, -0.4), "sx"], [Vector2(-6.4, 2.4), "dx"]]:
		metti("soldato", q[0], q[1])
		c.blocca_tondo(q[0], 0.4)
	Suoni.musica("silenzio")
	if not Gioco.vale("nave_inizio"):
		Gioco.dopo = "nave_inizio"

func _seconda_notte() -> void:
	persona("dottoressa", Vector2(1.8, -0.5), recita.bind("nave2_dottoressa"), "sx")
	c.zona = 6
	Arredi.barile(c, -3.0, -1.4, 0.0)
	c.scatola(Vector3(0.62, 0.06, 0.46), "tela", Color("f0e6cc"), Arredi.T(Vector3(-3.0, 0.88, -1.4), Vector3(0.1, 0.2, 0)))
	punto(Vector2(-3.0, -1.4), 1.8, "Leggi", recita.bind("nave2_lista"), "", 1.6)
	persona("berto", Vector2(-8.6, -1.2), recita.bind("nave2_berto"), "su")
	persona("soldato", Vector2(8.0, -0.6), recita.bind("nave2_vedetta"), "su")
	for q: Array in [[Vector2(-6.2, 2.4), "dx"], [Vector2(4.8, 2.2), "sx"]]:
		metti("soldato", q[0], q[1])
		c.blocca_tondo(q[0], 0.4)
	Suoni.musica("silenzio")
	if not Gioco.vale("nave2_inizio"):
		Gioco.dopo = "nave2_inizio"
