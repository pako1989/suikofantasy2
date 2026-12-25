extends Luogo
## La Salita: il quartiere asciutto di Ponteluce. Tre terrazze, due scale, e in cima il mare tutto intorno.

const A := 0.0
const B := 1.6
const C := 3.2
const LAMPIONI := [Vector2(-17.2, -2.5), Vector2(-11.4, -2.5), Vector2(-3.7, -2.8), Vector2(1.2, -2.8), Vector2(7.0, 4.9), Vector2(14.4, -2.5), Vector2(21.8, -2.5)]
const FOSCO := Vector2(-11.0, -1.3)
const SCALA := Vector2(-6.3, -0.6)
const SPECCHIO := Vector2(-1.0, -2.3)
var _armadio: Node3D
var _telo: Node3D
var _t := 0.0

func quota(x: float, z: float) -> float:
	if z > 7.0:
		return -7.0
	if x < -8.0:
		return A
	if x < -4.6:
		return A + ceilf((x + 8.0) / 0.425) * 0.2
	if x < 7.6:
		return B
	if x < 11.0:
		return B + ceilf((x - 7.6) / 0.425) * 0.2
	return C

func costruisci() -> void:
	limiti = Rect2(-18.6, -3.2, 42.0, 9.4)
	limiti_cam = Rect2(-13.0, 0.6, 31.0, 3.4)
	cam_su = 1.0
	if pos == Vector2.ZERO:
		pos = Vector2(-17.0, 2.6)
	ambiente({"alto": Color("3f86c8"), "mezzo": Color("9cd0dc"), "basso": Color("fdeccc"), "sole_col": Color("fff4d4"), "sole": Vector3(0.45, 0.34, -1), "stelle": 0.0, "ambiente": Color("c8d0e4"), "forza_ambiente": 0.86, "nebbia": Color("c4e0e4"), "luce": Color("ffe2b0"), "forza": 1.75, "angolo": Vector3(-46, 34, 0), "da": 36.0, "a": 190.0, "densita": 0.6})
	var acqua := Costruttore.acqua(self, Costruttore.assi(-60, 90, 3.0, 400), Costruttore.assi(-120, -8, 3.0, 400), func(_x: float, _z: float) -> float: return -14.0, 3)
	(get_node("Acqua") as Node3D).position.y = -8.0
	acqua.set_shader_parameter("cielo", Color("b8dce4"))
	acqua.set_shader_parameter("basso", Color("4fa8b8"))
	acqua.set_shader_parameter("fondo", Color("2a6a94"))
	_terrazze()
	_case()
	_panorama()
	_arredo()
	_scuola()
	_gente()
	Arredi.polvere(self, Vector3(22, 4, 6), Vector3(2, 4, 2), Color(1.0, 0.95, 0.8, 0.55), 55, 0.05)
	Suoni.musica("ponteluce_giorno")
	if not Gioco.vale("sl_visto"):
		cartello("La Salita", "Il quartiere asciutto")
		Gioco.dopo = "sl_inizio"

func _lastre(x0: float, x1: float, y: float, z0: float, z1: float) -> void:
	var nx := roundi((x1 - x0) / 1.7)
	var nz := roundi((z1 - z0) / 1.6)
	for i in nx:
		for k in nz:
			var col := Color("d0c0a4").darkened(fposmod(i * 0.37 + k * 0.23, 0.16))
			var w := (x1 - x0) / nx
			var d := (z1 - z0) / nz
			c.scatola(Vector3(w - 0.05, 0.5, d - 0.05), "ciottoli" if k in [2, 3] else "pietra", col, Arredi.T(Vector3(x0 + (i + 0.5) * w, y - 0.25, z0 + (k + 0.5) * d)))
	c.scatola(Vector3(x1 - x0, 0.4, z1 - z0), "pietra", Color("7a6c60"), Arredi.T(Vector3((x0 + x1) * 0.5, y - 0.32, (z0 + z1) * 0.5)))
	c.scatola(Vector3(x1 - x0, 9.0, 0.5), "pietra", Color("a8988c"), Arredi.T(Vector3((x0 + x1) * 0.5, y - 4.6, z1 + 0.1)))

func _terrazze() -> void:
	c.zona = 1
	_lastre(-24.0, -8.0, A, -8.0, 6.9)
	c.zona = 2
	_lastre(-4.6, 7.6, B, -8.0, 6.9)
	c.zona = 3
	_lastre(11.0, 28.0, C, -4.0, 6.9)
	c.zona = 4
	for q: Array in [[-8.0, A], [7.6, B]]:
		for i in 8:
			var x: float = q[0] + (i + 0.5) * 0.425
			var y: float = q[1] + (i + 1) * 0.2
			c.scatola(Vector3(0.44, 0.2, 9.6), "pietra", Color("e0d0b4").darkened(0.05 * (i % 2)), Arredi.T(Vector3(x, y - 0.1, 2.0)))
			c.scatola(Vector3(0.44, y + 1.6, 9.5), "pietra", Color("a89a88"), Arredi.T(Vector3(x, (y - 1.8) * 0.5, 2.0)))
		c.scatola(Vector3(3.6, 7.0, 0.5), "pietra", Color("a8988c"), Arredi.T(Vector3(q[0] + 1.7, q[1] - 2.6, 7.0)))
		c.scatola(Vector3(3.4, 5.0, 5.0), "pietra", Color("b4a494"), Arredi.T(Vector3(q[0] + 1.7, q[1] - 0.6, -5.4)))
	# i muri delle terrazze, dietro alle scale
	c.zona = 5
	for q: Array in [[-24.0, -8.4, A], [-4.2, 7.2, B], [11.4, 28.0, C]]:
		Citta.muretto(c, Vector2(q[0], 6.7), Vector2(q[1], 6.7), q[2])

func _case() -> void:
	c.zona = 10
	Citta.palazzo(c, Vector3(-14.8, A, -5.4), 5.8, 4.0, 4, 1, {"porta": -1.0, "tetto": Citta.TETTI[2], "accese": 0})
	# quattordici campanelli, e quattordici mani diverse
	for i in 14:
		var p := Vector3(-14.85 + (i % 2) * 0.34, 0.75 + (i / 2) * 0.2, -3.3)
		c.scatola(Vector3(0.24, 0.13, 0.04), "intonaco", [Color("f4ead2"), Color("e8c8a0"), Color("c8d8e0"), Color("f0d0c8")][i % 4], Arredi.T(p))
		c.sfera(0.035, "metallo", Color("e0b04a"), Arredi.T(p + Vector3(0.08, 0, 0.04)), 6)
	c.zona = 11
	Citta.palazzo(c, Vector3(-9.9, A, -5.6), 3.4, 3.8, 3, 2, {"porta": 0.4, "fronte": true, "accese": 0})
	c.zona = 12   # la bottega di Ersilia
	Citta.palazzo(c, Vector3(-1.2, B, -5.7), 4.8, 4.2, 3, 0, {"porta": 1.3, "tetto": Citta.TETTI[3], "accese": 0, "terra": false, "anta": Color("d86a5a")})
	for i in 9:
		c.scatola(Vector3(0.32, 0.05, 1.3), "tela", Color("d86a5a") if i % 2 else Color("f8efdc"), Arredi.T(Vector3(-3.0 + i * 0.33, B + 2.5, -3.1), Vector3(0.36, 0, 0)))
	c.scatola(Vector3(1.6, 0.42, 0.08), "assi", Color("f4e6c8"), Arredi.T(Vector3(0.2, B + 2.62, -3.12)))
	insegna("Ersilia", Vector3(0.2, B + 2.62, -3.06), 46)
	for i in 8:   # il palo a strisce
		c.cilindro(0.12, 0.12, 0.2, "intonaco", [Color("d84a4a"), Color("f8f0e4"), Color("4a7ab8"), Color("f8f0e4")][i % 4], Arredi.T(Vector3(0.95, B + 1.2 + i * 0.2, -3.2)), 10)
	for y: float in [1.06, 2.76]:
		c.sfera(0.17, "metallo", Color("d8a24a"), Arredi.T(Vector3(0.95, B + y, -3.2)), 10)
	c.zona = 13
	Citta.palazzo(c, Vector3(4.6, B, -5.9), 5.6, 4.0, 2, 3, {"porta": 1.6, "fronte": true, "tetto": Citta.TETTI[1], "accese": 0, "anta": Color("4a8a6a")})
	c.scatola(Vector3(0.9, 0.9, 0.7), "legno", Citta.TRAVE, Arredi.T(Vector3(4.6, B + 8.5, -4.2)))
	c.scatola(Vector3(2.0, 0.44, 0.08), "assi", Color("f4e6c8"), Arredi.T(Vector3(6.2, B + 2.66, -3.62)))
	insegna("Scuola", Vector3(6.2, B + 2.66, -3.56), 46)
	c.zona = 14
	Citta.palazzo(c, Vector3(12.8, C, -5.8), 3.6, 3.6, 2, 4, {"porta": 0.0, "tetto": Citta.TETTI[0], "accese": 0})
	for i in 12:   # la collina di case, dietro
		c.zona = 15 + i / 4
		var x := -25.0 + i * 3.5
		Citta.palazzo(c, Vector3(x, 1.8 + maxf(0.0, x + 8.0) * 0.08 + (i % 2) * 1.2, -11.6 - (i % 2) * 2.4), 4.0, 3.8, 3 + i % 2, i + 1, {"porta": false, "cieca": true, "fronte": i % 3 == 1, "accese": 0, "sfondo": true})

## Quello che si vede dal belvedere: i tetti di Ponteluce, più in basso, e il mare.
func _panorama() -> void:
	for i in 26:
		c.zona = 20 + i / 7
		var x := 13.0 + (i % 9) * 4.1 - (i / 9) * 2.0
		var z := -10.0 - (i / 9) * 5.6 - (i * 5 % 3) * 0.7
		Citta.palazzo(c, Vector3(x, -7.6 + (i * 7 % 4) * 0.35, z), 3.8, 3.6, 2 + (i * 3) % 2, i, {"porta": false, "cieca": true, "fronte": i % 3 == 0, "accese": 0, "sfondo": true})
	c.zona = 26
	for i in 9:   # il ponte storto, laggiù
		c.scatola(Vector3(1.1, 0.14, 1.2), "assi", Arredi.LEGNO, Arredi.T(Vector3(16.0 + i * 1.1, -6.2 + sin(i * 0.5) * 0.2, -30.0)))
	for i in 5:
		Arredi.nave_muta(c, Vector3(4.0 + i * 11.0, -8.6, -52.0 - (i % 2) * 9.0), 9.0, 0.3)

func _arredo() -> void:
	c.zona = 30
	var fatti := Gioco.vale("sl_specchi")
	for i in LAMPIONI.size():
		var p: Vector2 = LAMPIONI[i]
		Citta.lampione(c, Vector3(p.x, quota(p.x, p.y), p.y), i % 2 == 0 or fatti)
	c.zona = 31
	Citta.albero(c, Vector3(-19.6, A, -3.0), 4.6, Citta.FOGLIA, 2, Color("f8d0dc"))
	Citta.albero(c, Vector3(17.6, C, -2.4), 4.4, Color("78a84a"), 3, Color("f6e0a0"))
	for q: Array in [[-13.2, A, -2.9], [-8.6, A, -3.0], [2.0, B, -3.4], [7.0, B, -3.4], [11.6, C, 5.6], [23.0, C, 5.6]]:
		c.cilindro(0.3, 0.22, 0.44, "intonaco", Color("c8704a"), Arredi.T(Vector3(q[0], q[1] + 0.22, q[2])), 10)
		for k in 7:
			c.sfera(0.17, "tela", Citta.FOGLIA.darkened(0.1 * (k % 2)), Arredi.T(Vector3(q[0] + cos(k * 0.9) * 0.18, q[1] + 0.56, q[2] + sin(k * 0.9) * 0.14)), 6)
			c.sfera(0.09, "tela", Citta.FIORI[(k + int(q[0] + 30)) % 5], Arredi.T(Vector3(q[0] + cos(k * 0.9 + 0.4) * 0.24, q[1] + 0.7, q[2] + 0.08 + sin(k * 0.9) * 0.14)), 6)
	# i panni stesi, da una casa all'altra
	for q: Array in [[-13.4, 4.4, -2.9, -8.6], [-3.2, 6.2, -3.0, 3.4]]:
		c.tratto(Vector3(q[0], q[1], q[2]), Vector3(q[3], q[1], q[2]), 0.025, 0.025, "tela", Color("e8e0d0"), 4)
		for i in 7:
			var x := lerpf(q[0], q[3], (i + 0.7) / 7.4)
			c.scatola(Vector3(0.5, 0.62 + 0.14 * (i % 3), 0.03), "tela", [Color("f4ead6"), Color("d86a5a"), Color("8ab0c8"), Color("f0d080"), Color("f4ead6"), Color("9ab87a"), Color("c890a8")][i], Arredi.T(Vector3(x, q[1] - 0.36 - 0.07 * (i % 3), q[2]), Vector3(0.06 * (i % 3 - 1), 0.08 * (i % 2), 0)))
	# la panca del belvedere
	c.zona = 32
	c.scatola(Vector3(2.6, 0.12, 0.6), "assi", Arredi.LEGNO, Arredi.T(Vector3(19.8, C + 0.5, -1.9)))
	for x: float in [18.8, 20.8]:
		c.scatola(Vector3(0.14, 0.5, 0.5), "legno", Citta.TRAVE, Arredi.T(Vector3(x, C + 0.25, -1.9)))
	c.blocca(Vector2(19.8, -1.9), Vector2(1.4, 0.4))
	Citta.muretto(c, Vector2(14.8, -3.7), Vector2(28.0, -3.7), C, false)
	c.scatola(Vector3(17.0, 12.0, 0.5), "pietra", Color("a8988c"), Arredi.T(Vector3(20.0, C - 6.2, -4.0)))
	# la sedia che gira, e lo specchio
	c.zona = 33
	c.cilindro(0.4, 0.45, 0.08, "metallo", Arredi.FERRO, Arredi.T(Vector3(SPECCHIO.x - 1.5, B + 0.04, SPECCHIO.y + 1.1)), 12)
	c.cilindro(0.07, 0.07, 0.5, "metallo", Color("c8c8d0"), Arredi.T(Vector3(SPECCHIO.x - 1.5, B + 0.3, SPECCHIO.y + 1.1)), 8)
	c.scatola(Vector3(0.7, 0.14, 0.66), "tela", Color("b03a4a"), Arredi.T(Vector3(SPECCHIO.x - 1.5, B + 0.6, SPECCHIO.y + 1.1)))
	c.scatola(Vector3(0.12, 0.8, 0.66), "tela", Color("b03a4a"), Arredi.T(Vector3(SPECCHIO.x - 1.84, B + 1.0, SPECCHIO.y + 1.1)))
	c.blocca_tondo(SPECCHIO + Vector2(-1.5, 1.1), 0.5)
	if not Gioco.vale("sl_spec2"):
		var s := Vector3(SPECCHIO.x - 1.5, B, -3.15)
		c.scatola(Vector3(1.5, 2.0, 0.12), "legno", Color("a8743c"), Arredi.T(s + Vector3(0, 1.3, 0)))
		c.scatola(Vector3(1.26, 1.76, 0.14), "vetro", Color("bcd8e4"), Arredi.T(s + Vector3(0, 1.3, 0.02)))
		_telo = _pezzo(func(d: Costruttore) -> void:
			d.scatola(Vector3(1.66, 2.0, 0.05), "tela", Color("f0e8dc"), Arredi.T(s + Vector3(0, 1.36, 0.14)))
			for i in 5:
				d.cilindro(0.08, 0.13, 1.9, "tela", Color("e4dacb"), Arredi.T(s + Vector3(-0.66 + i * 0.33, 1.3, 0.16)), 8))
	# l'armadio della Traslochi Concordia
	_armadio = _pezzo(func(d: Costruttore) -> void: armadio(d, Vector3.ZERO, Gioco.vale("sl_spec1")))
	if Gioco.vale("sl_spec1"):
		_armadio.position = Vector3(-3.0, B, 0.4)
		c.blocca(Vector2(-3.0, 0.4), Vector2(0.9, 0.5))
	else:
		_armadio.position = Vector3(SCALA.x, quota(SCALA.x, 0) + 0.1, SCALA.y - 0.9)
		_armadio.rotation.z = 0.2
		c.blocca(SCALA + Vector2(0, -0.9), Vector2(1.0, 0.55))

func _pezzo(fa: Callable) -> Node3D:
	var n := Node3D.new()
	var d := Costruttore.new()
	fa.call(d)
	d.posa(n)
	add_child(n)
	return n

static func armadio(d: Costruttore, p: Vector3, vuoto := false) -> void:
	var b := Arredi.T(p)
	var legno := Color("8f5a34")
	d.scatola(Vector3(1.7, 2.5, 0.8), "assi", legno, b * Arredi.T(Vector3(0, 1.35, 0)))
	d.scatola(Vector3(1.94, 0.18, 1.0), "legno", legno.darkened(0.25), b * Arredi.T(Vector3(0, 2.66, 0)))
	d.scatola(Vector3(1.0, 0.3, 0.16), "legno", legno.darkened(0.12), b * Arredi.T(Vector3(0, 2.86, 0.38)))
	d.scatola(Vector3(1.84, 0.2, 0.94), "legno", legno.darkened(0.25), b * Arredi.T(Vector3(0, 0.1, 0)))
	for s: float in [-1.0, 1.0]:
		d.scatola(Vector3(0.74, 2.2, 0.06), "assi", legno.lightened(0.12), b * Arredi.T(Vector3(s * 0.4, 1.38, 0.42)))
		d.sfera(0.05, "metallo", Color("e0b04a"), b * Arredi.T(Vector3(s * 0.08, 1.3, 0.48)), 6)
	d.scatola(Vector3(0.54, 1.6, 0.04), "assi" if vuoto else "vetro", legno.darkened(0.2) if vuoto else Color("bcd8e4"), b * Arredi.T(Vector3(0.4, 1.5, 0.46)))
	for y: float in [0.8, 1.9]:
		d.scatola(Vector3(1.76, 0.07, 0.94), "tela", Color("d8c08a"), b * Arredi.T(Vector3(0, y, 0.02)))

## Il cortile della scuola: la lavagna, due banchi, e una macchia di sole che scappa.
func _scuola() -> void:
	c.zona = 40
	c.scatola(Vector3(1.9, 1.3, 0.1), "legno", Citta.TRAVE, Arredi.T(Vector3(3.2, B + 1.5, -3.5)))
	c.scatola(Vector3(1.7, 1.1, 0.12), "intonaco", Color("2f4a44"), Arredi.T(Vector3(3.2, B + 1.5, -3.48)))
	insegna("LUCE\nparola antica", Vector3(3.2, B + 1.5, -3.4), 40)
	get_child(-1).modulate = Color("f0ece0")
	for q: Array in [[2.8, 3.8], [5.6, 4.6]]:
		c.scatola(Vector3(1.5, 0.1, 0.6), "assi", Arredi.LEGNO, Arredi.T(Vector3(q[0], B + 0.6, q[1])))
		for s: float in [-0.6, 0.6]:
			c.scatola(Vector3(0.1, 0.6, 0.5), "legno", Citta.TRAVE, Arredi.T(Vector3(q[0] + s, B + 0.3, q[1])))
		c.blocca(Vector2(q[0], q[1]), Vector2(0.85, 0.4))
	if not Gioco.vale("sl_spec3"):
		var d := Costruttore.new()
		d.alone(Vector3.ZERO, 0.9, Color(1.0, 0.95, 0.7, 0.95))
		d.sfera(0.13, "lume", Color("fffbe0"), Arredi.T(Vector3.ZERO).scaled_local(Vector3(1, 1, 0.2)), 10)
		var n := Node3D.new()
		d.posa(n)
		add_child(n)
		n.name = "Lucciola"

func _process(dt: float) -> void:
	super(dt)
	_t += dt
	var l := get_node_or_null("Lucciola") as Node3D
	if l:
		l.position = Vector3(5.4 + sin(_t * 1.3) * 1.5 + sin(_t * 3.1) * 0.3, B + 1.2 + sin(_t * 1.9) * 0.6, -3.6)

func _comparsa(id: String, x: float, z: float, verso := "giu") -> void:
	metti(id, Vector2(x, z), verso)
	c.blocca_tondo(Vector2(x, z), 0.35)

func _gente() -> void:
	seguaci(["cala"])
	var su := Gioco.vale("sl_spec1")
	persona("fosco", FOSCO, recita.bind("sl_fosco"), "giu")
	persona("primo", Vector2(-1.7, 0.9) if su else SCALA + Vector2(-1.5, -0.5), recita.bind("sl_trasloco"), "sx" if su else "dx")
	persona("secondo", Vector2(-4.2, 0.9) if su else SCALA + Vector2(1.5, -0.5), func() -> void: pass, "dx" if su else "sx", "", "mai")
	persona("ersilia", SPECCHIO + Vector2(-0.1, 0.9), recita.bind("sl_ersilia"), "sx")
	persona("maestro", Vector2(2.0, -1.7), recita.bind("sl_maestro"), "giu")
	persona("bimba", Vector2(5.4, -0.6), recita.bind("sl_bambini"), "su")
	persona("amabile", Vector2(-14.2, -2.3), recita.bind("sl_campanelli"), "giu")
	for q: Array in [["bimbo", 6.4, -1.4, "su"], ["bimba2", 4.7, -1.5, "dx"], ["bimbo", 2.7, 3.0, "giu"], ["abitante_f", -9.8, 4.6, "sx"], ["profugo", 12.6, -2.6, "giu"], ["abitante", 16.2, 4.4, "dx"]]:
		_comparsa(q[0], q[1], q[2], q[3])
	punto(Vector2(19.8, -1.2), 1.8, "Siediti", recita.bind("sl_belvedere"), "", 1.4)
	punto(Vector2(-18.0, 3.4), 2.0, "Scendi", recita.bind("sl_uscita"), "", 1.4)

# --- regia ---------------------------------------------------------------------

func armadio_su() -> void:
	dialogo.nascondi()
	for i in 3:
		var w := create_tween()
		w.tween_property(_armadio, "position", _armadio.position + Vector3(0.425, 0.2, 0), 0.5).set_trans(Tween.TRANS_BACK)
		Suoni.fx("tonfo", 0.8 + i * 0.1, 0.6)
		await w.finished
		await get_tree().create_timer(0.25).timeout
	await Gioco.velo(1.0, 0.4)
	_armadio.position = Vector3(-3.0, B, 0.4)
	_armadio.rotation.z = 0.0
	for q: Array in [["primo", Vector2(-1.7, 0.9), "sx"], ["secondo", Vector2(-4.2, 0.9), "dx"]]:
		_sposta(q[0], q[1], q[2])
	for o in c.ostacoli:
		if o.has("c") and o.c.distance_to(SCALA + Vector2(0, -0.9)) < 0.01:
			o.c = Vector2(-3.0, 0.4)
	pos = Vector2(-2.9, 2.6)
	nora.position = Vector3(pos.x, B, pos.y)
	nora.verso = "su"
	compagni[0].position = Vector3(-3.9, B, 2.9)
	for i in scia.size():
		scia[i] = pos
	_camera(1.0)
	await Gioco.velo(0.0, 0.5)

func _sposta(id: String, p: Vector2, verso: String) -> void:
	var g: Dictionary = gente[id]
	g.pos = p
	g.ingombro.c = p
	g.fig.position = Vector3(p.x, suolo(p), p.y)
	g.fig.verso = verso
	for x in punti:
		if x.get("chi", "") == id:
			x.pos = p

func specchio_scoperto() -> void:
	dialogo.nascondi()
	Suoni.fx("pagina", 0.7)
	var w := create_tween().set_parallel()
	w.tween_property(_telo, "position:y", -1.7, 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	w.tween_property(_telo, "scale:y", 0.3, 0.7)
	await w.finished
	_telo.visible = false

## Il pezzo di sole che salta da un lampione all'altro.
func lampo() -> void:
	dialogo.nascondi()
	var d := Costruttore.new()
	d.sfera(0.2, "lume", Color("fffbe0"), Arredi.T(Vector3.ZERO), 10)
	d.alone(Vector3(0, 0, 0.2), 4.0, Color(1.0, 0.94, 0.7, 1.0))
	var n := Node3D.new()
	d.posa(n)
	add_child(n)
	var v: Array = LAMPIONI.slice(0, 5)
	v.reverse()
	for i in v.size():
		var p: Vector2 = v[i]
		var a := Vector3(p.x, quota(p.x, p.y) + 3.0, p.y + 0.3)
		if i == 0:
			n.position = a
		cam_fissa = Vector2(clampf(p.x, -12.0, 4.0), 1.6)
		var w := create_tween()
		w.tween_property(n, "position", a, 0.42).set_trans(Tween.TRANS_SINE)
		Suoni.fx("premio", 0.9 + i * 0.12, 0.5)
		await w.finished
		await get_tree().create_timer(0.14).timeout
	n.queue_free()
	cam_fissa = null
