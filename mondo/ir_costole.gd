extends LuogoIride
## La Costolaia: lo scheletro di una balena che fa da casa. La sera c'è il fuoco; più tardi, il buio.

const FUOCO := Vector2(0.0, 3.2)
const FALSA := Vector2(14.2, 0.4)
const NEL_BUIO := {"ottavio": Vector2(10.0, 5.6), "nerina": Vector2(-10.0, -1.5), "tazio": Vector2(9.0, -2.4)}
var buio := false                     # la seconda parte della notte
var acceso := false                   # le tre fiammelle
var falsa: Node3D
var _n := FastNoiseLite.new()
var _lumi: Array[OmniLight3D] = []
var _aria: WorldEnvironment

func _init() -> void:
	super()
	_n.seed = 5
	_n.frequency = 0.02

func quota(x: float, z: float) -> float:
	var h := 0.18 + _n.get_noise_2d(x * 5.0, z * 5.0) * 0.18 + _n.get_noise_2d(x * 22.0, z * 22.0) * 0.03
	h += smoothstep(-5.6, -11.0, z + _n.get_noise_2d(x * 7.0, 9.0) * 2.0) * 1.8
	h -= smoothstep(9.0, 14.0, z) * 1.2
	return h

func colore_suolo(x: float, z: float, _y: float) -> Color:
	var k := _n.get_noise_2d(x * 9.0 + 50.0, z * 9.0) * 0.5 + 0.5
	var a := Color("b8a08c").lerp(Color("e0ccac"), k)
	a = a.lerp(Color("6a7a78"), smoothstep(0.6, 0.82, _n.get_noise_2d(x * 14.0, z * 14.0 + 80.0) * 0.5 + 0.5) * 0.6)
	return a.lerp(Color("4a3a38"), smoothstep(2.6, 0.8, Vector2(x, z).distance_to(FUOCO)) * 0.6)

func costruisci() -> void:
	buio = Gioco.vale("ir_buio")
	acceso = Gioco.vale("ir_bui_visto")
	limiti = Rect2(-18.0, -4.6, 36.0, 12.0)
	limiti_cam = Rect2(-10.5, 0.2, 21.0, 4.4)
	if pos == Vector2.ZERO:
		pos = Vector2(0.0, 4.8) if buio else Vector2(-16.0, 2.6)
	con_compagni = false
	if buio:
		ambiente({"alto": Color("04061a"), "mezzo": Color("0a1030"), "basso": Color("141c3c"), "sole_col": Color("8a9cd8"), "sole": Vector3(-0.5, 0.4, -1), "stelle": 0.9, "ambiente": Color("5a6cc0"), "forza_ambiente": 0.3 if acceso else 0.16, "nebbia": Color("080c22"), "luce": Color("7088d8"), "forza": 0.28 if acceso else 0.12, "angolo": Vector3(-48, -30, 0), "da": 12.0, "a": 34.0, "densita": 1.0})
	else:
		ambiente({"alto": Color("2a2a66"), "mezzo": Color("b0587a"), "basso": Color("ffb070"), "sole_col": Color("ffe0a0"), "sole": Vector3(0.3, 0.1, -1), "stelle": 0.5, "ambiente": Color("a890c4"), "forza_ambiente": 0.7, "nebbia": Color("c87a78"), "luce": Color("ffa468"), "forza": 1.35, "angolo": Vector3(-26, 34, 0), "da": 20.0, "a": 74.0, "densita": 0.8})
	for x in get_children():
		if x is WorldEnvironment:
			_aria = x
	Costruttore.distesa(self, Costruttore.assi(-26, 28, 0.42, 160), Costruttore.assi(-15, 12, 0.42, 160), quota, colore_suolo, "sabbia", 6)
	if not buio:
		Arredi.mare_in_piedi(self, Color("c87a88"), Color("4a3a78"), Color("ffe4c8"))
	_balena()
	_campo()
	if buio:
		_gente_buio()
	else:
		_gente_sera()
	if sfondo:
		return
	Suoni.musica("silenzio" if buio else "bracciamare_sera")
	if buio:
		arrivo("ir_buio_visto", "", "", "ir_bui_inizio")
	else:
		arrivo("ir_cos_vista", "La Costolaia", "Un posto per la notte", "ir_cos_inizio")

func cartello(t: String, sotto: String) -> void:
	if t != "":
		super(t, sotto)

## Costole che salgono da dietro e si piegano sopra la testa; davanti restano solo i monconi.
func _balena() -> void:
	var osso := Color("f0e4cc")
	for i in 12:
		c.zona = 10 + i / 3
		var x := -16.5 + i * 3.0
		var k := 1.0 - absf(i - 6.5) * 0.045
		var prima := Vector3(x, 0.0, -6.4)
		for q in 9:
			var a := (q + 1) / 9.0 * 2.15
			var p := Vector3(x + 0.35 * sin(a * 1.4) + 0.12 * (i % 3 - 1) * q * 0.3, sin(a * 0.86) * 8.2 * k, -6.4 + (1.0 - cos(a)) * 5.4 * k - 0.5 * sin(a))
			c.tratto(prima, p, 0.44 - q * 0.036, 0.41 - q * 0.036, "intonaco", osso.darkened(0.04 * (i % 3) + 0.015 * (9 - q)), 9)
			prima = p
		c.blocca_tondo(Vector2(x, -6.2), 0.6)
		if i % 2 == 0:
			var h := 0.7 + (i * 5 % 4) * 0.32
			c.tratto(Vector3(x + 0.4, -0.3, 8.6), Vector3(x + 0.5, h, 8.2), 0.4, 0.26, "intonaco", osso.darkened(0.12), 9)
	# le vertebre, mezze sepolte
	c.zona = 16
	for i in 24:
		var x := -17.0 + i * 1.5
		c.cilindro(0.62, 0.62, 0.8, "intonaco", osso.darkened(0.1 + 0.05 * (i % 2)), Arredi.T(Vector3(x, 0.35, -7.0), Vector3(0, 0, PI / 2)), 10)
		c.scatola(Vector3(0.36, 1.0, 0.22), "intonaco", osso.darkened(0.12), Arredi.T(Vector3(x, 1.1, -7.2), Vector3(-0.3, 0, 0)))
	# il cranio, a destra: due mandibole lunghe e l'occhio vuoto
	c.zona = 17
	for s: float in [-1.0, 1.0]:
		var prima := Vector3(20.0, 0.9, 0.6 + s * 3.0)
		for q in 7:
			var u := (q + 1) / 7.0
			var p := Vector3(20.0 + u * 12.0, 0.9 + sin(u * PI) * 0.9, 0.6 + s * 3.0 * (1.0 - u * u * 0.9))
			c.tratto(prima, p, 0.5 - 0.03 * q, 0.47 - 0.03 * q, "intonaco", osso.darkened(0.08), 9)
			prima = p
	c.forma(Arredi._uovo(), "intonaco", osso.darkened(0.05), Arredi.T(Vector3(21.0, 2.4, -2.6)).scaled_local(Vector3(9.0, 7.0, 7.0)))
	c.sfera(0.9, "tela", Color("241a30"), Arredi.T(Vector3(19.6, 2.9, -0.2)), 12)
	var g := RandomNumberGenerator.new()
	g.seed = 3
	for i in 22:
		var x := g.randf_range(-22, 22)
		var z := g.randf_range(-5.6, -4.6) if i % 2 else g.randf_range(7.4, 9.0)
		c.zona = 20 + int((x + 24.0) / 12.0)
		if i % 3 == 0:
			var r := g.randf_range(0.25, 0.7)
			c.roccia(Vector3(x, quota(x, z) + r * 0.1, z), r, Color("8a8088"), i, 0.7)
		else:
			Arredi.alga(c, x, z, quota(x, z), g.randf_range(0.4, 1.2), Color("5a8a6a") if i % 2 else Color("9a5a78"), i)

func _campo() -> void:
	c.zona = 30
	var y := quota(FUOCO.x, FUOCO.y)
	var p := Vector3(FUOCO.x, y, FUOCO.y)
	for i in 9:
		var a := i * TAU / 9
		c.roccia(p + Vector3(cos(a) * 0.75, 0.08, sin(a) * 0.75), 0.2, Color("6a6468"), i, 0.8)
	for i in 6:
		var a := i * TAU / 6
		c.tratto(p + Vector3(cos(a) * 0.5, 0.06, sin(a) * 0.5), p + Vector3(0, 0.45, 0), 0.08, 0.05, "legno" if buio or i % 2 else "brace", Color("2a2226") if buio else Color("d8602a") if i % 2 == 0 else Arredi.TRAVE)
	if not buio:
		c.alone(p + Vector3(0, 0.6, 0.5), 5.4, Color(1, 0.6, 0.3, 0.6))
		c.luce(p + Vector3(0, 1.3, 0.6), Color("ff9a50"), 4.2, 12.0)
		Arredi.polvere(self, Vector3(0.4, 0.4, 0.4), p + Vector3(0, 0.8, 0), Color(1, 0.6, 0.25, 0.9), 26, 0.07).gravity = Vector3(0, 0.5, 0)
	c.blocca_tondo(FUOCO, 0.9)
	load("res://mondo/ir_borgo.gd").pentola(c, Vector3(2.3, quota(2.3, 6.4), 6.4), buio)
	c.blocca_tondo(Vector2(2.3, 6.4), 0.5)
	tavola(Vector2(-12.4, -3.4), "ir_cos_tavola", 0.1)
	perla(Vector2(13.6, -3.8), quota(13.6, -3.8) + 0.9, "ir_cos_perla", "ir_cos_perla", Color("d0f0ff"))
	for i in 5:   # le coperte stese
		var q := Vector2(-5.4 + i * 2.4, 6.2 + 0.3 * (i % 2))
		c.scatola(Vector3(1.7, 0.07, 0.8), "tela", [Color("d8604c"), Color("3f9a94"), Color("e0a040"), Color("7a4488"), Color("4a7fb0")][i], Arredi.T(Vector3(q.x, quota(q.x, q.y) + 0.06, q.y), Vector3(0, 0.15 * (i % 3 - 1), 0)))

func _gente_sera() -> void:
	var prima := not Gioco.vale("ir_cos_inizio")
	persona("tazio", Vector2(9.5, 1.0), recita.bind("ir_cos_tazio"), "dx")
	persona("nerina", Vector2(-3.0, 4.4), recita.bind("ir_cos_nerina"), "dx")
	persona("ottavio", Vector2(3.2, 4.6), recita.bind("ir_cos_ottavio"), "sx")
	persona("costanzo", Vector2(-6.6, 0.6), recita.bind("ir_cos_costanzo"), "giu")
	persona("pepe", Vector2(1.2, 6.2), recita.bind("ir_cos_pepe"), "su")
	# la canna fasciata nelle coperte
	c.zona = 31
	c.cilindro(0.3, 0.3, 3.4, "tela", Color("8a7a5a"), Arredi.T(Vector3(-6.6, quota(-6.6, -0.4) + 0.32, -0.4), Vector3(0, 0.12, PI / 2)), 10)
	c.blocca(Vector2(-6.6, -0.4), Vector2(1.7, 0.3))
	punto(Vector2(-1.8, 6.6), 1.5, "Dormi", recita.bind("ir_cos_dormi"), "ir_cos_inizio", 0.9)
	if prima:
		pass

## La prima chiacchierata apre la notte: quando ne restano abbastanza, si può dormire.
func controlla_sera() -> void:
	if Gioco.vale("ir_cos_tazio ir_sera1"):
		avviso("Ora puoi dormire" if Gioco.vale("ir_sera2") else "C'è legna per un'altra chiacchierata, o per dormire")

# --- il buio --------------------------------------------------------------------

func _gente_buio() -> void:
	for id: String in NEL_BUIO:
		var p: Vector2 = NEL_BUIO[id]
		if acceso:
			continue
		if Gioco.vale("ir_bui_" + id):
			seguaci([id])
			continue
		var f := persona(id, p, recita.bind("ir_bui_" + id), "sx", "Tendi la mano")
		f.visible = false
		eco(p, 0.5, Color("ffe0a8"), "!ir_bui_" + id, "", true)
	if acceso:
		seguaci(["nerina", "ottavio", "tazio", "costanzo", "pepe"])
	falsa = Node3D.new()
	add_child(falsa)
	falsa.position = Vector3(FALSA.x, 1.5, FALSA.y)
	var k := Costruttore.new()
	k.sfera(0.2, "lume", Color("ffe0a0"), Arredi.T(Vector3.ZERO), 10)
	k.alone(Vector3(0, 0, 0.2), 3.4, Color(1, 0.75, 0.4, 0.7))
	k.luce(Vector3(0, 0, 0.6), Color("ffc070"), 1.3, 4.6)
	k.posa(falsa, false)
	falsa.visible = not Gioco.vale("ir_bui_vinto")
	punto(FALSA + Vector2(-0.8, 0), 2.0, "Avvicinati", recita.bind("ir_bui_falsa"), "!ir_bui_visto", 2.2)
	innesco(Rect2(-20, -6, 40, 16), "ir_bui_tutti", "ir_bui_ottavio ir_bui_nerina ir_bui_tazio !ir_bui_tutti")
	punto(FALSA + Vector2(-0.8, 0), 2.6, "Avvicinati", recita.bind("ir_bui_ancora"), "ir_bui_visto", 2.2)
	# un filo di luce su Iride, perché chi gioca la veda
	_lume(Vector2.ZERO, Color("a0b4ff"), 2.4 if not acceso else 0.0, 4.2)
	for q: Array in [[-1.4, 0.4], [0.2, 1.2], [1.6, 0.3]]:
		_lume(Vector2(q[0], q[1]), Color("ffb060"), 2.2 if acceso else 0.0, 6.5)

func _lume(p: Vector2, col: Color, forza: float, raggio: float) -> void:
	var o := OmniLight3D.new()
	o.light_color = col
	o.light_energy = forza
	o.omni_range = raggio
	o.light_specular = 0.0
	o.set_meta("p", p)
	add_child(o)
	_lumi.append(o)

func _process(dt: float) -> void:
	super(dt)
	for i in _lumi.size():
		var p: Vector2 = _lumi[i].get_meta("p")
		_lumi[i].position = Vector3(pos.x + p.x, suolo(pos) + (2.0 if i == 0 else 1.7) + 0.05 * sin(_orologio * 7.0 + i), pos.y + p.y + (1.3 if i == 0 else 0.9))
	if falsa:
		falsa.position = Vector3(FALSA.x + sin(_orologio * 0.8) * 0.3, 1.5 + sin(_orologio * 1.3) * 0.16, FALSA.y)

## Una mano trovata nel buio: da qui in poi cammina con lei.
func prende(id: String) -> void:
	var f: Figura = gente[id].fig
	f.visible = true
	gente[id].ingombro.c = Vector2.INF
	unisci_seguace(id)

## Tre fiammelle: il cerchio si allarga e si vedono di nuovo le mani.
func accende() -> void:
	dialogo.nascondi()
	acceso = true
	Suoni.fx("luce")
	var w := create_tween().set_parallel()
	w.tween_property(_lumi[0], "light_energy", 0.0, 0.8)
	for i in range(1, 4):
		w.tween_property(_lumi[i], "light_energy", 2.2, 0.7).set_delay(0.25 * i)
	w.tween_property(_aria.environment, "ambient_light_energy", 0.3, 1.2)
	await w.finished
