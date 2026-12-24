extends Luogo
## Una cucina con la porta azzurra. Di sera, al buio, si comanda chi ci abita; la mattina dopo si comanda Nora.

const TAVOLO := Vector2(0.6, 0.4)
var giorno := false

func costruisci() -> void:
	giorno = Gioco.vale("p_mattina")
	eroe = "nora" if giorno else "cala"
	limiti = Rect2(-5.6, -3.0, 11.2, 7.2)
	limiti_cam = Rect2(-1.6, -0.2, 3.2, 2.0)
	cam_dist = 11.4
	cam_pitch = 15.0
	cam_alza = 1.7
	if pos == Vector2.ZERO:
		pos = Vector2(4.0, 3.2) if giorno else Vector2(-1.8, 2.6)
	if giorno:
		ambiente({"alto": Color("2a2430"), "mezzo": Color("3a3038"), "basso": Color("4a3c40"), "sole_col": Color("4a3c40"), "sole": Vector3(0, 0.1, -1), "stelle": 0.0, "ambiente": Color("e0d0c4"), "forza_ambiente": 0.8, "nebbia": Color("e8dcc8"), "luce": Color("fff0d4"), "forza": 1.0, "angolo": Vector3(-52, 26, 0)})
	else:
		ambiente({"alto": Color("080a1c"), "mezzo": Color("0e1028"), "basso": Color("161838"), "sole_col": Color("161838"), "sole": Vector3(-0.2, 0.2, -1), "stelle": 0.0, "ambiente": Color("8a88c8"), "forza_ambiente": 0.72, "nebbia": Color("2a2a58"), "luce": Color("a8b0ff"), "forza": 0.7, "angolo": Vector3(-50, -24, 0)})
	_stanza()
	_mobili()
	_gente()
	Suoni.musica("casa")
	if not Gioco.vale("casa_inizio"):
		Gioco.dopo = "casa_inizio"
	elif giorno and not Gioco.vale("c3_verita"):
		Gioco.dopo = "casa_nora"

func _stanza() -> void:
	c.zona = 1
	for i in 12:
		for k in 8:
			c.scatola(Vector3(0.98, 0.2, 0.98), "assi", Color("9a7250").darkened(0.07 if (i + k) % 2 else 0.0), Arredi.T(Vector3(-5.5 + i, -0.1, -3.2 + k)))
	c.scatola(Vector3(12.0, 0.1, 8.0), "assi", Color("3a2a20"), Arredi.T(Vector3(0, -0.2, 0.2)))
	var muro := Color("a8c4c0")
	c.scatola(Vector3(5.0, 4.4, 0.3), "intonaco", muro, Arredi.T(Vector3(-0.2, 2.2, -3.6)))
	c.scatola(Vector3(3.2, 1.0, 0.3), "intonaco", muro, Arredi.T(Vector3(-4.2, 0.5, -3.6)))
	c.scatola(Vector3(3.2, 1.2, 0.3), "intonaco", muro, Arredi.T(Vector3(-4.2, 3.8, -3.6)))
	c.scatola(Vector3(3.8, 4.4, 0.3), "intonaco", muro, Arredi.T(Vector3(4.1, 2.2, -3.6)))
	for s: float in [-1.0, 1.0]:
		c.scatola(Vector3(0.3, 4.4, 8.0), "intonaco", muro.darkened(0.08), Arredi.T(Vector3(s * 6.1, 2.2, 0.2)))
	c.scatola(Vector3(12.0, 0.7, 0.1), "assi", Color("7a5a44"), Arredi.T(Vector3(0, 0.35, -3.4)))
	c.scatola(Vector3(12.2, 0.2, 0.4), "legno", Arredi.TRAVE, Arredi.T(Vector3(0, 4.3, -3.5)))
	for i in 4:
		c.scatola(Vector3(0.24, 0.24, 7.6), "legno", Arredi.TRAVE, Arredi.T(Vector3(-4.5 + i * 3.0, 4.4, 0.2)))
	# la finestra sull'acqua, a sinistra
	c.zona = 2
	c.scatola(Vector3(2.4, 2.0, 0.06), "vetro" if giorno else "metallo", Color("dcecdc") if giorno else Color("3a4680"), Arredi.T(Vector3(-4.1, 2.1, -3.62)))
	for x: float in [-5.3, -4.1, -2.9]:
		c.scatola(Vector3(0.12, 2.2, 0.16), "legno", Color("5a90b0"), Arredi.T(Vector3(x, 2.1, -3.46)))
	for y: float in [1.05, 2.1, 3.15]:
		c.scatola(Vector3(2.5, 0.12, 0.16), "legno", Color("5a90b0"), Arredi.T(Vector3(-4.1, y, -3.46)))
	c.scatola(Vector3(2.7, 0.1, 0.5), "legno", Arredi.LEGNO, Arredi.T(Vector3(-4.1, 1.0, -3.3)))
	c.luce(Vector3(-4.0, 2.2, -2.2), Color("fff0cc") if giorno else Color("8a9cff"), 1.6, 6.0)
	# la porta azzurra, vista da dentro
	c.scatola(Vector3(0.12, 2.3, 1.5), "legno", Arredi.TRAVE, Arredi.T(Vector3(5.92, 1.15, 2.4)))
	c.scatola(Vector3(0.14, 2.1, 1.2), "assi", Color("4f9cc8"), Arredi.T(Vector3(5.88, 1.05, 2.4)))
	c.sfera(0.07, "metallo", Color("e6bd62"), Arredi.T(Vector3(5.76, 1.05, 2.0)), 6)

func _mobili() -> void:
	c.zona = 3
	# la tavola: un piatto in più, a capotavola, vicino alla porta
	c.scatola(Vector3(3.2, 0.12, 1.5), "assi", Arredi.LEGNO, Arredi.T(Vector3(TAVOLO.x, 0.84, TAVOLO.y)))
	for x: float in [-1.4, 1.4]:
		for z: float in [-0.6, 0.6]:
			c.scatola(Vector3(0.14, 0.8, 0.14), "legno", Arredi.TRAVE, Arredi.T(Vector3(TAVOLO.x + x, 0.4, TAVOLO.y + z)))
	c.blocca(TAVOLO, Vector2(1.7, 0.85))
	for q: Array in [[-1.1, -0.35, 0], [-0.2, 0.35, 0], [1.2, 0.0, 1]]:
		var p := Vector3(TAVOLO.x + q[0], 0.92, TAVOLO.y + q[1])
		c.cilindro(0.26, 0.18, 0.05, "intonaco", Color("f2ead8") if q[2] else Color("d8e0dc"), Arredi.T(p), 16)
		c.cilindro(0.07, 0.09 if q[2] else 0.06, 0.16, "intonaco", Color("8ab0bc"), Arredi.T(p + Vector3(-0.38, 0.06, 0.1)), 8)
	c.scatola(Vector3(0.5, 0.18, 0.26), "sabbia", Color("7a5238"), Arredi.T(Vector3(TAVOLO.x - 0.4, 0.98, TAVOLO.y - 0.3)))
	for q: Array in [[-2.2, 0.0, PI / 2], [-0.7, -1.2, 0.0], [0.4, 1.35, PI], [2.3, 0.1, -PI / 2]]:
		var p := Vector2(TAVOLO.x + q[0], TAVOLO.y + q[1])
		Arredi.sedia(c, Arredi.T(Vector3(p.x, 0, p.y), Vector3(0, q[2], 0)))
		c.blocca_tondo(p, 0.3)
	# fornello, lavandino, scaffale
	c.scatola(Vector3(1.8, 1.0, 0.8), "pietra", Color("a89888"), Arredi.T(Vector3(4.2, 0.5, -2.9)))
	c.cilindro(0.34, 0.3, 0.36, "metallo", Color("8a6a4a"), Arredi.T(Vector3(4.4, 1.2, -2.9)), 12)
	c.scatola(Vector3(0.5, 0.2, 0.06), "brace", Color("ff8a3c"), Arredi.T(Vector3(4.2, 0.4, -2.48)))
	c.luce(Vector3(4.2, 0.9, -1.8), Color("ff9a50"), 1.6, 4.5)
	c.blocca(Vector2(4.2, -2.9), Vector2(0.95, 0.45))
	c.scatola(Vector3(2.0, 0.95, 0.8), "assi", Color("7a9a94"), Arredi.T(Vector3(1.2, 0.48, -2.9)))
	c.scatola(Vector3(1.0, 0.12, 0.6), "intonaco", Color("f2ead8"), Arredi.T(Vector3(1.2, 0.98, -2.9)))
	c.blocca(Vector2(1.2, -2.9), Vector2(1.05, 0.45))
	for k in 2:
		c.scatola(Vector3(3.4, 0.08, 0.4), "legno", Arredi.LEGNO, Arredi.T(Vector3(0.6, 2.1 + k * 0.7, -3.3)))
		for i in 8:
			c.cilindro(0.13, 0.11, 0.26 + 0.06 * (i % 3), "intonaco", [Color("d08a70"), Color("e8dcc0"), Color("8ab0bc"), Color("c8a860")][(i + k) % 4], Arredi.T(Vector3(-0.8 + i * 0.4, 2.28 + k * 0.7, -3.3)), 8)
	# il barattolo dei bottoni, su un mobiletto
	c.scatola(Vector3(1.0, 1.0, 0.6), "assi", Color("8a6040"), Arredi.T(Vector3(-1.6, 0.5, -3.0)))
	c.cilindro(0.2, 0.2, 0.36, "vetro", Color("b8d8d0"), Arredi.T(Vector3(-1.6, 1.18, -2.95)), 10)
	for i in 9:
		c.sfera(0.045, "tela", [Arredi.ROSSO, Arredi.BLU, Arredi.OCRA, Arredi.VERDE][i % 4], Arredi.T(Vector3(-1.72 + (i % 3) * 0.11, 1.04 + (i / 3) * 0.08, -2.75)), 5)
	c.blocca(Vector2(-1.6, -3.0), Vector2(0.55, 0.35))
	c.scatola(Vector3(3.4, 0.04, 2.2), "tela", Color("b86a58"), Arredi.T(Vector3(TAVOLO.x, 0.02, TAVOLO.y + 0.1)))
	Arredi.polvere(self, Vector3(5, 1.6, 3), Vector3(0, 1.6, 0), Color(1, 0.95, 0.8, 0.5), 22, 0.04)

func _gente() -> void:
	if not giorno:
		persona("delia", Vector2(2.6, -1.9), recita.bind("casa_delia"), "giu")
		punto(Vector2(-0.6, 1.4), 1.6, "Apparecchia", recita.bind("casa_tavola"), "", 1.5)
		punto(Vector2(-1.6, -2.4), 1.8, "Guarda", recita.bind("casa_bottoni"), "", 1.7)
		punto(Vector2(-4.1, -2.6), 1.6, "Guarda", recita.bind("casa_finestra"), "", 2.4)
		return
	var dopo := Gioco.vale("c3_verita")
	persona("delia", Vector2(2.4, -1.9), recita.bind("casa_delia_m"), "su" if not dopo else "giu", "Parla", "c3_verita")
	persona("cala", Vector2(0.4, -2.1), recita.bind("casa_piatti"), "su", "Aiuta", "c3_verita")
	persona("elio", Vector2(5.0, 2.6), func() -> void: pass, "sx", "", "mai")
	gente.cala.fig.visible = dopo
	gente.elio.fig.visible = false
	gente.elio.ingombro.c = Vector2.INF
	punto(Vector2(5.4, 2.4), 1.5, "Esci", recita.bind("casa_esci"), "c3_verita", 2.0)

func nora_siede() -> void:
	await cammina("nora", Vector2(3.5, 0.6), 1.8)
	nora.verso = "sx"
	cam_fissa = Vector2(1.6, 0.4)
	cam_dist = 10.6
	Suoni.fx("tonfo", 1.4, 0.4)
	create_tween().tween_interval(1.6).finished.connect(func() -> void: Suoni.fx("schianto", 1.6, 0.5))

func entra_cala() -> void:
	dialogo.nascondi()
	Suoni.fx("tonfo", 1.2, 0.5)
	gente.cala.fig.visible = true
	gente.cala.fig.position = Vector3(5.2, 0, 2.6)
	await cammina("cala", Vector2(-2.6, 2.6))
	gente.cala.fig.verso = "dx"

func entra_elio() -> void:
	dialogo.nascondi()
	Suoni.fx("passo", 0.9)
	await get_tree().create_timer(0.7).timeout
	Suoni.fx("tonfo", 1.1, 0.6)
	gente.elio.fig.visible = true
	gente.elio.fig.position = Vector3(5.6, 0, 2.6)
	await cammina("elio", Vector2(4.7, 2.6), 1.6)
	gente.elio.fig.verso = "sx"
	nora.verso = "giu"

func elio_esce() -> void:
	dialogo.nascondi()
	await cammina("elio", Vector2(5.6, 2.6), 1.4)
	gente.elio.fig.visible = false
	gente.elio.ingombro.c = Vector2.INF
	Suoni.fx("tonfo", 0.9, 0.5)
	cam_fissa = null
	cam_dist = 11.4
	gente.delia.fig.verso = "giu"
	await cammina("cala", Vector2(-2.6, -1.4))   # intorno alla tavola, fino al lavandino
	await cammina("cala", Vector2(0.4, -2.1))
	gente.cala.fig.verso = "su"
