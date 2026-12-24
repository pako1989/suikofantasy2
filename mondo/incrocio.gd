extends Luogo
## In fondo al mare due strade si incrociano: a sinistra scende Santa Chiglia, a destra Ponteluce.

const PORTA := Vector2(-3.2, -2.0)
const SCALA := Vector2(3.6, -2.2)
var cuciture: Dictionary = {}

func costruisci() -> void:
	limiti = Rect2(-12.4, -2.3, 24.8, 7.8)
	limiti_cam = Rect2(-7.6, 0.3, 15.2, 2.4)
	cam_dist = 14.8
	cam_pitch = 13.0
	cam_alza = 2.6
	if pos == Vector2.ZERO:
		pos = Vector2(-0.6, 2.4)
	ambiente({"alto": Color("0a3050"), "mezzo": Color("1f6a86"), "basso": Color("58b0b4"), "sole_col": Color("e8fff0"), "sole": Vector3(0.0, 0.6, -1), "stelle": 0.0, "ambiente": Color("a4d0d8"), "forza_ambiente": 0.75, "nebbia": Color("2c7088"), "luce": Color("effff2"), "forza": 1.25, "angolo": Vector3(-58, 22, 0), "da": 24.0, "a": 80.0})
	c.zona = 1
	var g := RandomNumberGenerator.new()
	g.seed = 31
	for i in 26:   # a sinistra lastre chiare e conchiglie, a destra ciottoli grigi
		for k in 10:
			var x := -14.4 + i * 1.15 + (0.55 if k % 2 else 0.0)
			var di_qua := x + sin(k * 1.4) * 0.8 < 0.0
			c.zona = 1 if di_qua else 2
			var col := (Color("cdb48c") if di_qua else Color("8c94a0")).darkened(g.randf() * 0.18)
			c.scatola(Vector3(1.11, 0.2, 0.96), "pietra" if di_qua else "ciottoli", col, Arredi.T(Vector3(x, -0.1 - g.randf() * 0.03, -3.2 + k)))
			if di_qua and i * k % 7 == 3:
				c.sfera(0.09, "intonaco", Color("f6d8cc"), Arredi.T(Vector3(x + 0.2, 0.0, -3.0 + k)), 6)
	c.scatola(Vector3(46.0, 0.6, 34.0), "sabbia", Color("7a9088"), Arredi.T(Vector3(0, -0.55, -4.0)))
	_case()
	Arredi.pareti_acqua(c, 17.0, 15.0, -13.0)
	_scala()
	_cose()
	Arredi.polvere(self, Vector3(13, 4, 5), Vector3(0, 3, 0), Color(0.8, 1, 0.96, 0.6), 50, 0.05)
	_gente()
	Suoni.musica("incrocio")
	if not Gioco.vale("ic_inizio"):
		cartello("L'incrocio", "In fondo al mare")
		Gioco.dopo = "ic_inizio"

func _case() -> void:
	c.zona = 6
	Arredi.casa(c, -11.6, -5.4, 0.0, Arredi.BLU, 6.6, 4.4, 2.5, 1.95, 0.2)
	Arredi.casa(c, -9.6, -10.4, 0.8, Arredi.OCRA, 6.6, 4.4, 2.5, 1.95, 0.0, false)
	Arredi.casa(c, -16.0, -0.6, 0.0, Arredi.VERDE, 6.0, 4.2, 2.3, 1.9, 0.9)
	c.zona += 1
	Arredi.torre(c, Vector3(8.2, 0, -5.0), 3.4, 4.0, Color("b0a8b4"), -0.05, 1)
	Arredi.torre(c, Vector3(12.0, 0, -4.6), 3.2, 5.2, Color("a49cae"), -0.2, 2)
	c.zona += 1
	Arredi.torre(c, Vector3(15.8, 0, -1.4), 3.4, 3.8, Color("b8b0b4"), -0.7, 0)
	Arredi.torre(c, Vector3(9.8, 0.6, -10.0), 3.6, 5.6, Color("9a94a8"), 0.0, 3, false)
	# la casa con due facciate: metà intonaco bianco e chiglia rossa, metà pietra grigia. Una porta sola
	c.zona += 1
	var p := Vector3(PORTA.x, 0, -4.6)
	c.scatola(Vector3(2.6, 3.2, 3.0), "intonaco", Color("f4ead8"), Arredi.T(p + Vector3(-1.3, 1.6, 0)))
	c.scatola(Vector3(2.6, 4.0, 3.0), "pietra", Color("a49cae"), Arredi.T(p + Vector3(1.3, 2.0, 0)))
	c.scafo(3.4, 3.6, 1.5, 1.0, Arredi.ROSSO, Arredi.T(p + Vector3(-1.4, 3.2, 0)))
	c.cilindro(0.05, 2.0, 1.7, "scafo", Arredi.BLU, Arredi.T(p + Vector3(1.4, 4.8, 0), Vector3(0, PI / 4, 0)), 4)
	c.scatola(Vector3(1.36, 2.1, 0.14), "legno", Arredi.TRAVE, Arredi.T(p + Vector3(0, 1.05, 1.52)))
	c.scatola(Vector3(0.56, 1.9, 0.14), "assi", Arredi.ROSSO, Arredi.T(p + Vector3(-0.28, 0.98, 1.57)))
	c.scatola(Vector3(0.56, 1.9, 0.14), "assi", Arredi.BLU, Arredi.T(p + Vector3(0.28, 0.98, 1.57)))
	c.sfera(0.06, "metallo", Color("e0b44c"), Arredi.T(p + Vector3(0.0, 0.95, 1.68)), 8)
	for s: float in [-1.0, 1.0]:
		c.scatola(Vector3(0.7, 0.9, 0.1), "legno", Arredi.TRAVE, Arredi.T(p + Vector3(s * 1.6, 1.7, 1.5)))
		c.scatola(Vector3(0.54, 0.74, 0.1), "vetro", Color("ffd98a") if s < 0 else Color("7a90b8"), Arredi.T(p + Vector3(s * 1.6, 1.7, 1.54)))
	c.blocca(Vector2(p.x, p.z), Vector2(2.7, 1.6))
	Arredi.lampione(c, -7.4, -1.8, 0.0)
	Arredi.lampione(c, -11.6, 4.8, 0.0)
	Arredi.globo(c, 6.0, -1.8, 0.0)
	Arredi.globo(c, 11.8, 4.8, 0.0)

## La strada è cucita: un arco, il filo che lo chiude e, dietro, la scala che scende.
func _scala() -> void:
	c.zona += 1
	var p := Vector3(SCALA.x, 0, SCALA.y - 1.6)
	for s: float in [-1.0, 1.0]:
		for k in 5:
			c.scatola(Vector3(0.9, 0.7, 1.2), "pietra", (Color("cdb48c") if s < 0 else Color("8c94a0")).darkened(0.06 * (k % 3)), Arredi.T(p + Vector3(s * 1.7, 0.35 + k * 0.7, 0)))
	for i in 7:
		var a := PI * i / 6
		c.scatola(Vector3(0.95, 0.6, 1.2), "pietra", (Color("cdb48c") if i > 3 else Color("8c94a0")), Arredi.T(p + Vector3(cos(a) * 1.7, 3.5 + sin(a) * 1.0, 0), Vector3(0, 0, a - PI / 2)))
	c.scatola(Vector3(2.6, 4.4, 0.2), "tela", Color("0a2030"), Arredi.T(p + Vector3(0, 2.0, -1.4)))
	for i in 8:   # gradini in tondo, che scendono
		c.scatola(Vector3(2.3, 0.2, 0.36), "pietra", Color("7a8a94").darkened(0.09 * i), Arredi.T(p + Vector3(0.1 * i, 0.05 - i * 0.18, 0.5 - i * 0.24), Vector3(0, 0.1 * i, 0)))
	c.blocca(Vector2(p.x, p.z), Vector2(2.2, 0.8))
	if Gioco.vale("ic_vinto"):
		c.alone(p + Vector3(0, 1.2, 0.2), 3.4, Color(0.9, 0.95, 1.0, 0.4))
		return
	for i in 7:
		var y := 0.3 + i * 0.5
		c.tratto(p + Vector3(-1.3, y, 0.7), p + Vector3(1.3, y + 0.42, 0.7), 0.05, 0.05, "lume", Color("ffd97a"), 5)
		c.tratto(p + Vector3(1.3, y, 0.72), p + Vector3(-1.3, y + 0.42, 0.72), 0.05, 0.05, "lume", Color("ffe9a8"), 5)
	c.alone(p + Vector3(0, 1.8, 1.0), 4.6, Color(1.0, 0.84, 0.45, 0.5))
	c.luce(p + Vector3(0, 1.8, 1.8), Color("ffd98a"), 2.2, 6.0)

func _cose() -> void:
	c.zona += 1
	# lo scalino delle due Zita, i due banchi, i due forni
	c.scatola(Vector3(2.6, 0.36, 0.8), "pietra", Color("d8c8a8"), Arredi.T(Vector3(-8.4, 0.18, 0.0)))
	for q: Array in [[7.2, "Domani", "a8744a"], [10.4, "Dica", "7a5a3a"]]:
		c.scatola(Vector3(1.5, 0.95, 0.7), "assi", Color(q[2]), Arredi.T(Vector3(q[0], 0.47, -0.6)))
		c.scatola(Vector3(1.6, 0.08, 0.8), "legno", Arredi.TRAVE, Arredi.T(Vector3(q[0], 0.98, -0.6)))
		c.blocca(Vector2(q[0], -0.6), Vector2(0.8, 0.4))
		var l := Label3D.new()
		l.text = q[1]
		l.font_size = 40
		l.pixel_size = 0.006
		l.outline_size = 0
		l.modulate = Tema.INCHIOSTRO
		l.position = Vector3(q[0], 0.62, -0.19)
		add_child(l)
		c.scatola(Vector3(1.0, 0.36, 0.03), "tela", Color("f4ead2"), Arredi.T(Vector3(q[0], 0.62, -0.24)))
	for i in 5:
		c.sfera(0.05, "intonaco", Color("f4e04c"), Arredi.T(Vector3(10.1 + i * 0.12, 1.07, -0.4 + 0.08 * (i % 2))), 6)
	for q: Array in [[-1.0, 0.0], [1.0, 1.0]]:
		var o := Vector3(11.6 if q[1] else -11.6, 0, 1.4)
		c.sfera(0.9, "pietra", Color("b87a5a") if not q[1] else Color("8a8088"), Arredi.T(o + Vector3(0, 0.4, 0)), 12)
		c.scatola(Vector3(0.1, 0.5, 0.6), "brace", Color("ff8a3c"), Arredi.T(o + Vector3(-q[0] * 0.86, 0.5, 0)))
		c.luce(o + Vector3(-q[0] * 1.4, 0.9, 0.3), Color("ff9a50"), 1.8, 4.0)
		c.blocca_tondo(Vector2(o.x, o.z), 1.0)
	_cucito(1, Vector2(-9.4, 4.4))
	_cucito(2, Vector2(0.4, 4.6))
	_cucito(3, Vector2(8.6, 4.4))
	if not Gioco.vale("ic_perla"):
		c.sfera(0.1, "intonaco", Color("fbf8f0"), Arredi.T(Vector3(1.16, 0.14, 1.0)))
		c.sfera(0.1, "metallo", Color("20202c"), Arredi.T(Vector3(1.24, 0.14, 1.0)))
		c.alone(Vector3(1.2, 0.2, 1.1), 1.1, Color(0.95, 0.95, 1, 0.5))
	if not Gioco.vale("lettera_porta"):
		c.scatola(Vector3(0.34, 0.02, 0.3), "tela", Color("fbf6ea"), Arredi.T(Vector3(PORTA.x, 0.03, PORTA.y - 0.72), Vector3(0, 0.1, 0)))

## Due cose tenute insieme da un punto d'oro, che resta finché qualcuno non dice di chi erano.
func _cucito(n: int, p: Vector2) -> void:
	c.zona += 1
	var o := Vector3(p.x, 0, p.y)
	match n:
		1:
			Arredi.cassa(c, p.x, p.y, 0.0, 0.8, 0.1)
			for s: float in [-0.2, 0.2]:
				c.sfera(0.2, "tela", Color("b08a5a") if s < 0 else Color("7a7a90"), Arredi.T(o + Vector3(s, 0.94, 0.1)), 9)
				c.cilindro(0.09, 0.05, 0.12, "tela", Color("d8c090"), Arredi.T(o + Vector3(s, 1.17, 0.1)), 8)
		2:
			for s: float in [-1.0, 1.0]:
				c.scatola(Vector3(1.3, 0.1, 0.9), "assi", Arredi.LEGNO if s < 0 else Color("6a6878"), Arredi.T(o + Vector3(s * 0.65, 0.8 + s * 0.02, 0), Vector3(0, 0, s * 0.03)))
				c.scatola(Vector3(0.1, 0.8, 0.7), "legno", Arredi.TRAVE, Arredi.T(o + Vector3(s * 1.1, 0.4, 0)))
			c.cilindro(0.24, 0.18, 0.04, "intonaco", Color("f6f2e8"), Arredi.T(o + Vector3(0, 0.88, 0.1)), 14)
			c.cilindro(0.07, 0.09, 0.18, "vetro", Color("bfe0e4"), Arredi.T(o + Vector3(0.0, 0.99, 0.1)), 10)
			c.blocca(p, Vector2(1.3, 0.45))
		3:
			for s: float in [-0.35, 0.35]:
				var y := 1.5 + s * 0.8
				c.sfera(0.13, "biolume", Color("bfe8ff") if s < 0 else Color("fff0b0"), Arredi.T(o + Vector3(s, y, 0)), 10)
				c.tratto(o + Vector3(s + 0.12, y, 0), o + Vector3(s + 0.12, y + 0.7, 0), 0.025, 0.025, "biolume", Color("f0f8ff"), 5)
				c.alone(o + Vector3(s, y, 0.2), 1.3, Color(0.8, 0.94, 1, 0.5))
	if Gioco.vale("ic_punto%d" % n):
		return
	var k := Costruttore.new()
	var nodo := Node3D.new()
	var y: float = [0.0, 1.0, 0.95, 1.5][n]
	for s: float in [-1.0, 1.0]:
		k.tratto(o + Vector3(-0.3, y - 0.22 * s, 0.34), o + Vector3(0.3, y + 0.22 * s, 0.34), 0.04, 0.04, "lume", Color("ffd97a"), 5)
	k.alone(o + Vector3(0, y, 0.5), 2.0, Color(1.0, 0.84, 0.45, 0.6))
	k.posa(nodo)
	add_child(nodo)
	cuciture[n] = nodo

func _gente() -> void:
	seguaci(["lina", "ulisse", "rocco", "iride", "cala"] + (["sandro"] if Gioco.vale("sandro_dentro") else []))
	var z := persona("zita", Vector2(-8.9, 0.6), recita.bind("ic_zita"), "dx")
	z.name = "Zita"
	persona("zita_la", Vector2(-7.9, 0.7), recita.bind("ic_zita"), "sx")
	persona("usciere", Vector2(7.2, -1.3), recita.bind("ic_usciere"), "giu")
	persona("usciere_la", Vector2(10.4, -1.3), recita.bind("ic_usciere"), "giu")
	for id: String in ["usciere", "usciere_la"]:   # si parla da davanti al banco
		for x in punti:
			if x.get("chi", "") == id:
				x.r = 2.3
	persona("tino", Vector2(-5.2, 3.6), recita.bind("ic_bambini"), "dx")
	persona("pia", Vector2(-4.4, 3.9), recita.bind("ic_bambini"), "sx")
	persona("orso", Vector2(-10.2, 2.4), recita.bind("ic_orso"), "dx")
	persona("brando", Vector2(-9.4, 2.7), recita.bind("ic_orso"), "sx")
	for q: Array in [["abitante", 4.6, 3.2, "sx"], ["abitante_f", 5.4, 3.4, "sx"], ["profugo", -6.2, -1.2, "giu"], ["abitante", 11.0, 3.4, "sx"], ["profuga", -11.6, 3.8, "dx"]]:
		var f := metti(q[0], Vector2(q[1], q[2]), q[3])
		f.name = "%s%d" % [q[0], int(q[1] * 10)]
		c.blocca_tondo(Vector2(q[1], q[2]), 0.36)
	punto(PORTA, 1.8, "Raccogli", recita.bind("ic_lettera"), "!lettera_porta", 1.0)
	punto(Vector2(1.2, 1.0), 1.6, "Raccogli", recita.bind("ic_perla"), "!ic_perla", 0.8)
	punto(Vector2(-9.4, 4.0), 1.7, "Guarda", recita.bind("ic_punto1"), "", 2.0)
	punto(Vector2(0.4, 4.0), 1.8, "Guarda", recita.bind("ic_punto2"), "", 1.9)
	punto(Vector2(8.6, 4.0), 1.7, "Guarda", recita.bind("ic_punto3"), "", 2.6)
	punto(SCALA + Vector2(0, 0.3), 2.0, "Scala", recita.bind("ic_scala"), "", 3.0)

## Un punto si scioglie. Dopo il terzo, Cala ha una cosa da dire.
func scuce() -> void:
	dialogo.nascondi()
	for n: int in cuciture:
		if Gioco.vale("ic_punto%d" % n) and is_instance_valid(cuciture[n]):
			cuciture[n].queue_free()
	Suoni.fx("pagina")
	await get_tree().create_timer(0.7).timeout
	if Gioco.vale("ic_punto1 ic_punto2 ic_punto3 !fiducia_cala"):
		await _righe("ic_fiducia")
