extends Luogo
## L'ombra del faro di Santa Chiglia, sotto il mare: prima la scala, poi la stanza della lampada.

var dentro := false
var lampada: Figura
var _fiamma: Node3D
const PORTA := Vector2(8.6, -1.8)

func costruisci() -> void:
	dentro = Gioco.vale("fr_dentro")
	cam_dist = 14.6
	cam_pitch = 12.5
	cam_alza = 2.8
	var buio := Gioco.vale("fr_vinta") and Gioco.vale("causa_chiusa")
	ambiente({"alto": Color("0b0b1e"), "mezzo": Color("171732"), "basso": Color("282648"), "sole_col": Color("282648"), "sole": Vector3(0, -0.5, -1), "stelle": 0.0, "ambiente": Color("a4a4d0"), "forza_ambiente": 0.52 if buio else 0.8, "nebbia": Color("1a1a38"), "luce": Color("fff8e8") if dentro and not buio else Color("a4b0e0"), "forza": 0.5 if buio else 1.3 if dentro else 0.8, "angolo": Vector3(-38, -46, 0), "da": 22.0, "a": 70.0})
	if dentro:
		_stanza(buio)
		_gente_dentro()
		Suoni.musica("silenzio" if buio else "faro_rovescio")
		if not Gioco.vale("fr_causa"):
			Gioco.dopo = "fr_causa_inizio"
		return
	_scale()
	_gente_scale()
	Suoni.musica("faro_rovescio")
	if not Gioco.vale("fr_inizio"):
		cartello("Il faro rovescio", "Centonovantadue gradini, verso il basso")
		Gioco.dopo = "fr_inizio"

## Il pianerottolo: la scala a chiocciola passa sopra la testa, al contrario.
func _scale() -> void:
	limiti = Rect2(-11.0, -2.2, 21.4, 6.8)
	limiti_cam = Rect2(-6.4, 0.2, 12.4, 2.0)
	if pos == Vector2.ZERO:
		pos = Vector2(-9.0, 2.6)
	var g := RandomNumberGenerator.new()
	g.seed = 192
	c.zona = 1
	for i in 33:
		for k in 9:
			c.scatola(Vector3(1.16, 0.2, 0.96), "pietra", Color("8a86a4").darkened(g.randf() * 0.2), Arredi.T(Vector3(-19.0 + i * 1.2 + (0.6 if k % 2 else 0.0), -0.1, -3.0 + k)))
	c.scatola(Vector3(30.0, 0.4, 14.0), "pietra", Color("3a3856"), Arredi.T(Vector3(0, -0.5, 1.0)))
	for i in 31:   # la parete curva
		for k in 11:
			c.zona = 2 + i / 11
			var x := -21.6 + i * 1.44 + (0.72 if k % 2 else 0.0)
			c.scatola(Vector3(1.4, 0.86, 0.7), "pietra", Color("7a7696").darkened(g.randf() * 0.24), Arredi.T(Vector3(x, 0.44 + k * 0.88, -4.0 - 0.014 * x * x)))
	c.zona = 6
	for i in 26:   # i gradini appesi al soffitto
		var t := i / 25.0
		var p := Vector3(-12.0 + t * 21.0, 9.4 - t * 5.6 - sin(t * PI) * 0.8, -2.8 - sin(t * PI) * 0.6)
		c.scatola(Vector3(1.0, 0.24, 1.7), "pietra", Color("e0dcf0").darkened(0.12 * (i % 2)), Arredi.T(p, Vector3(0, 0.0, 0.02)))
		if i % 3 == 0:
			c.cilindro(0.04, 0.04, 1.1, "metallo", Arredi.FERRO, Arredi.T(p + Vector3(0, -0.6, 0.7)), 6)
		if i % 6 == 3:   # lanterne che bruciano verso il basso
			c.cilindro(0.14, 0.02, 0.34, "lume", Color("bcd0ff"), Arredi.T(p + Vector3(0, -1.0, 0.7)), 8)
			c.alone(p + Vector3(0, -1.1, 0.8), 2.6, Color(0.7, 0.8, 1.0, 0.5))
			c.luce(p + Vector3(0, -1.8, 1.8), Color("b4c4ff"), 2.4, 8.0)
	# la porta della stanza, con la luce che esce da sotto
	c.zona = 7
	var q := Vector3(PORTA.x, 0, PORTA.y - 1.5)
	c.scatola(Vector3(2.5, 3.5, 0.3), "legno", Arredi.TRAVE, Arredi.T(q + Vector3(0, 1.75, -0.2)))
	c.scatola(Vector3(2.0, 3.1, 0.3), "metallo", Color("8a6a3a"), Arredi.T(q + Vector3(0, 1.65, -0.1)))
	c.cilindro(0.34, 0.34, 0.1, "vetro", Color("fffbe8"), Arredi.T(q + Vector3(0, 2.3, 0.1), Vector3(PI / 2, 0, 0)), 14)
	c.scatola(Vector3(2.0, 0.14, 0.5), "lume", Color("fffbe8"), Arredi.T(q + Vector3(0, 0.06, 0.2)))
	c.alone(q + Vector3(0, 0.3, 0.8), 4.0, Color(1.0, 0.98, 0.9, 0.6))
	c.luce(q + Vector3(0, 0.8, 1.6), Color("fffbe8"), 2.6, 6.0)
	# casse d'olio di pietra, scrittoio, filo che scende
	for k: Array in [[-5.2, -1.6, 1.0], [-4.1, -1.8, 0.9], [-4.7, -0.9, 0.7]]:
		Arredi.cassa(c, k[0], k[1], 0.0, k[2], k[0])
	for i in 7:
		c.roccia(Vector3(-4.7 + (i % 3) * 0.18 - 0.2, 0.74, -0.9 + (i / 3) * 0.16 - 0.1), 0.1, Color("e4e0ff"), i)
	c.alone(Vector3(-4.7, 0.9, -0.6), 1.4, Color(0.9, 0.88, 1.0, 0.5))
	c.zona = 8
	c.scatola(Vector3(1.6, 0.08, 0.9), "assi", Color("8a4a34"), Arredi.T(Vector3(1.0, 0.86, -1.5)))
	for s: float in [-0.65, 0.65]:
		c.tratto(Vector3(1.0 + s, 0.0, -1.2), Vector3(1.0 - s * 0.4, 0.84, -1.6), 0.05, 0.05, "legno", Arredi.TRAVE, 5)
	c.scatola(Vector3(0.4, 0.02, 0.52), "tela", Color("fffaf0"), Arredi.T(Vector3(0.9, 0.91, -1.4), Vector3(0, 0.2, 0)))
	c.cilindro(0.06, 0.08, 0.12, "vetro", Color("28305a"), Arredi.T(Vector3(1.5, 0.95, -1.6)), 8)
	c.blocca(Vector2(1.0, -1.5), Vector2(0.9, 0.5))
	if not Gioco.vale("fr_perla"):
		c.sfera(0.1, "lume", Color("ffd9a0"), Arredi.T(Vector3(-1.8, 0.12, 4.0)))
		c.alone(Vector3(-1.8, 0.2, 4.1), 1.2, Color(1, 0.84, 0.6, 0.6))
	var a := Vector3(5.6, 10.0, -1.6)
	for i in 14:
		var b := Vector3(5.6 + sin(i * 0.8) * 0.3, 10.0 - i * 0.72, -1.6 + i * 0.05)
		c.tratto(a, b, 0.05, 0.05, "lume", Color("ffd97a"), 5)
		a = b
	Arredi.polvere(self, Vector3(11, 4, 4), Vector3(0, 3, 0), Color(0.8, 0.84, 1, 0.5), 40, 0.04)

func _gente_scale() -> void:
	seguaci(["lina", "ulisse", "rocco", "iride", "cala"] + (["sandro"] if Gioco.vale("sandro_dentro") else []))
	persona("tecla", Vector2(-6.6, 1.0), recita.bind("fr_tecla"), "sx")
	persona("lampista", Vector2(3.0, 0.4), recita.bind("fr_lampista"), "sx")
	punto(Vector2(-4.6, -0.4), 1.8, "Guarda", recita.bind("fr_casse"), "", 1.6)
	punto(Vector2(1.0, -0.7), 1.7, "Guarda", recita.bind("fr_scrittoio"), "", 1.7)
	punto(Vector2(-1.8, 4.0), 1.6, "Raccogli", recita.bind("fr_perla"), "!fr_perla", 0.8)
	for q: Array in [[5.2, -0.9], [6.3, -0.4]]:
		var f := metti("rocchetto", Vector2(q[0], q[1]), "sx", 0.9)
		f.name = "Rocchetto%d" % int(q[0] * 10)
		c.blocca_tondo(Vector2(q[0], q[1]), 0.5)
		if Gioco.vale("fr_rocchetti"):
			f.suona("ko")
	punto(Vector2(5.8, 0.4), 2.0, "Rocchetti", recita.bind("fr_rocchetti"), "", 2.0)
	punto(PORTA, 1.9, "Porta", recita.bind("fr_porta"), "", 3.4)

## Il pavimento era un soffitto: le travi a raggiera stanno sotto i piedi.
func _stanza(buio: bool) -> void:
	limiti = Rect2(-8.6, -2.4, 17.2, 7.4)
	limiti_cam = Rect2(-3.6, 0.2, 7.2, 2.4)
	if pos == Vector2.ZERO:
		pos = Vector2(0.0, 3.4)
	var g := RandomNumberGenerator.new()
	g.seed = 7
	c.zona = 1
	c.cilindro(12.4, 12.4, 0.3, "pietra", Color("8480a0"), Arredi.T(Vector3(0, -0.18, 0)), 40)
	for i in 16:
		var a := i * TAU / 16
		c.scatola(Vector3(10.0, 0.05, 0.3), "legno", Arredi.TRAVE, Arredi.T(Vector3(cos(a) * 6.6, 0.0, sin(a) * 6.6), Vector3(0, -a, 0)))
	c.anello(1.7, 2.1, "metallo", Color("c8963c"), Arredi.T(Vector3(0, 0.02, 0)))
	Arredi.tamburo(c, Vector3.ZERO, 11.0, 9.9, g)
	c.zona = 6
	if buio:   # il buco dove c'era la lampada, e il filo che scende
		c.cilindro(1.5, 1.5, 0.06, "tela", Color("06060f"), Arredi.T(Vector3(0, 0.03, 0)), 26)
		c.blocca_tondo(Vector2.ZERO, 1.6)
	else:
		c.scatola(Vector3(1.8, 0.1, 0.9), "assi", Color("8a4a34"), Arredi.T(Vector3(3.0, 0.9, -0.6)))
		c.scatola(Vector3(1.5, 0.86, 0.6), "legno", Arredi.TRAVE, Arredi.T(Vector3(3.0, 0.43, -0.7)))
		c.blocca(Vector2(3.0, -0.6), Vector2(1.0, 0.5))
	var a := Vector3(0.6, 11.0, -0.4)
	for i in 16:
		var b := Vector3(sin(i * 0.9) * 0.25, 11.0 - i * 0.74, -0.4)
		c.tratto(a, b, 0.06, 0.06, "lume", Color("ffd97a"), 5)
		a = b
	if buio:
		c.luce(Vector3(0, 1.4, 1.0), Color("ffe0a0"), 1.6, 7.0)
		c.alone(Vector3(0, 0.6, 0.4), 3.4, Color(1.0, 0.86, 0.5, 0.45))

func _gente_dentro() -> void:
	var fatta := Gioco.vale("causa_chiusa")
	seguaci(["lina", "ulisse", "rocco", "iride", "cala"] + (["sandro"] if Gioco.vale("sandro_dentro") else []))
	if not fatta:
		lampada = metti("lampada", Vector2(0.0, -1.2), "sx", 1.0)
		lampada.name = "Lampada"
		c.blocca(Vector2(0.0, -1.2), Vector2(1.6, 0.8))
		_fiamma = Node3D.new()
		var k := Costruttore.new()
		k.alone(Vector3(0, 3.4, -0.8), 9.0, Color(1.0, 0.99, 0.92, 0.7))
		k.luce(Vector3(0, 3.4, 0.6), Color("fffbe8"), 5.0, 14.0)
		k.posa(_fiamma)
		add_child(_fiamma)
	persona("anselmo", Vector2(3.0, 0.4) if not fatta else Vector2(4.0, 0.2), recita.bind("fr_anselmo"), "sx", "Parla", "causa_chiusa")
	persona("tecla", Vector2(5.6, 1.4), recita.bind("fr_anselmo"), "sx", "Parla", "mai")
	persona("diciassette", Vector2(5.0, 0.4) if fatta else Vector2(-8.0, 3.2), recita.bind("fr_anselmo"), "sx", "Parla", "causa_chiusa")
	if not fatta and Gioco.dopo != "fr_vinta_inizio":
		gente.diciassette.fig.visible = false
		gente.diciassette.ingombro.c = Vector2.INF
	for i in 8:
		var x := -7.4 + i * 1.3 + (4.4 if i > 3 else 0.0)
		var f := metti("lampista", Vector2(x, -2.0), "dx" if x < 0 else "sx")
		f.name = "Lampista%d" % i
		c.blocca_tondo(Vector2(x, -2.0), 0.36)
	if fatta:
		punto(Vector2(0.0, 1.5), 2.0, "Il filo", recita.bind("fr_botola"), "", 2.0)
	else:
		punto(Vector2(0.0, 0.8), 2.2, "Lampada", recita.bind("fr_ancora"), "fr_provato !fr_vinta", 4.0)
		if Gioco.dopo == "fr_vinta_inizio":
			gente.diciassette.fig.visible = false
			lampada.suona("ko")

func conta_causa() -> void:
	dialogo.nascondi()
	Gioco.segni.erase("causa_vinta")
	var n := range(1, 4).filter(func(i: int) -> bool: return Gioco.vale("causa%d" % i)).size()
	if n >= 2:
		Gioco.segna("causa_vinta")
	for i in 3:
		Suoni.fx("tonfo", 1.4 + 0.1 * i, 0.7 if i < n else 0.2)
		await get_tree().create_timer(0.35).timeout

## Se la causa è vinta, la lampada è sola; altrimenti metà dei lampisti resta a difenderla.
func scontro_lampada() -> void:
	await _regia("scontro", "lampada" if Gioco.vale("causa_vinta") else "lampada_dura")

func entra_diciassette() -> void:
	dialogo.nascondi()
	gente.diciassette.fig.visible = true
	gente.diciassette.fig.position = Vector3(-8.0, 0, 3.0)
	cam_fissa = Vector2(-2.4, 1.2)
	await cammina("diciassette", Vector2(1.6, 1.4), 2.4)
	gente.diciassette.fig.verso = "dx"
	cam_fissa = Vector2(1.8, 0.8)

func buio_faro() -> void:
	dialogo.nascondi()
	lampada.visible = false
	_fiamma.queue_free()
	var e := (get_tree().get_first_node_in_group("ambiente") as WorldEnvironment).environment
	var s := get_node("Sole") as DirectionalLight3D
	var w := create_tween().set_parallel()
	w.tween_property(e, "ambient_light_energy", 0.12, 1.2)
	w.tween_property(s, "light_energy", 0.1, 1.2)
	await w.finished
	create_tween().tween_property(e, "ambient_light_energy", 0.45, 7.0)   # poi si abituano gli occhi

func _seguito() -> void:
	var id := Gioco.dopo
	await super()
	if id == "fr_vinta_inizio":   # la stanza al buio, con il buco al posto della lampada
		occupato = true
		Gioco.vai("faro_rovescio", Vector2(0.6, 3.6))
