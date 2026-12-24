extends Luogo
## Sei zattere legate insieme sopra lo strappo, fra tre flotte. Il cielo ha una cucitura nel mezzo.

var cielo: Node3D

func costruisci() -> void:
	limiti = Rect2(-10.4, -2.4, 20.8, 6.8)
	limiti_cam = Rect2(-6.4, 0.2, 12.8, 2.0)
	cam_dist = 14.6
	cam_pitch = 11.0
	cam_alza = 2.6
	if pos == Vector2.ZERO:
		pos = Vector2(-6.0, 2.0)
	ambiente({"alto": Color("0c0a30"), "mezzo": Color("38306e"), "basso": Color("8a7ab0"), "sole_col": Color("ffe9b0"), "sole": Vector3(0.0, 0.26, -1), "stelle": 2.2, "ambiente": Color("a49cdc"), "forza_ambiente": 0.72, "nebbia": Color("40386e"), "luce": Color("ffe8c0"), "forza": 1.1, "angolo": Vector3(-36, 30, 0), "da": 30.0, "a": 120.0})
	(get_node("Sole").get_parent().get_tree().get_first_node_in_group("ambiente") as WorldEnvironment).camera_attributes = null
	var a := Costruttore.acqua(self, Costruttore.assi(-30, 30, 1.2, 260), Costruttore.assi(-24, 10, 1.2, 260), func(_x: float, _z: float) -> float: return -4.0, 3)
	(get_node("Acqua") as Node3D).position.y = -0.7
	a.set_shader_parameter("quota", -0.7)
	a.set_shader_parameter("cielo", Color("8a80c8"))
	a.set_shader_parameter("basso", Color("2c4488"))
	a.set_shader_parameter("fondo", Color("0c1444"))
	a.set_shader_parameter("schiuma", Color("d8c8f0"))
	for i in 6:   # le zattere: ognuna un po' storta, legata alle altre
		c.zona = 1 + i / 3
		var x := -9.4 + i * 3.76
		var st := [0.02, -0.015, 0.01, -0.02, 0.015, -0.01][i] as float
		for k in 8:
			c.scatola(Vector3(3.6, 0.2, 0.94), "assi", [Color("a87a52"), Color("9a7450"), Color("b08a60")][i % 3].darkened(fposmod(k * 0.37, 0.16)), Arredi.T(Vector3(x, -0.1, -2.6 + k * 0.98), Vector3(0, st, 0)))
		for z: float in [-2.9, 1.0, 4.6]:
			c.cilindro(0.2, 0.2, 3.7, "legno", Arredi.TRAVE, Arredi.T(Vector3(x, -0.36, z), Vector3(0, 0, PI / 2)), 8)
		if i:
			for z: float in [-1.6, 1.4, 3.6]:
				c.anello(0.1, 0.17, "tela", Arredi.CORDA, Arredi.T(Vector3(x - 1.88, 0.02, z), Vector3(0, 0, PI / 2)))
	c.zona = 3
	Arredi.tre_flotte(c, -0.9)
	c.zona = 9
	for q: Array in [[-3.0, -2.3], [3.0, -2.3], [-10.0, -2.0], [10.0, -2.0]]:   # pali con la tovaglia di Gemma
		c.cilindro(0.06, 0.09, 3.0, "legno", Arredi.TRAVE, Arredi.T(Vector3(q[0], 1.5, q[1])), 7)
		c.blocca_tondo(Vector2(q[0], q[1]), 0.15)
	Arredi.festone(c, Vector3(-10.0, 2.9, -2.0), Vector3(-3.0, 2.9, -2.3), 9, 0.4)
	Arredi.festone(c, Vector3(3.0, 2.9, -2.3), Vector3(10.0, 2.9, -2.0), 9, 0.4)
	c.scatola(Vector3(2.2, 1.3, 0.05), "tela", Color("fbf6ea"), Arredi.T(Vector3(-1.9, 2.2, -2.3), Vector3(0, 0, 0.05)))
	for i in 4:
		c.scatola(Vector3(2.2, 0.1, 0.06), "tela", Color("c8504a"), Arredi.T(Vector3(-1.9, 1.75 + i * 0.3, -2.29), Vector3(0, 0, 0.05)))
	for x: float in [-6.0, 6.0]:
		c.luce(Vector3(x, 2.6, 0.0), Color("ffd8a0"), 2.0, 8.0)
	# la sedia pieghevole e le due tazze
	c.zona = 10
	Arredi.sedia(c, Arredi.T(Vector3(9.6, 0, 1.6), Vector3(0, -1.4, 0)))
	Arredi.cassa(c, 9.0, 2.9, 0.0, 0.7, 0.2)
	for s: float in [-0.14, 0.14]:
		c.cilindro(0.08, 0.06, 0.12, "intonaco", Color("f6f2e8"), Arredi.T(Vector3(9.0 + s, 0.78, 2.9)), 10)
	cielo = Node3D.new()
	add_child(cielo)
	_cucitura(1.0 if not Gioco.vale("mm_parlato") else 0.3)
	Arredi.polvere(self, Vector3(12, 4, 5), Vector3(0, 3, -1), Color(1, 0.86, 0.5, 0.7), 50, 0.05)
	_gente()
	Suoni.musica("mezzomare")
	if not Gioco.vale("mm_inizio"):
		cartello("Il mare di mezzo", "Sopra lo strappo")
		Gioco.dopo = "mm_inizio"

## I due bordi del cielo e i punti d'oro che li tengono. largo: quanto è aperto.
func _cucitura(largo: float) -> void:
	for n in cielo.get_children():
		n.queue_free()
	var k := Costruttore.new()
	for i in 13:
		var y := -0.6 + i * 2.5
		var x := sin(i * 0.8) * 1.2
		var l := 0.5 + 2.4 * largo
		k.tratto(Vector3(x - l, y, -34.0), Vector3(x + l, y + 1.5, -34.0), 0.14, 0.14, "lume", Color("ffd97a"), 5)
		for s: float in [-1.0, 1.0]:
			k.tratto(Vector3(x + s * l, y - 0.6, -34.2), Vector3(sin((i + 1) * 0.8) * 1.2 + s * l, y + 2.2, -34.2), 0.06, 0.06, "lume", Color("fff0b8"), 4)
		if i % 2 == 0:
			k.alone(Vector3(x, y + 0.8, -33.0), 10.0, Color(1.0, 0.84, 0.45, 0.35))
	for i in 9:
		k.tratto(Vector3(-1.2 * largo - 0.3, -0.66, -5.0 - i * 3.0), Vector3(1.2 * largo + 0.3, -0.66, -6.4 - i * 3.0), 0.09, 0.09, "lume", Color("ffd97a"), 5)
	k.posa(cielo)

func _gente() -> void:
	persona("iride", Vector2(-4.2, 2.6), recita.bind("mm_iride"), "dx")
	persona("lina", Vector2(-2.6, 3.4), recita.bind("mm_lina"), "dx")
	persona("ulisse", Vector2(-7.4, 2.8), recita.bind("mm_ulisse"), "su")
	persona("teo", Vector2(-9.0, 1.2), recita.bind("mm_teo"), "dx")
	persona("dragan", Vector2(-8.4, -1.4), recita.bind("mm_dragan"), "giu")
	metti("latta", Vector2(-10.0, 0.4), "dx", 0.95)
	c.blocca_tondo(Vector2(-10.0, 0.4), 0.5)
	metti("dragan_la", Vector2(-7.2, -1.7), "giu")
	c.blocca_tondo(Vector2(-7.2, -1.7), 0.4)
	metti("gemma", Vector2(-1.6, -1.6), "giu")
	c.blocca_tondo(Vector2(-1.6, -1.6), 0.4)
	if Gioco.vale("sandro_dentro"):
		persona("sandro", Vector2(-5.6, -1.2), recita.bind("mm_sandro"), "dx")
	persona("rocco", Vector2(-1.0, 1.2), recita.bind("mm_rocco"), "dx")
	persona("cala", Vector2(-4.4, 0.6), _cala, "dx")
	persona("falco", Vector2(2.8, 0.2), recita.bind("mm_falco"), "sx", "Parla", "!mm_parlato")
	persona("anselmo", Vector2(8.2, 1.4), recita.bind("mm_anselmo"), "sx", "Parla", "!mm_parlato")
	persona("marinaio", Vector2(5.0, -1.4), recita.bind("mm_marinaio"), "sx")
	for q: Array in [["marinaio", 6.2, -1.8, "sx"], ["balestriere", 4.0, -2.0, "giu"], ["esattore", 9.8, 0.0, "sx"], ["lampista", 9.9, 3.6, "sx"]]:
		metti(q[0], Vector2(q[1], q[2]), q[3])
		c.blocca_tondo(Vector2(q[1], q[2]), 0.38)
	punto(Vector2(-9.6, -1.9), 1.8, "Guarda", recita.bind("mm_navi_bianche"), "", 2.0)
	punto(Vector2(1.0, 3.8), 1.7, "Raccogli", recita.bind("mm_lettera"), "!lettera_pagina_teo", 0.8)
	if not Gioco.vale("lettera_pagina_teo"):
		c.scatola(Vector3(0.4, 0.02, 0.5), "tela", Color("fbf6ea"), Arredi.T(Vector3(1.0, 0.03, 3.8), Vector3(0, 0.4, 0.05)))
	if Gioco.vale("mm_echi"):
		_echi()
	if Gioco.vale("mm_ago_provato"):
		_ago()

## Chi resta quando due cose diventano una.
func _echi() -> void:
	for q: Array in [["nora", 5.8, 2.6], ["rocco", 6.8, 1.0], ["lina", 5.0, 3.6], ["ulisse", 7.4, 3.6], ["iride", 4.2, 1.6]]:
		var f := metti(q[0], Vector2(q[1], q[2]), "sx")
		f.name = "Eco_" + q[0]
		f.mat.set_shader_parameter("tinta", Color(0.62, 0.7, 1.0, 0.25))
		f.mat.set_shader_parameter("opaco", 0.7)
		c.blocca_tondo(Vector2(q[1], q[2]), 0.35)

func _ago() -> void:
	if has_node("Ago"):
		return
	var f := metti("ago", Vector2(4.6, -5.4), "sx", 1.5)
	f.name = "Ago"
	f.position.y = -0.7
	if Gioco.dopo == "mm_ago_vinto":
		f.suona("ko")

func _cala() -> void:
	if Gioco.vale("mm_echi_fatti"):
		await recita("mm_ago_ancora")
	elif Gioco.vale("mm_parlato"):
		await recita("mm_echi_ancora")
	else:
		await recita("mm_cala")

func duello() -> void:
	dialogo.chiudi()
	cam_fissa = Vector2(0.4, 1.0)
	nora.verso = "su"
	await cammina("nora", Vector2(-3.4, 2.6))
	await cammina("rocco", Vector2(-1.9, 0.8))
	await cammina("falco", Vector2(2.7, 0.8))
	Suoni.musica("capo")
	var d := Duello.new(self, gente.rocco.fig, gente.falco.fig, ["Rocco", "Falco"])
	ui.add_child(d)
	var vinta: bool = await d.finito
	d.queue_free()
	Suoni.musica("mezzomare" if vinta else "silenzio")
	for id: String in ["rocco", "falco"]:
		gente[id].fig.suona("fermo")
	dialogo.apri()
	await _righe("mm_sfida_vinta" if vinta else "mm_sfida_persa")

func cuce_cielo() -> void:
	dialogo.nascondi()
	cam_fissa = Vector2(0.0, 0.6)
	cam_pitch = 5.0
	Suoni.fx("tira", 0.5)
	if Gioco.opzioni.lampi:
		await Gioco.velo(0.4, 0.1)
	_cucitura(0.3)
	await Gioco.velo(0.0, 0.6)

func scontro_ago() -> void:
	dialogo.nascondi()
	_ago()
	Suoni.fx("schianto", 0.5)
	await get_tree().create_timer(0.9).timeout
	await _regia("scontro", "ago_pieno" if Gioco.vale("voto_pieno") else "ago")

func fine_capitolo() -> void:
	dialogo.chiudi()
	Gioco.dopo = ""
	Gioco.punto = Vector2.INF
	Gioco.salva()
	Gioco.vai("fine")
	await mai

func _process(dt: float) -> void:
	super(dt)
	cam.rotation.z = sin(Time.get_ticks_msec() * 0.0006) * 0.008
