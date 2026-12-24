extends LuogoIride
## Il Dorso: un colle di pietra verde con le colonne sopra, e il mare tutto intorno. Il colle respira.

const TESTA := Vector3(18.0, 1.6, -3.4)
const OCCHIO := Vector3(1.75, 1.75, 1.42)
const CANNA := Vector2(4.6, -0.6)
var testa: Node3D
var _palpebra: Node3D
var _canna: Node3D
var _mare: Node3D
var _n := FastNoiseLite.new()
var _calma := 0.0                     # 0 = scuote la testa, 1 = ferma
var _su := 0.0                        # quanto si è alzata

func _init() -> void:
	super()
	_n.seed = 14
	_n.frequency = 0.02

func quota(x: float, z: float) -> float:
	var d := Vector2(x / 23.0, (z - 1.0) / 10.5).length()
	var h := 1.5 * (1.0 - d * d) + _n.get_noise_2d(x * 7.0, z * 7.0) * 0.12
	# le placche: il bordo fra una e l'altra è un solco
	return h - _solco(x, z) * 0.1

## Quanto si è vicini al bordo di una placca esagonale (1 = sul bordo).
func _solco(x: float, z: float) -> float:
	const L := 4.6
	var a := Vector2(x, z * 1.15)
	var p := Vector2(1.0, 1.7320508) * L
	var u := Vector2(fposmod(a.x, p.x), fposmod(a.y, p.y)) - p * 0.5
	var v := Vector2(fposmod(a.x - p.x * 0.5, p.x), fposmod(a.y - p.y * 0.5, p.y)) - p * 0.5
	var w := (u if u.length() < v.length() else v).abs()
	var e := maxf(w.x, w.x * 0.5 + w.y * 0.8660254)
	return smoothstep(L * 0.5 - 0.34, L * 0.5 - 0.06, e)

func colore_suolo(x: float, z: float, y: float) -> Color:
	var k := _n.get_noise_2d(x * 9.0 + 50.0, z * 9.0) * 0.5 + 0.5
	var a := Color("5f8f72").lerp(Color("a8bc80"), k)
	a = a.lerp(Color("4aa070"), smoothstep(0.58, 0.76, _n.get_noise_2d(x * 14.0, z * 14.0 + 80.0) * 0.5 + 0.5) * 0.7)
	a = a.lerp(Color("2f5a4c"), _solco(x, z) * 0.75)
	return a.lerp(Color("4a7a78"), smoothstep(0.1, -0.5, y))

func costruisci() -> void:
	limiti = Rect2(-18.0, -4.4, 32.6, 11.6)
	limiti_cam = Rect2(-12, 0.0, 29.0, 4.4)
	cam_su = 0.8
	if pos == Vector2.ZERO:
		pos = Vector2(-14.0, 2.4)
	ambiente({"alto": Color("3a62b0"), "mezzo": Color("e8a8a0"), "basso": Color("ffe0a8"), "sole_col": Color("fff0c0"), "sole": Vector3(0.35, 0.14, -1), "stelle": 0.0, "ambiente": Color("b8bcd8"), "forza_ambiente": 0.8, "nebbia": Color("e0b8a8"), "luce": Color("ffdca0"), "forza": 1.7, "angolo": Vector3(-30, 38, 0), "da": 26.0, "a": 110.0, "densita": 0.75})
	Costruttore.distesa(self, Costruttore.assi(-26, 27, 0.36, 28), Costruttore.assi(-12, 14, 0.36, 15), quota, colore_suolo, "roccia", 6)
	var fondo := func(_x: float, _z: float) -> float: return -3.0
	var a := Costruttore.acqua(self, Costruttore.assi(-34, 38, 0.8, 200), Costruttore.assi(-24, 16, 0.8, 200), func(x: float, z: float) -> float: return maxf(quota(x, z), fondo.call(x, z)) + 0.35, 4)
	_mare = get_node("Acqua")
	_mare.position.y = -0.35
	a.set_shader_parameter("quota", -0.35)
	a.set_shader_parameter("cielo", Color("ffd8b8"))
	a.set_shader_parameter("basso", Color("4aa8b0"))
	a.set_shader_parameter("fondo", Color("1f5480"))
	_colonne()
	_fai_testa()
	_gente()
	Arredi.polvere(self, Vector3(20, 2, 6), Vector3(3, 3, 2), Color(1.0, 0.92, 0.7, 0.6), 50, 0.05)
	if sfondo:
		return
	Suoni.musica("silenzio" if Gioco.dopo == "ir_dor_dopo" else "nodo")
	arrivo("ir_dor_vista", "", "", "ir_dor_inizio")

func cartello(t: String, sotto: String) -> void:
	if t != "":
		super(t, sotto)

func _colonne() -> void:
	for q: Array in [[-15.0, -2.6, 4.6, 0], [-9.6, -3.4, 6.2, 1], [-3.4, -3.8, 5.0, 2], [2.4, -2.8, 6.6, 3], [6.8, -2.8, 6.0, 4], [12.2, -3.8, 4.2, 5], [-6.0, 7.4, 1.5, 7], [8.4, 7.4, 1.7, 8]]:
		c.zona = 10 + int((q[0] + 20.0) / 13.0)
		Arredi.colonna(c, Vector3(q[0], quota(q[0], q[1]) - 0.1, q[1]), q[2], q[3], q[3] in [2, 5, 7, 8])
		c.blocca_tondo(Vector2(q[0], q[1]), 0.85)
	c.zona = 14
	# un pezzo di tempio, coricato
	c.scatola(Vector3(4.6, 0.6, 0.9), "pietra", Color("d8d4c0"), Arredi.T(Vector3(-6.4, quota(-6.4, -5.4) + 0.4, -5.6), Vector3(0.05, 0.1, 0.08)))
	c.cilindro(0.55, 0.55, 2.6, "pietra", Color("ccc8b4"), Arredi.T(Vector3(9.6, quota(9.6, 5.8) + 0.45, 6.2), Vector3(0, 0.3, PI / 2)), 12)
	c.blocca(Vector2(9.6, 6.2), Vector2(1.3, 0.55))
	var g := RandomNumberGenerator.new()
	g.seed = 9
	for i in 60:
		var x := g.randf_range(-20, 20)
		var z := g.randf_range(-7.0, -3.6) if i % 3 else g.randf_range(6.4, 9.0)
		if quota(x, z) < -0.1:
			continue
		c.zona = 20 + int((x + 21.0) / 11.0)
		if i % 4:
			Arredi.alga(c, x, z, quota(x, z), g.randf_range(0.4, 1.1), Color("5fb070") if i % 2 else Color("8ac06a"), i)
		else:
			Arredi.corallo(c, x, z, quota(x, z), g.randf_range(0.3, 0.7), [Color("f0a08a"), Color("f0d080")][i % 2], i)
	for i in 26:   # cuscini di muschio
		var x := g.randf_range(-18, 17)
		var z := g.randf_range(-3.0, 6.6)
		c.zona = 30 + int((x + 19.0) / 11.0)
		c.sfera(1.0, "tela", Color("5fae5a").lerp(Color("9ccc6a"), g.randf()), Arredi.T(Vector3(x, quota(x, z) - 0.03, z)).scaled_local(Vector3(g.randf_range(0.3, 0.7), 0.09, g.randf_range(0.2, 0.45))), 9)

## La testa, oltre l'ultima colonna, di profilo: collo a pieghe, becco largo, un occhio come una finestra.
func _fai_testa() -> void:
	var k := Costruttore.new()
	var v := Color("6fae7c")
	var tondo := func(p: Vector3, r: Vector3, col: Color, m := "sabbia") -> void:
		k.sfera(1.0, m, col, Arredi.T(p).scaled_local(r), 22)
	var prima := Vector3(-6.4, -2.6, -0.4)
	for i in 7:   # il collo sale e si piega in avanti
		var t := (i + 1) / 7.0
		var p := Vector3(-6.4 + t * 6.2, -2.6 + sin(t * 1.35) * 3.5, -0.4 + t * 0.4)
		k.tratto(prima, p, 1.75 - t * 0.42, 1.68 - t * 0.42, "sabbia", v.darkened(0.12 + 0.05 * (i % 2)), 18)
		tondo.call(p, Vector3.ONE * (1.72 - t * 0.42), v.darkened(0.08 + 0.07 * (i % 2)))
		prima = p
	tondo.call(Vector3(1.0, 1.25, 0.0), Vector3(2.5, 1.75, 1.75), v)
	tondo.call(Vector3(2.9, 0.95, 0.0), Vector3(1.75, 1.2, 1.4), v.lightened(0.05))
	tondo.call(Vector3(4.1, 0.7, 0.0), Vector3(0.85, 0.72, 0.85), v.lerp(Color("e8dca8"), 0.45))
	tondo.call(Vector3(2.4, 0.05, 0.0), Vector3(2.2, 0.62, 1.3), v.lerp(Color("e8dca8"), 0.6))
	var bocca := [Vector3(0.9, 0.05, 1.52), Vector3(1.8, 0.18, 1.5), Vector3(2.8, 0.28, 1.36), Vector3(3.7, 0.3, 1.02), Vector3(4.5, 0.2, 0.62)]
	for i in 4:
		k.tratto(bocca[i], bocca[i + 1], 0.06, 0.06, "tela", Color("24402f"), 6)
	k.sfera(0.09, "tela", Color("24402f"), Arredi.T(Vector3(4.55, 1.0, 0.55)), 8)
	for q: Array in [[-0.4, 2.55, 1.0, 0.42], [0.5, 2.75, 0.95, 0.36], [-1.0, 1.9, 1.35, 0.36], [-0.2, 1.8, 1.6, 0.26], [-0.7, 1.1, 1.62, 0.32], [0.1, 0.8, 1.7, 0.24], [2.9, 1.75, 0.95, 0.26], [3.4, 1.35, 1.05, 0.2]]:
		tondo.call(Vector3(q[0], q[1], q[2]), Vector3(q[3], q[3] * 0.8, q[3] * 0.45), v.lerp(Color("dcecb0"), 0.5))
	tondo.call(OCCHIO + Vector3(0, 0, -0.12), Vector3(0.84, 0.8, 0.5), v.darkened(0.45), "tela")
	k.sfera(1.0, "tela", Color("f0b040"), Arredi.T(OCCHIO).scaled_local(Vector3(0.68, 0.66, 0.5)), 22)
	k.sfera(1.0, "lume", Color("d8963a"), Arredi.T(OCCHIO + Vector3(0.04, 0.0, 0.1)).scaled_local(Vector3(0.5, 0.5, 0.42)), 20)
	k.sfera(1.0, "tela", Color("141c1a"), Arredi.T(OCCHIO + Vector3(0.06, 0.0, 0.26)).scaled_local(Vector3(0.2, 0.42, 0.3)), 16)
	k.sfera(0.1, "lume", Color("ffffff"), Arredi.T(OCCHIO + Vector3(-0.14, 0.24, 0.5)), 10)
	k.alone(OCCHIO + Vector3(0, 0, 0.8), 2.6, Color(1.0, 0.8, 0.4, 0.3))
	for i in 5:   # muschio e alghe in testa: non si muove da molto
		Arredi.alga(k, -1.2 + i * 0.55, 0.0, 2.7 - 0.12 * absf(i - 2.0), 0.6, Color("7ac06a"), i)
	testa = Node3D.new()
	k.posa(testa)
	add_child(testa)
	var h := SphereMesh.new()
	h.is_hemisphere = true
	h.radius = 0.76
	h.height = 0.76
	h.radial_segments = 24
	h.rings = 8
	var p := Costruttore.new()
	p.forma(h.get_mesh_arrays(), "sabbia", v.darkened(0.14), Arredi.T(Vector3.ZERO))
	_palpebra = Node3D.new()
	p.posa(_palpebra, false)
	testa.add_child(_palpebra)
	_palpebra.position = OCCHIO + Vector3(0, 0, -0.06)
	_occhio(0.96)
	testa.position = TESTA
	testa.scale = Vector3.ONE * 1.15
	if Gioco.dopo == "ir_dor_dopo":
		_calma = 0.7

## 1 = spalancato, 0 = chiuso: la palpebra è mezza sfera che gira in avanti.
func _occhio(a: float) -> void:
	_palpebra.rotation.x = lerpf(1.5, -0.12, a)

func _gente() -> void:
	seguaci(["tazio", "nerina", "ottavio", "pepe"])
	if Gioco.dopo != "ir_dor_inizio" and Gioco.vale("ir_dor_vista") or not Gioco.vale("ir_dor_vista"):
		persona("costanzo", Vector2(-3.4, 0.4), recita.bind("ir_dor_costanzo"), "giu")
	c.zona = 40
	c.cilindro(0.3, 0.3, 3.4, "scafo", Color("a85a80"), Arredi.T(Vector3(-3.4, quota(-3.4, -0.3) + 0.3, -0.3), Vector3(0, 0.08, PI / 2)), 12)
	c.blocca(Vector2(-3.4, -0.3), Vector2(1.7, 0.3))
	tavola(Vector2(4.6, -2.6), "ir_dor_tavola", 0.1)
	perla(Vector2(-11.4, 6.0), quota(-11.4, 6.0), "ir_dor_perla", "ir_dor_perla", Color("d8d0f0"), "ir_dor_perla_sentita")
	punto(Vector2(14.4, 1.2), 2.6, "Avvicinati", recita.bind("ir_dor_testa"), "!ir_dor_vinto", 2.4)
	for i in 3:
		eco(Vector2(9.0 + i * 2.4, 1.6), 0.9 + 0.4 * i, Color("ffd9a0"), "!ir_dor_vinto")

func _process(dt: float) -> void:
	super(dt)
	if testa == null:
		return
	var t := _orologio
	var k := 1.0 - _calma
	testa.position = TESTA + Vector3(sin(t * 0.9) * 1.1 * k, sin(t * 0.7) * 0.5 * k + 0.12 * sin(t * 1.1) + _su, 0)
	testa.rotation = Vector3(0, sin(t * 0.9) * 0.16 * k, sin(t * 0.7 + 1.0) * 0.08 * k)
	# il guscio respira: l'acqua sale e scende appena
	_mare.position.y = -0.35 + 0.05 * sin(t * 1.1) - _su * 1.6

## La canna segata, in piedi fra due colonne, e una nota più o meno alta.
func nota(tono: String) -> void:
	if _canna == null:
		var k := Costruttore.new()
		var y := quota(CANNA.x, CANNA.y)
		k.cilindro(0.32, 0.36, 3.4, "scafo", Color("b8648a"), Arredi.T(Vector3(0, 1.7, 0)), 14)
		k.anello(0.24, 0.42, "tela", Color("f4d0d8"), Arredi.T(Vector3(0, 3.4, 0)))
		k.tratto(Vector3(0, 3.4, 0), Vector3(0.3, 3.9, 0.2), 0.12, 0.05, "metallo", Color("e0b44c"), 8)
		for s: float in [-1.0, 1.0]:
			k.tratto(Vector3(0, 2.2, 0), Vector3(s * 2.2, 2.9, -2.0), 0.04, 0.04, "tela", Arredi.CORDA, 5)
		_canna = Node3D.new()
		k.posa(_canna)
		add_child(_canna)
		_canna.position = Vector3(CANNA.x, y - 0.1, CANNA.y)
		for q: Array in [["tazio", 5.5, 0.1, "sx"], ["costanzo", 3.4, -0.2, "dx"], ["nerina", 2.6, 1.4, "dx"], ["ottavio", 6.8, 1.0, "sx"], ["pepe", 7.6, 2.2, "sx"]]:
			var f := figura(q[0])
			if f:
				f.position = Vector3(q[1], suolo(Vector2(q[1], q[2])), q[2])
				f.suona("fermo")
				f.verso = q[3]
		pos = Vector2(4.9, 1.2)
		nora.position = Vector3(pos.x, suolo(pos), pos.y)
		set_process(true)
		compagni.clear()
		cam_fissa = Vector2(5.4, 1.4)
	var v := float(tono)
	Suoni.fx("campana", v * 0.5, 0.8)
	Suoni.fx("tamburo", v * 0.45, 0.8)
	var w := create_tween()
	w.tween_method(func(t: float) -> void: _canna.rotation.z = sin(t * 60.0 * v) * 0.03 * (1.0 - t), 0.0, 1.0, 1.2)
	_onde(Color("ff9a8a"), v)
	await get_tree().create_timer(0.7).timeout

## I due tremiti, visti come cerchi: più sono uguali, più si somigliano.
func _onde(col: Color, v: float) -> void:
	for i in _anelli.size():
		var m := _anelli[i]
		var quale := i % 2 == 0
		m.visible = true
		m.position = _canna.position + Vector3(0, 0.25, 0.3)
		m.material_override.albedo_color = col if quale else Color("8ff0e4")
		var passo := v if quale else 0.85
		var w := m.create_tween()
		w.tween_method(func(t: float) -> void:
			var r := 0.4 + 5.0 * fposmod(t * passo * 1.6, 1.0)
			m.scale = Vector3(r, 1.0, r)
			m.material_override.albedo_color.a = (1.0 - t) * 0.8, 0.0, 1.0, 2.0)
		w.tween_callback(m.hide)

func nota_giusta() -> void:
	dialogo.nascondi()
	Suoni.fx("tamburo", 0.38, 1.0)
	Suoni.fx("cura", 0.6)
	_onde(Color("ffe08a"), 0.85)
	var w := create_tween().set_parallel()
	w.tween_property(self, "_calma", 1.0, 1.6)
	w.tween_method(_occhio, 0.96, 0.45, 2.0)
	await w.finished

## Si alza, con le colonne e tutto: il mare va giù, il cielo si allarga.
func si_alza() -> void:
	dialogo.nascondi()
	cam_fissa = Vector2(12.5, 1.4)
	var w := create_tween().set_parallel()
	w.tween_method(_occhio, 0.45, 0.02, 1.4)
	w.tween_property(self, "_su", 2.6, 4.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT).set_delay(0.8)
	w.tween_property(self, "cam_dist", 23.0, 4.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT).set_delay(0.6)
	w.tween_property(self, "cam_alza", 4.4, 4.4).set_delay(0.6)
	await get_tree().create_timer(1.2).timeout
	Suoni.fx("onda", 0.5)
	await _regia("scossa", "0.8")
	await w.finished
	_occhio(0.5)
