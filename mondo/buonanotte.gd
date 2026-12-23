extends Luogo
## Il ponte della Buonanotte, in mare di notte. Affollato, storto, con poche luci e molte voci.

var _nodo: Node3D

func quota(_x: float, _z: float) -> float:
	return 0.0

func costruisci() -> void:
	limiti = Rect2(-10.6, -2.2, 22.0, 5.6)
	limiti_cam = Rect2(-6.0, 0.2, 12.4, 1.8)
	cam_dist = 14.2
	if pos == Vector2.ZERO:
		pos = Vector2(1.2, 0.6)
	ambiente({"alto": Color("070b28"), "mezzo": Color("1a2656"), "basso": Color("43588e"), "sole_col": Color("d0dcff"), "sole": Vector3(-0.4, 0.32, -1), "stelle": 1.8, "ambiente": Color("8090d8"), "forza_ambiente": 0.6, "nebbia": Color("1e2c5c"), "luce": Color("a4b8ff"), "forza": 0.7, "angolo": Vector3(-44, -34, 0), "da": 30.0, "a": 160.0})
	var a := Costruttore.acqua(self, Costruttore.assi(-30, 34, 1.2, 260), Costruttore.assi(-20, 10, 1.2, 260), func(_x: float, _z: float) -> float: return -4.0, 3)
	(get_node("Acqua") as Node3D).position.y = -1.9
	a.set_shader_parameter("quota", -1.9)
	a.set_shader_parameter("cielo", Color("5a74c4"))
	a.set_shader_parameter("basso", Color("1a3a68"))
	a.set_shader_parameter("fondo", Color("0b1a40"))
	a.set_shader_parameter("schiuma", Color("a8bcec"))
	c.zona = 1
	c.scafo(30.0, 10.4, 3.6, -1.0, Color("a85a40"), Arredi.T(Vector3(0.4, -0.1, 0.5)))
	for i in 11:
		c.scatola(Vector3(23.4 - absf(i - 5) * 0.7, 0.16, 0.62), "assi", Arredi.LEGNO.darkened(fposmod(i * 0.37, 0.18)), Arredi.T(Vector3(0.4, -0.08, -2.7 + i * 0.64)))
	for s: float in [-3.0, 3.9]:
		c.scatola(Vector3(22.6, 0.12, 0.14), "legno", Arredi.TRAVE, Arredi.T(Vector3(0.4, 1.0 if s < 0 else 0.45, s)))
		for i in 16:
			c.scatola(Vector3(0.1, 1.0 if s < 0 else 0.45, 0.1), "legno", Arredi.TRAVE, Arredi.T(Vector3(-10.6 + i * 1.47, 0.5 if s < 0 else 0.22, s)))
	c.zona = 2
	# la cabina, dietro
	c.scatola(Vector3(5.6, 2.5, 1.8), "assi", Color("e8d8b4"), Arredi.T(Vector3(-4.6, 1.25, -4.0)))
	c.scatola(Vector3(6.2, 0.2, 2.4), "legno", Arredi.VERDE, Arredi.T(Vector3(-4.6, 2.6, -3.9)))
	for i in 3:
		c.scatola(Vector3(0.8, 0.8, 0.08), "vetro", Color("8a6a4a"), Arredi.T(Vector3(-6.2 + i * 1.6, 1.5, -3.06)))
	c.scatola(Vector3(2.6, 0.5, 0.06), "assi", Color("f1e6cc"), Arredi.T(Vector3(-4.6, 3.0, -2.8)))
	c.cilindro(0.5, 0.6, 3.6, "metallo", Color("c25a44"), Arredi.T(Vector3(-8.6, 2.6, -3.6), Vector3(0, 0, 0.08)), 14)
	c.cilindro(0.53, 0.53, 0.5, "metallo", Color("f1e6cc"), Arredi.T(Vector3(-8.7, 3.8, -3.6), Vector3(0, 0, 0.08)), 14)
	c.cilindro(0.17, 0.28, 11.0, "legno", Arredi.TRAVE, Arredi.T(Vector3(4.6, 5.4, -2.5), Vector3(0, 0, -0.05)), 10)
	c.scatola(Vector3(5.6, 0.16, 0.16), "legno", Arredi.TRAVE, Arredi.T(Vector3(4.8, 6.4, -2.4)))
	c.scatola(Vector3(5.0, 3.2, 0.06), "tela", Color("d8b890"), Arredi.T(Vector3(4.8, 4.7, -2.36)))
	c.scatola(Vector3(1.2, 1.0, 0.08), "tela", Color("7f90c8"), Arredi.T(Vector3(5.8, 4.4, -2.3), Vector3(0, 0, 0.1)))
	c.zona = 3
	for q: Array in [[7.6, -2.2, 0.7], [8.3, -2.4, 0.5]]:
		Arredi.cassa(c, q[0], q[1], 0.0, q[2], 0.2)
	Arredi.barile(c, -2.2, -2.3, 0.0)
	var p := Vector3(1.0, 0, -2.4)   # l'armadietto delle emergenze
	c.scatola(Vector3(1.0, 1.3, 0.5), "assi", Color("b0483c"), Arredi.T(p + Vector3(0, 0.65, 0)))
	c.scatola(Vector3(0.7, 0.16, 0.04), "tela", Color("f4ead2"), Arredi.T(p + Vector3(0, 1.0, 0.27)))
	c.blocca(Vector2(p.x, p.z), Vector2(0.5, 0.3))
	# la pentola: l'unico fuoco a bordo
	p = Vector3(-1.0, 0, 1.4)
	c.cilindro(0.4, 0.46, 0.4, "metallo", Color("4a4650"), Arredi.T(p + Vector3(0, 0.2, 0)), 12)
	c.scatola(Vector3(0.4, 0.2, 0.06), "brace", Color("ff8a3c"), Arredi.T(p + Vector3(0, 0.22, 0.44)))
	c.cilindro(0.46, 0.38, 0.5, "metallo", Color("8a8690"), Arredi.T(p + Vector3(0, 0.66, 0)), 12)
	c.alone(p + Vector3(0, 0.4, 0.6), 2.8, Color(1, 0.55, 0.25, 0.5))
	c.luce(p + Vector3(0, 1.2, 1.0), Color("ff9a50"), 2.4, 8.0)
	c.blocca_tondo(Vector2(p.x, p.z), 0.55)
	c.zona = 4
	_riva_lontana()
	_gente()
	Suoni.musica("buonanotte")
	if not Gioco.vale("bordo_visto"):
		cartello("La Buonanotte", "In mare, più o meno")
		Gioco.dopo = "bordo_inizio"

## Dalla parte della prua, una riva con le case spente.
func _riva_lontana() -> void:
	var g := RandomNumberGenerator.new()
	g.seed = 4
	var scuro := Color("0f1838")
	for i in 22:
		var x := 6.0 + i * 3.4
		var h := g.randf_range(1.6, 4.4)
		c.scatola(Vector3(g.randf_range(2.0, 3.6), h, 1.0), "tela", scuro, Arredi.T(Vector3(x, -1.8 + h * 0.5, -56.0 - g.randf() * 4.0)))
		c.cilindro(0.0, 1.9, 1.5, "tela", scuro, Arredi.T(Vector3(x, -1.8 + h + 0.7, -56.0)), 4)
	c.scatola(Vector3(84.0, 1.0, 5.0), "tela", scuro, Arredi.T(Vector3(42.0, -1.6, -56.0)))

func _gente() -> void:
	persona("oreste", Vector2(-9.6, -0.9), recita.bind("bordo_oreste"), "su")
	persona("gemma", Vector2(-6.6, -1.7), recita.bind("bordo_gemma"), "giu")
	persona("ada", Vector2(-7.2, 1.6), recita.bind("bordo_ada"), "dx")
	persona("nico", Vector2(-3.6, 0.2), recita.bind("bordo_nico"), "dx")
	persona("dragan", Vector2(-4.2, 2.8), recita.bind("bordo_dragan"), "dx")
	persona("sandro", Vector2(3.2, -1.7), recita.bind("bordo_sandro"), "giu")
	persona("lina", Vector2(2.2, 1.9), recita.bind("bordo_lina"), "sx")
	persona("ulisse", Vector2(6.0, -1.3), recita.bind("bordo_ulisse"), "giu")
	persona("iride", Vector2(5.6, 2.2), recita.bind("bordo_iride"), "sx")
	persona("rocco", Vector2(9.8, -0.6), recita.bind("bordo_rocco"), "dx")
	punto(Vector2(1.0, -2.0), 1.5, "Apri", recita.bind("bordo_scrigno"), "!bordo_scrigno", 1.7)
	for q: Array in [["pepe", -2.4, 0.4, "sx"], ["profugo", -1.9, 2.2, "sx"], ["profuga", 0.2, 1.0, "sx"], ["profuga", -9.4, 2.8, "dx"]]:
		var f := metti(q[0], Vector2(q[1], q[2]), q[3])
		c.blocca_tondo(Vector2(q[1], q[2]), 0.35)
		f.name = q[0]
	var b := metti("baccala", Vector2(8.6, 2.7), "sx", 0.8)
	b.suona("cappello" if Gioco.vale("reso") else "fermo")
	c.blocca_tondo(Vector2(8.6, 2.7), 0.35)
	punto(Vector2(8.6, 2.7), 1.7, "Saluta", func() -> void: await recita("bordo_baccala" if mancano() else "bordo_baccala_2"), "", 1.3)

func _process(dt: float) -> void:
	super(dt)
	cam.rotation.z = sin(Time.get_ticks_msec() * 0.0007) * 0.012   # la nave dondola

## Da sola, più tardi, in cima alla nave.
func prua() -> void:
	dialogo.nascondi()
	await Gioco.velo(1.0, 0.8)
	for n in get_children():
		if n is Figura and n != nora:
			n.visible = false
	pos = Vector2(10.2, 0.6)
	nora.position = Vector3(pos.x, 0, pos.y)
	nora.verso = "su"
	limiti_cam = Rect2(-6.0, 0.2, 18.0, 1.8)
	cam_fissa = Vector2(11.0, 0.6)
	cam_pitch = 7.0
	for i in 40:
		_camera(1.0)
	Suoni.musica("silenzio")
	await Gioco.velo(0.0, 1.2)
	await _righe("prua")

func fine_capitolo() -> void:
	dialogo.chiudi()
	Gioco.dopo = ""
	Gioco.punto = Vector2.INF
	Gioco.salva()   # senza, "Continua" ripartiva da prima dell'ultima notte
	Gioco.vai("fine")
	await mai
