extends Luogo
## La locanda di Ponteluce: dodici tavoli, un camino, nessuna lampada finché non ne arriva una.

const FINESTRA := Vector2(-6.6, -3.0)
const TAVOLA := Vector2(1.4, 1.9)
var accesa: Node3D

func costruisci() -> void:
	limiti = Rect2(-9.6, -3.4, 19.2, 8.6)
	limiti_cam = Rect2(-4.6, -0.2, 9.2, 3.2)
	cam_dist = 14.0
	cam_pitch = 15.0
	cam_alza = 2.0
	if pos == Vector2.ZERO:
		pos = Vector2(7.4, 3.8)
	ambiente({"alto": Color("0a0814"), "mezzo": Color("140e1c"), "basso": Color("20161e"), "sole_col": Color("20161e"), "sole": Vector3(-0.2, 0.2, -1), "stelle": 0.0, "ambiente": Color("a08a98"), "forza_ambiente": 0.7, "nebbia": Color("2a2440"), "luce": Color("c8a8b8"), "forza": 0.6, "angolo": Vector3(-54, -20, 0)})
	_stanza()
	_tavoli()
	_gente()
	if Gioco.vale("loc_finestra"):
		_lume()
	Suoni.musica("locanda")
	if not Gioco.vale("loc_inizio"):
		cartello("La locanda di Brando", "Si parla piano")
		Gioco.dopo = "loc_inizio"

func _stanza() -> void:
	c.zona = 1
	for i in 11:
		for k in 5:
			c.scatola(Vector3(1.96, 0.2, 1.92), "assi", Color("8a6044").darkened(fposmod(i * 0.37 + k * 0.29, 0.14)), Arredi.T(Vector3(-10.0 + i * 2.0, -0.1, -3.2 + k * 1.94)))
	c.scatola(Vector3(22.0, 0.1, 9.8), "assi", Color("3a2418"), Arredi.T(Vector3(0, -0.2, 0.7)))
	var muro := Color("c89a78")
	for q: Array in [[-9.1, 1.8, 2.2, 4.4], [-6.6, 3.2, 0.6, 0.7], [-6.6, 3.2, 4.2, 1.0], [2.6, 15.2, 2.2, 4.4]]:   # x, larga, y, alta: resta il buco della finestra
		c.scatola(Vector3(q[1], q[3], 0.3), "intonaco", muro, Arredi.T(Vector3(q[0], q[2] - (0.25 if q[3] < 1 else 0.0), -4.0)))
	for s: float in [-1.0, 1.0]:
		c.scatola(Vector3(0.3, 4.4, 10.0), "intonaco", muro.darkened(0.1), Arredi.T(Vector3(s * 10.2, 2.2, 0.8)))
	c.scatola(Vector3(20.4, 0.9, 0.1), "assi", Color("6a4632"), Arredi.T(Vector3(0, 0.45, -3.8)))
	for i in 7:
		c.scatola(Vector3(0.26, 4.4, 0.2), "legno", Arredi.TRAVE, Arredi.T(Vector3(-10.0 + i * 3.33 + (0.4 if i == 1 else 0.0), 2.2, -3.8)))
		c.scatola(Vector3(0.26, 0.3, 9.4), "legno", Arredi.TRAVE, Arredi.T(Vector3(-10.0 + i * 3.33, 4.5, 0.6)))
	# la finestra grande, sul paese
	c.zona = 2
	c.scatola(Vector3(3.2, 2.9, 0.05), "metallo", Color("2e3868"), Arredi.T(Vector3(FINESTRA.x, 2.2, -4.06)))
	for i in 9:   # fuori, le case scure
		c.scatola(Vector3(0.34, 0.7 + 0.2 * (i * 3 % 4), 0.04), "tela", Color("1a2146"), Arredi.T(Vector3(-8.0 + i * 0.35, 1.2 + 0.1 * (i * 3 % 4), -4.02)))
	for x: float in [-1.6, 0.0, 1.6]:
		c.scatola(Vector3(0.12, 3.0, 0.16), "legno", Arredi.TRAVE, Arredi.T(Vector3(FINESTRA.x + x, 2.2, -3.86)))
	c.scatola(Vector3(3.4, 0.12, 0.5), "legno", Arredi.LEGNO, Arredi.T(Vector3(FINESTRA.x, 0.78, -3.7)))
	c.tratto(Vector3(FINESTRA.x + 0.8, 3.6, -3.8), Vector3(FINESTRA.x + 0.8, 3.4, -3.3), 0.03, 0.03, "metallo", Arredi.FERRO)
	# il camino
	c.zona = 3
	c.scatola(Vector3(3.0, 4.4, 0.9), "pietra", Color("8a7c78"), Arredi.T(Vector3(2.2, 2.2, -3.7)))
	c.scatola(Vector3(1.8, 1.3, 0.3), "pietra", Color("1c1620"), Arredi.T(Vector3(2.2, 0.7, -3.16)))
	c.scatola(Vector3(3.4, 0.2, 1.2), "legno", Arredi.TRAVE, Arredi.T(Vector3(2.2, 1.6, -3.6)))
	for i in 5:
		c.sfera(0.17, "brace", Color("ff7a30"), Arredi.T(Vector3(1.7 + i * 0.25, 0.2 + 0.08 * (i % 2), -3.0)), 6)
	c.alone(Vector3(2.2, 0.6, -2.8), 3.6, Color(1, 0.5, 0.22, 0.55))
	c.luce(Vector3(2.2, 1.2, -1.8), Color("ff8f4a"), 2.8, 9.0)
	c.blocca(Vector2(2.2, -3.6), Vector2(1.6, 0.9))
	# il bancone con il quaderno e i vasetti
	c.zona = 4
	c.scatola(Vector3(3.4, 1.0, 0.8), "assi", Color("7a4e34"), Arredi.T(Vector3(7.4, 0.5, -1.9)))
	c.scatola(Vector3(3.6, 0.1, 1.0), "legno", Arredi.LEGNO, Arredi.T(Vector3(7.4, 1.04, -1.9)))
	c.scatola(Vector3(0.5, 0.06, 0.36), "tela", Color("f0e2c0"), Arredi.T(Vector3(8.4, 1.12, -1.8), Vector3(0, 0.3, 0)))
	c.blocca(Vector2(7.4, -1.9), Vector2(1.8, 0.5))
	for k in 3:
		c.scatola(Vector3(3.8, 0.08, 0.4), "legno", Arredi.TRAVE, Arredi.T(Vector3(7.4, 1.5 + k * 0.7, -3.7)))
		for i in 9:
			c.cilindro(0.12, 0.13, 0.34, "intonaco", [Color("6a8a6a"), Color("b86a4a"), Color("d8c8a0"), Color("5a7a94")][(i * 3 + k) % 4], Arredi.T(Vector3(5.8 + i * 0.4, 1.72 + k * 0.7, -3.7)), 8)
	# la botola della cantina
	c.scatola(Vector3(1.6, 0.06, 1.2), "assi", Color("4a3426"), Arredi.T(Vector3(4.9, 0.03, -2.4)))
	c.anello(0.1, 0.15, "metallo", Arredi.FERRO, Arredi.T(Vector3(4.9, 0.08, -2.0)))

func _tavolo(x: float, z: float, l: float, w: float) -> void:
	c.scatola(Vector3(l, 0.12, w), "assi", Color("9a6a46"), Arredi.T(Vector3(x, 0.84, z)))
	for s: float in [-1.0, 1.0]:
		c.scatola(Vector3(0.2, 0.8, w * 0.7), "legno", Arredi.TRAVE, Arredi.T(Vector3(x + s * (l * 0.5 - 0.3), 0.4, z)))
	c.blocca(Vector2(x, z), Vector2(l * 0.5 + 0.05, w * 0.5 + 0.05))

func _tavoli() -> void:
	c.zona = 5
	_tavolo(TAVOLA.x, TAVOLA.y, 7.4, 1.2)   # quella lunghissima
	for i in 9:
		c.cilindro(0.2, 0.14, 0.05, "intonaco", Color("e0d8c8"), Arredi.T(Vector3(TAVOLA.x - 3.2 + i * 0.8, 0.93, TAVOLA.y + (0.3 if i % 2 else -0.3))), 12)
	Arredi.sedia(c, Arredi.T(Vector3(TAVOLA.x - 4.3, 0, TAVOLA.y), Vector3(0, PI / 2, 0)))
	c.zona = 6
	for q: Array in [[-7.6, 3.6], [-6.8, 0.6], [7.8, 1.0]]:
		_tavolo(q[0], q[1], 1.5, 1.1)
		c.cilindro(0.09, 0.07, 0.16, "intonaco", Color("8ab0bc"), Arredi.T(Vector3(q[0] + 0.3, 0.98, q[1])), 8)
	c.scatola(Vector3(1.9, 0.4, 0.9), "tela", Color("d8d0c0"), Arredi.T(Vector3(-3.0, 0.4, -3.0)))   # la branda della dottoressa
	c.blocca(Vector2(-3.0, -3.0), Vector2(1.0, 0.5))

func _gente() -> void:
	seguaci(["rocco"])
	# l'automa spento, sulla sedia accanto alla finestra, con la coperta
	c.zona = 7
	Arredi.sedia(c, Arredi.T(Vector3(-8.3, 0, -2.9), Vector3(0, 0.4, 0)))
	var l := metti("latta_spento", Vector2(-8.3, -2.7), "dx", 0.6)
	l.position.y = 0.32
	l.name = "LattaSpento"
	c.scatola(Vector3(0.8, 0.5, 0.1), "tela", Color("a85a4a"), Arredi.T(Vector3(-8.3, 0.5, -2.44), Vector3(0.2, 0, 0)))
	c.blocca_tondo(Vector2(-8.3, -2.8), 0.5)
	punto(Vector2(-8.3, -2.6), 1.9, "Guarda", recita.bind("loc_latta"), "", 1.7)
	punto(Vector2(FINESTRA.x + 0.8, -3.0), 1.5, "Finestra", recita.bind("loc_finestra"), "", 3.0)
	persona("brando", Vector2(5.9, -0.9), recita.bind("loc_brando"), "giu")
	persona("nives", Vector2(-3.4, -2.0), recita.bind("loc_nives"), "giu", "Parla", "", "dottoressa")
	persona("sandro", Vector2(-1.4, -2.2), func() -> void: pass, "sx", "", "mai")
	persona("dragan", Vector2(TAVOLA.x - 3.9, TAVOLA.y - 1.2), recita.bind("loc_dragan"), "giu")
	persona("dragan_la", Vector2(TAVOLA.x - 4.4, TAVOLA.y + 0.9), recita.bind("loc_dragan"), "dx")
	persona("lina_la", Vector2(-6.9, 1.8), recita.bind("loc_lina"), "dx")
	persona("lina", Vector2(-5.4, 1.9), recita.bind("loc_lina"), "sx")
	persona("ulisse", Vector2(-4.6, -0.5), recita.bind("loc_finestra"), "sx")
	persona("iride", Vector2(4.4, 3.9), func() -> void: pass, "su", "", "mai")
	persona("aren", Vector2(TAVOLA.x + 4.6, TAVOLA.y), func() -> void: pass, "sx", "", "mai")
	gente.aren.fig.visible = false
	gente.aren.ingombro.c = Vector2.INF
	for q: Array in [["profuga", 0.4, 0.8, "giu"], ["profugo", 2.4, 0.8, "giu"], ["abitante", 8.0, 2.4, "su"], ["abitante_f", -8.8, 3.6, "dx"]]:
		metti(q[0], Vector2(q[1], q[2]), q[3])
		c.blocca_tondo(Vector2(q[1], q[2]), 0.35)
	persona("riparatore", Vector2(-7.2, -2.0), func() -> void: pass, "sx", "", "mai")
	gente.riparatore.fig.visible = false
	gente.riparatore.ingombro.c = Vector2.INF
	punto(Vector2(8.8, -1.2), 1.7, "Leggi", recita.bind("loc_lettera"), "!lettera_ricetta", 1.6)
	punto(Vector2(7.3, -1.2), 1.7, "Guarda", recita.bind("loc_perla"), "!loc_perla", 2.4)

func _lume() -> void:
	if accesa:
		return
	accesa = Node3D.new()
	add_child(accesa)
	var k := Costruttore.new()
	Arredi.lanterna(k, Vector3(FINESTRA.x + 0.8, 3.0, -3.3))
	k.alone(Vector3(FINESTRA.x + 0.8, 3.0, -3.1), 4.6, Color(1.0, 0.78, 0.42, 0.7))
	k.luce(Vector3(FINESTRA.x + 0.8, 2.8, -2.4), Color("ffc870"), 3.2, 11.0)
	k.posa(accesa)

func lanterna_appesa() -> void:
	dialogo.nascondi()
	Suoni.fx("luce")
	_lume()
	cam_fissa = Vector2(FINESTRA.x + 1.0, -1.0)
	await get_tree().create_timer(1.8).timeout
	cam_fissa = null

func luccio_via() -> void:
	Suoni.fx("acqua", 0.7)

## Tutti alla tavola lunga.
func a_tavola() -> void:
	dialogo.nascondi()
	await Gioco.velo(1.0, 0.6)
	var posti := {"dragan": [-3.2, -1.0, "giu"], "dragan_la": [-2.2, -1.0, "giu"], "nives": [-1.2, -1.0, "giu"], "sandro": [-0.2, -1.0, "giu"], "iride": [2.6, -1.0, "giu"], "lina_la": [-3.0, 1.0, "su"], "lina": [-1.8, 1.0, "su"], "ulisse": [1.4, 1.0, "su"], "brando": [4.4, -0.7, "sx"], "aren": [4.6, 0.6, "sx"]}
	for id: String in posti:
		var f: Figura = gente[id].fig
		f.visible = true
		f.position = Vector3(TAVOLA.x + posti[id][0], 0, TAVOLA.y + posti[id][1])
		f.verso = posti[id][2]
		f.suona("fermo")
	pos = TAVOLA + Vector2(-0.4, 1.0)
	nora.position = Vector3(pos.x, 0, pos.y)
	nora.verso = "su"
	cam_fissa = TAVOLA + Vector2(0.2, 0.2)
	cam_dist = 13.0
	await Gioco.velo(0.0, 0.8)

## Qualche ora dopo: dormono tutti, e al buio c'è qualcuno accanto alla finestra.
func notte_locanda() -> void:
	dialogo.nascondi()
	await Gioco.velo(1.0, 1.0)
	for id: String in gente:
		gente[id].fig.visible = id in ["riparatore"]
	for f in compagni:
		f.visible = false
	for n in get_children():
		if n is Figura and n.id in ["profuga", "profugo", "abitante", "abitante_f"]:
			n.visible = false
	pos = Vector2(-4.4, -1.4)
	nora.position = Vector3(pos.x, 0, pos.y)
	nora.verso = "sx"
	cam_fissa = Vector2(-4.8, -0.6)
	cam_dist = 11.5
	(get_tree().get_first_node_in_group("ambiente") as WorldEnvironment).environment.ambient_light_energy = 0.42
	Suoni.musica("silenzio")
	await get_tree().create_timer(0.8).timeout
	await Gioco.velo(0.0, 1.2)
	await _righe("loc_notte")
