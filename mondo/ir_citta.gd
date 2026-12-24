extends LuogoIride
## Portoalto, nel pomeriggio: una città vera sulla scogliera, con il porto all'asciutto e una campana che non suona.

const TORRE := Vector2(1.5, -6.2)
const FUCINA := Vector2(-10.6, -1.4)
const PESCE := Vector2(9.6, 5.4)
const TAVERNA := Vector2(16.4, -2.4)
const BANCO := Vector2(-3.4, 6.0)
var _n := FastNoiseLite.new()
var _campana: Node3D
var _ore: Node3D
var _oche: Array[Figura] = []
var _dondola := 0.0

func _init() -> void:
	super()
	_n.seed = 41
	_n.frequency = 0.05

## Dove finisce l'acciottolato: piazza, strada che la attraversa, e il vicolo verso il porto.
func _selciato(x: float, z: float) -> float:
	var n := _n.get_noise_2d(x * 5.0, z * 5.0) * 1.3 + _n.get_noise_2d(x * 22.0, z * 22.0) * 0.5
	var piazza := 1.0 - Vector2((x - 1.8) / 10.6, (z - 2.0) / 6.0).length()
	var strada := (2.0 - absf(z - 2.0)) * 0.2
	var porto := (1.9 - absf(x + 17.0)) * 0.22 if z < 3.0 else -1.0
	var osteria := (3.4 - absf(x - 16.6)) * 0.2 if z < 3.0 else -1.0
	return maxf(maxf(piazza, strada), maxf(porto, osteria)) + n * 0.12

func quota(x: float, z: float) -> float:
	if z > -4.0:
		return 0.0
	var d := smoothstep(-8.4, -9.6, z + _n.get_noise_2d(x * 3.0, 4.0) * 1.0) * smoothstep(-9.4, -11.0, x + _n.get_noise_2d(z * 3.0, 9.0))
	var colle := smoothstep(-11.0, -30.0, z) * (3.0 + _n.get_noise_2d(x * 1.2, z * 1.2) * 5.0) * smoothstep(-12.0, 2.0, x)
	return colle - d * 2.3

func colore_prato(x: float, z: float, y: float) -> Color:
	var k := _n.get_noise_2d(x * 4.0 + 50.0, z * 4.0) * 0.5 + 0.5
	var a := Color("5c9a48").lerp(Color("86b858"), k)
	a = a.lerp(Color("487f3e"), smoothstep(0.56, 0.75, _n.get_noise_2d(x * 9.0, z * 9.0 + 80.0) * 0.5 + 0.5) * 0.7)
	a = a.lerp(Color("c89a62"), smoothstep(-0.24, -0.04, _selciato(x, z)) * 0.85)
	return a.lerp(Color("dcc6a0"), smoothstep(-0.4, -1.9, y))

func colore_pietra(x: float, z: float, _y: float) -> Color:
	var k := _n.get_noise_2d(x * 8.0, z * 8.0 + 30.0) * 0.5 + 0.5
	return Color("a9a2b2").lerp(Color("d8cec8"), k).lerp(Color("8f7fa8"), smoothstep(0.6, 0.78, _n.get_noise_2d(x * 16.0 + 9.0, z * 16.0) * 0.5 + 0.5) * 0.5)

func costruisci() -> void:
	limiti = Rect2(-21.0, -5.4, 45.6, 13.0)
	limiti_cam = Rect2(-14.0, 0.8, 32.0, 4.2)
	if pos == Vector2.ZERO:
		pos = Vector2(-19.4, 2.2)
	ambiente({"alto": Color("3f86c8"), "mezzo": Color("94cce0"), "basso": Color("fde8c0"), "sole_col": Color("fff4d0"), "sole": Vector3(-0.5, 0.3, -1), "stelle": 0.0, "ambiente": Color("c4cce4"), "forza_ambiente": 0.86, "nebbia": Color("c4dce0"), "luce": Color("ffe2b0"), "forza": 1.85, "angolo": Vector3(-42, -40, 0), "da": 34.0, "a": 170.0, "densita": 0.6})
	Costruttore.distesa(self, Costruttore.assi(-26, 28, 0.42, 200), Costruttore.assi(-14, 11, 0.42, 200), quota, colore_prato, "sabbia", 7)
	Costruttore.distesa(self, Costruttore.assi(-26, 28, 0.36, 30), Costruttore.assi(-10, 10, 0.36, 11), func(x: float, z: float) -> float:
		return quota(x, z) + clampf(_selciato(x, z) * 3.0, -0.4, 0.04), colore_pietra, "ciottoli", 7)
	_case()
	_porto()
	_piazza()
	_verde()
	_gente()
	Arredi.polvere(self, Vector3(22, 3, 6), Vector3(2, 2.4, 2), Color(1.0, 0.95, 0.75, 0.6), 60, 0.05)
	if sfondo:
		return
	Suoni.musica("portoalto")
	arrivo("ir_cit_vista", "Portoalto", "Dove il mare arriva fino alla porta", "ir_cit_inizio")

func _case() -> void:
	c.zona = 10
	Citta.palazzo(c, Vector3(-11.2, 0, -5.4), 5.2, 4.4, 2, 1, {"porta": 1.3, "tetto": Citta.TETTI[1]})
	c.zona = 11
	Citta.palazzo(c, Vector3(-4.7, 0, -6.4), 5.4, 4.6, 3, 0, {"porta": -0.9, "tetto": Citta.TETTI[0]})
	c.zona = 12
	var y := Citta.campanile(c, Vector3(TORRE.x, 0, TORRE.y), 3.4, 8.4, Citta.TETTI[3])
	_campana = Citta.campana(self, Vector3(TORRE.x, y, TORRE.y), 1.15)
	_ore = Citta.lancetta(self, Vector3(TORRE.x, 0, TORRE.y), 3.4, 8.4)
	Citta.segna_ora(_ore, 5 if Gioco.vale("ir_cit_campana") else 4)
	c.zona = 13
	Citta.palazzo(c, Vector3(7.8, 0, -6.6), 6.0, 4.4, 3, 2, {"porta": 0.0, "fronte": true, "tetto": Citta.TETTI[2]})
	c.zona = 14
	Citta.portico(c, Vector3(5.0, 0, -3.2), 5.6, 3, Citta.TETTI[2])
	c.zona = 15   # la taverna dell'Oca Zoppa
	Citta.palazzo(c, Vector3(16.6, 0, -5.4), 6.6, 4.4, 2, 4, {"porta": -0.2, "tetto": Citta.TETTI[4], "accese": 1, "anta": Color("a8583c")})
	var o := Arredi.T(Vector3(18.9, 2.7, -2.5))
	c.scatola(Vector3(0.1, 0.1, 1.0), "metallo", Arredi.FERRO, o * Arredi.T(Vector3(0, 0.62, -0.3)))
	c.scatola(Vector3(1.2, 0.9, 0.1), "assi", Color("f4e4bc"), o)
	c.sfera(0.2, "intonaco", Color("fffaf0"), o * Arredi.T(Vector3(0.08, -0.08, 0.05)).scaled_local(Vector3(1.4, 0.9, 0.4)), 8)
	c.tratto(o * Vector3(-0.14, 0.0, 0.08), o * Vector3(-0.24, 0.28, 0.08), 0.06, 0.05, "intonaco", Color("fffaf0"))
	c.scatola(Vector3(0.16, 0.05, 0.05), "tela", Color("e8963c"), o * Arredi.T(Vector3(-0.34, 0.28, 0.08)))
	for i in 9:   # la città dietro, sul colle
		c.zona = 16 + i / 3
		var x := -7.0 + i * 5.2
		var z := -14.0 - (i % 3) * 3.4
		Citta.palazzo(c, Vector3(x, quota(x, z) - 0.4, z), 4.6 + (i % 2), 4.2, 2 + i % 2, i + 2, {"fronte": i % 3 == 1, "cieca": true, "porta": false})
	Arredi.festone(c, Vector3(-2.6, 4.2, -3.6), Vector3(5.2, 3.9, -2.8), 13, 0.7, false)
	Arredi.festone(c, Vector3(10.6, 3.7, -2.9), Vector3(14.0, 4.0, -2.9), 7, 0.5, false)
	# la fucina, attaccata alla prima casa
	c.zona = 20
	c.cilindro(0.3, 0.4, 0.6, "legno", Citta.TRAVE, Arredi.T(Vector3(FUCINA.x, 0.3, FUCINA.y)), 10)
	c.scatola(Vector3(0.9, 0.26, 0.42), "metallo", Color("6a6a7c"), Arredi.T(Vector3(FUCINA.x, 0.78, FUCINA.y)))
	c.cilindro(0.03, 0.18, 0.5, "metallo", Color("6a6a7c"), Arredi.T(Vector3(FUCINA.x - 0.66, 0.82, FUCINA.y), Vector3(0, 0, PI / 2)), 8)
	c.blocca_tondo(FUCINA, 0.5)
	c.scatola(Vector3(1.6, 1.0, 1.0), "pietra", Color("7a6a70"), Arredi.T(Vector3(-13.0, 0.5, -2.5)))
	c.scatola(Vector3(1.1, 0.1, 0.6), "brace", Color("ff8a3a"), Arredi.T(Vector3(-13.0, 1.02, -2.4)))
	c.alone(Vector3(-13.0, 1.3, -2.0), 2.4, Color(1.0, 0.55, 0.25, 0.5))
	c.luce(Vector3(-13.0, 1.6, -1.6), Color("ff9a4a"), 1.6, 5.0)
	c.blocca(Vector2(-13.0, -2.5), Vector2(0.8, 0.5))

## Il porto, giù dalla scogliera: barche coricate sulla sabbia, il molo che non tocca niente.
func _porto() -> void:
	c.zona = 25
	Citta.muretto(c, Vector2(-26.0, -5.9), Vector2(-14.2, -5.9), 0.0)
	c.scatola(Vector3(16.0, 5.0, 0.8), "pietra", Color("8f8490"), Arredi.T(Vector3(-20.0, -2.4, -6.5)))
	for q: Array in [[-19.6, -12.4, 0.35, 0.24], [-15.4, -16.6, -0.4, -0.2], [-27.4, -13.6, 0.2, 0.26], [-21.4, -21.0, 1.0, -0.22], [-30.6, -19.0, -0.3, 0.2], [-13.6, -25.0, 0.3, 0.2]]:
		var y := quota(q[0], q[1])
		var b := Arredi.T(Vector3(q[0], y + 1.0, q[1]), Vector3(q[3], q[2], 0.05))
		c.scafo(5.0, 2.0, 1.5, -1.0, [Color("b8584a"), Color("4d6fa8"), Color("4f8a86")][absi(int(q[0])) % 3], b)
		c.cilindro(0.06, 0.1, 4.6, "legno", Citta.TRAVE, b * Arredi.T(Vector3(0.2, 2.2, 0)), 7)
	for i in 7:   # il molo su gambe lunghe
		c.scatola(Vector3(1.4, 0.16, 1.9), "assi", Color("a8794f").darkened(0.08 * (i % 2)), Arredi.T(Vector3(-23.0 + i * 0.1, -0.5, -8.0 - i * 1.95)))
		for s: float in [-0.6, 0.6]:
			c.cilindro(0.11, 0.13, 4.0, "legno", Citta.TRAVE, Arredi.T(Vector3(-23.0 + i * 0.1 + s, -2.4, -8.0 - i * 1.95)), 7)
	punto(Vector2(-17.0, -4.9), 1.9, "Guarda", recita.bind("ir_cit_porto"), "", 1.4)

func _piazza() -> void:
	c.zona = 30
	Citta.fontana(c, Vector3(1.6, 0, 2.2), 1.7)
	for q: Array in [[-6.6, -1.8], [9.8, 0.4], [-7.4, 6.9], [13.0, -1.0], [-15.0, 0.2]]:
		Arredi.globo(c, q[0], q[1], 0.0, q[0] > -7.0 and q[1] < 5.0)
	c.zona = 31
	Citta.banco(c, Vector3(PESCE.x, 0, PESCE.y), Color("4d8fb8"), "pesce")
	Citta.banco(c, Vector3(BANCO.x, 0, BANCO.y), Color("d5553f"), "frutta")
	Citta.banco(c, Vector3(-9.0, 0, 5.6), Color("6f9a5a"), "stoffe")
	# la bilancia del pesce, col suo peso
	c.cilindro(0.04, 0.08, 0.7, "metallo", Color("c89a4a"), Arredi.T(Vector3(PESCE.x + 1.0, 1.3, PESCE.y)), 8)
	c.scatola(Vector3(0.8, 0.05, 0.05), "metallo", Color("c89a4a"), Arredi.T(Vector3(PESCE.x + 1.0, 1.64, PESCE.y), Vector3(0, 0, 0.12)))
	c.cilindro(0.1, 0.13, 0.22, "metallo", Color("5a5a6c"), Arredi.T(Vector3(PESCE.x + 0.66, 1.08, PESCE.y + 0.2)), 8)
	for q: Array in [[-6.4, 6.3, 0.7], [-1.0, 6.9, 0.8], [12.2, 6.0, 0.8], [12.0, 6.8, 0.6], [20.6, -1.6, 0.8]]:
		Arredi.cassa(c, q[0], q[1], 0.0, q[2], q[0])
	for q: Array in [[13.0, -2.6], [20.4, -2.6], [-14.4, -1.8]]:
		Arredi.barile(c, q[0], q[1], 0.0)
	Arredi.carro(c, -12.0, 6.4, 0.0, 0.3)
	# il fermaporta della taverna
	if not Gioco.vale("ir_cit_batacchio"):
		c.tratto(Vector3(TAVERNA.x + 0.9, 0.16, -2.6), Vector3(TAVERNA.x + 1.7, 0.14, -2.4), 0.09, 0.1, "metallo", Color("d8a24a"), 8)
		c.sfera(0.24, "metallo", Color("d8a24a"), Arredi.T(Vector3(TAVERNA.x + 1.8, 0.22, -2.38)), 10)
	eco(FUCINA + Vector2(0, 0.6), 0.4, Color("8fb4d8"), "ir_cit_torre !ir_cit_batacchio")
	eco(PESCE + Vector2(0.7, 1.0), 0.3, Color("8fb4d8"), "ir_cit_torre !ir_cit_batacchio")
	eco(TAVERNA + Vector2(1.5, 0.7), 0.95, Color("ffc860"), "ir_cit_torre !ir_cit_batacchio")
	punto(TORRE + Vector2(0, 2.7), 1.9, "Tocca il muro", recita.bind("ir_cit_torre"), "!ir_cit_torre", 2.4)
	punto(FUCINA + Vector2(0, 0.7), 1.5, "Tocca", recita.bind("ir_cit_incudine"), "ir_cit_torre !ir_cit_batacchio", 1.4)
	punto(PESCE + Vector2(1.0, 1.1), 1.5, "Tocca", recita.bind("ir_cit_peso"), "ir_cit_torre !ir_cit_batacchio", 1.8)
	punto(TAVERNA + Vector2(1.3, 0.6), 2.2, "Tocca", recita.bind("ir_cit_fermaporta"), "ir_cit_torre !ir_cit_vinto", 1.0)
	punto(Vector2(1.6, 4.9), 1.6, "Guarda", recita.bind("ir_cit_fontana"), "", 1.6)
	perla(Vector2(-18.8, 6.4), 0.0, "ir_cit_perla", "ir_cit_perla", Color("a8f0c4"), "ir_cit_sentita")
	echi[-1].se = "!ir_cit_perla"

func _verde() -> void:
	var g := RandomNumberGenerator.new()
	g.seed = 5
	c.zona = 40
	Citta.albero(c, Vector3(-7.9, 0, -3.6), 4.4, Citta.FOGLIA, 1, Color("f8d0dc"))
	Citta.albero(c, Vector3(12.0, 0, -4.2), 4.8, Color("78a84a"), 2)
	Citta.albero(c, Vector3(22.8, 0, -3.8), 5.0, Citta.FOGLIA, 3, Color("f8d0dc"))
	Citta.albero(c, Vector3(-19.6, 0, -4.4), 3.8, Color("78a84a"), 4)
	for i in 10:
		c.zona = 41 + i / 5
		var x := -4.0 + i * 4.6
		var z := -11.2 - (i * 7 % 3) * 2.2
		Citta.cipresso(c, Vector3(x, quota(x, z) - 0.2, z), 6.0 + i % 3, i)
	c.zona = 44
	for i in 90:
		var x := g.randf_range(-24.0, 26.0)
		var z := g.randf_range(-5.0, 8.6)
		if _selciato(x, z) < -0.16 and quota(x, z) > -0.1:
			Citta.ciuffo(c, Vector3(x, 0, z), i, i % 3 == 0)
	Citta.muretto(c, Vector2(-26.0, 8.3), Vector2(-3.4, 8.3), 0.0, true)
	Citta.muretto(c, Vector2(6.6, 8.3), Vector2(28.0, 8.3), 0.0, true)

func _comparsa(id: String, x: float, z: float, verso := "giu") -> void:
	metti(id, Vector2(x, z), verso)
	c.blocca_tondo(Vector2(x, z), 0.35)

func _gente() -> void:
	seguaci(["tazio", "nerina", "ottavio", "pepe"])
	persona("guardaporta", Vector2(-15.6, 3.6), recita.bind("ir_cit_guardia"), "sx")
	persona("vespera", TORRE + Vector2(-2.6, 2.8), recita.bind("ir_cit_vespera"), "dx")
	persona("fabbra", FUCINA + Vector2(-0.2, -1.0), recita.bind("ir_cit_fabbra"), "giu")
	persona("pescivendola", PESCE + Vector2(0.0, -1.2), recita.bind("ir_cit_pesci"), "giu")
	persona("oste", Vector2(14.4, -1.6), recita.bind("ir_cit_oste"), "dx")
	persona("zoe", Vector2(-1.8, 1.0), recita.bind("ir_cit_zoe"), "dx")
	persona("costanzo", BANCO + Vector2(0.6, -1.1), recita.bind("ir_cit_costanzo"), "sx", "Guarda sotto il banco" if not Gioco.vale("ir_cit_campana") else "Parla")
	if not Gioco.vale("ir_cit_campana"):
		gente.costanzo.fig.position.y = -0.75
	persona("cittadina", Vector2(5.0, 4.6), recita.bind("ir_cit_donna"), "sx")
	persona("cittadino", Vector2(-9.0, 4.2), recita.bind("ir_cit_uomo"), "giu")
	for q: Array in [["mercante", -3.8, 4.8, "su"], ["abitante_f", 8.2, 6.9, "su"], ["abitante", 7.0, -2.0, "dx"], ["cittadina", 8.2, -2.0, "sx"], ["marinaio", -17.6, -3.6, "su"]]:
		_comparsa(q[0], q[1], q[2], q[3])
	if not Gioco.vale("ir_cit_vinto"):
		for q: Array in [["oca_capo", TAVERNA + Vector2(0.9, 1.5)], ["oca", TAVERNA + Vector2(2.7, 1.1)], ["oca", TAVERNA + Vector2(-0.3, 1.2)]]:
			var f := metti(q[0], q[1], "sx", 0.74)
			c.blocca_tondo(q[1], 0.5)
			_oche.append(f)
	punto(Vector2(23.4, 2.2), 2.4, "Prosegui", recita.bind("ir_cit_uscita"), "", 1.8)

func _process(dt: float) -> void:
	super(dt)
	if _dondola > 0.0:
		_dondola = maxf(0.0, _dondola - dt)
		_campana.rotation.z = sin((9.0 - _dondola) * 3.4) * 0.5 * smoothstep(0.0, 3.0, _dondola)

## Il primo rintocco: si guarda in su, e la pietra trema fino ai piedi.
func suona() -> void:
	dialogo.nascondi()
	cam_fissa = Vector2(TORRE.x, 1.6)
	var prima := cam_alza
	create_tween().tween_property(self, "cam_alza", 7.4, 1.0).set_trans(Tween.TRANS_SINE)
	await get_tree().create_timer(1.1).timeout
	_dondola = 9.0
	for i in 3:
		Suoni.fx("campana", 0.62, 1.0)
		_regia("scossa", "0.35")
		_ascolta_ora()
		await get_tree().create_timer(1.35).timeout
	create_tween().tween_property(self, "cam_alza", prima, 1.2).set_trans(Tween.TRANS_SINE)
	await get_tree().create_timer(0.9).timeout
	cam_fissa = null

func via_le_oche() -> void:
	for f in _oche:
		f.visible = false
	for o in c.ostacoli:
		if o.has("r") and is_equal_approx(o.r, 0.5) and o.c.distance_to(TAVERNA) < 3.4:
			o.c = Vector2.INF

## Tutti sotto la torre, con la scala appoggiata e la piazza che guarda.
func alla_torre() -> void:
	Citta.segna_ora(_ore, 5)
	pos = TORRE + Vector2(0.6, 4.4)
	nora.position = Vector3(pos.x, suolo(pos), pos.y)
	nora.verso = "su"
	for i in compagni.size():
		var q := TORRE + [Vector2(3.0, 3.6), Vector2(-1.2, 4.0), Vector2(4.0, 3.9), Vector2(1.6, 4.6)][i] as Vector2
		compagni[i].position = Vector3(q.x, suolo(q), q.y)
	for i in scia.size():
		scia[i] = pos
	var k: Dictionary = gente.costanzo
	var p := TORRE + Vector2(-1.6, 2.2)
	k.pos = p
	k.ingombro.c = p
	k.fig.position = Vector3(p.x, 0.0, p.y)
	k.fig.verso = "giu"
	for x in punti:
		if x.get("chi", "") == "costanzo":
			x.pos = p
			x.testo = "Parla"
	_camera(1.0)
