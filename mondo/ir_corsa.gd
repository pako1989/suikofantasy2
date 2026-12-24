extends LuogoIride
## La corsa, all'alba: il fondo ancora asciutto, il colle in fondo, e dietro il mare che si alza in piedi.

const VIA_LIBERA := 24.0              # dove aspettano le razze
const PASSO_ONDA := 3.3
const TIENE := 11.5                   # l'onda non resta mai più indietro di così
var onda := -40.0
var corre := false
var _muro: Node3D
var _n := FastNoiseLite.new()
var _rombo := 0.0

func _init() -> void:
	super()
	_n.seed = 66
	_n.frequency = 0.02

func quota(x: float, z: float) -> float:
	var h := 0.18 + _n.get_noise_2d(x * 5.0, z * 5.0) * 0.2 + _n.get_noise_2d(x * 22.0, z * 22.0) * 0.03
	h += smoothstep(-5.4, -12.0, z + _n.get_noise_2d(x * 7.0, 9.0) * 3.0) * 1.2
	h -= smoothstep(9.0, 14.0, z) * 1.2
	return h

func colore_suolo(x: float, z: float, y: float) -> Color:
	var k := _n.get_noise_2d(x * 9.0 + 50.0, z * 9.0) * 0.5 + 0.5
	return Color("7a7a9a").lerp(Color("e0b8a8"), k * 0.8 + smoothstep(0.0, 0.4, y) * 0.2)

func costruisci() -> void:
	limiti = Rect2(-29.0, -4.4, 62.0, 11.8)
	limiti_cam = Rect2(-26, 0.0, 54, 4.6)
	if pos == Vector2.ZERO:
		pos = Vector2(-26.0, 2.4)
	ambiente({"alto": Color("1c2a66"), "mezzo": Color("7a6ab0"), "basso": Color("ffb898"), "sole_col": Color("ffe4b8"), "sole": Vector3(0.6, 0.08, -1), "stelle": 0.7, "ambiente": Color("9a9cd0"), "forza_ambiente": 0.75, "nebbia": Color("b08ab0"), "luce": Color("ffc0a0"), "forza": 1.3, "angolo": Vector3(-24, 52, 0), "da": 22.0, "a": 86.0, "densita": 0.8})
	Costruttore.distesa(self, Costruttore.assi(-38, 40, 0.5, 200), Costruttore.assi(-16, 12, 0.42, 200), quota, colore_suolo, "sabbia", 7)
	var g := RandomNumberGenerator.new()
	g.seed = 40
	for i in 16:   # scogli in mezzo alla strada: si gira largo, non si salta
		var x := -20.0 + i * 2.7
		var z: float = [-2.2, 4.8, 1.2, 6.6][i % 4] + g.randf_range(-0.6, 0.6)
		var r := g.randf_range(0.5, 0.95)
		c.zona = 10 + int((x + 30.0) / 13.0)
		c.roccia(Vector3(x, quota(x, z) + r * 0.15, z), r, Color("7a6a88").lightened(g.randf() * 0.12), i, 0.8)
		c.blocca_tondo(Vector2(x, z), r * 0.85)
	for i in 40:
		var x := g.randf_range(-32, 38)
		var z := g.randf_range(-8.0, -4.8) if i % 3 else g.randf_range(7.6, 9.2)
		c.zona = 20 + int((x + 33.0) / 13.0)
		if i % 2:
			Arredi.corallo(c, x, z, quota(x, z), g.randf_range(0.4, 0.9), [Color("d87a8a"), Color("8a8ad0"), Color("e0a080")][i % 3], i)
		else:
			Arredi.alga(c, x, z, quota(x, z), g.randf_range(0.4, 1.4), Color("5a7a9a"), i)
	_colle()
	_fai_muro()
	carovana()
	# prima della corsa Tazio parla davanti a tutti
	innesco(Rect2(VIA_LIBERA, -6, 2.0, 16), "ir_cor_battaglia", "ir_cor_inizio !ir_cor_visto")
	innesco(Rect2(VIA_LIBERA - 6.0, -6, 9.0, 16), "ir_cor_riprova", "ir_cor_visto !ir_cor_vinto")
	if sfondo:
		return
	Suoni.musica("fondale")
	arrivo("ir_cor_vista", "", "", "ir_cor_inizio")
	if Gioco.vale("ir_cor_inizio !ir_cor_visto") and Gioco.dopo == "":
		parte_onda.call_deferred()

func cartello(t: String, sotto: String) -> void:
	if t != "":
		super(t, sotto)

## Il colle con le colonne, in fondo alla strada.
func _colle() -> void:
	c.zona = 40
	c.sfera(15.0, "roccia", Color("6a8a78"), Arredi.T(Vector3(52.0, -7.0, -14.0)).scaled_local(Vector3(1.5, 0.9, 1.0)), 20)
	for i in 7:
		var x := 38.0 + i * 4.4
		var y := 3.6 + sin((i + 0.5) / 7.0 * PI) * 3.0
		Arredi.colonna(c, Vector3(x, y - 0.6, -10.0 - (i % 2) * 3.0), 4.4 + (i * 5 % 3), i, i % 3 == 1)
	for i in 9:
		Arredi.alga(c, 36.0 + i * 3.6, -7.4, 1.0 + sin(i * 0.4) * 2.0, 1.4, Color("6ab07a"), i)

## Il mare in piedi: un profilo d'onda steso lungo z, con la schiena blu, il petto chiaro e la cresta che cade.
func _fai_muro() -> void:
	const PROFILO := [[-60.0, 5.2, "245a86"], [-16.0, 5.6, "245a86"], [-7.0, 6.0, "2f7aa0"], [-3.2, 6.6, "8ac4d0"], [-1.6, 6.9, "ffffff"], [-0.3, 6.5, "ffffff"], [0.35, 5.7, "e4f8f6"], [-0.5, 5.2, "4f9fb8"], [-1.6, 4.2, "2f7a9c"], [-2.1, 3.0, "235f8a"], [-1.9, 1.8, "1f5480"], [-1.0, 0.8, "3a86a4"], [0.4, 0.45, "e8fafa"], [1.7, 0.2, "e8f4f6"], [2.6, -0.2, "ffffff"]]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const FETTE := 80
	var n := PROFILO.size()
	for i in FETTE + 1:
		var z := -26.0 + i * 0.5
		var k := 0.9 + 0.16 * _n.get_noise_2d(z * 14.0, 4.0) + 0.05 * sin(z * 1.3)
		for q in n:
			var r: Array = PROFILO[q]
			var j := _n.get_noise_2d(z * 40.0 + q * 60.0, q * 31.0)
			var col := Color(r[2]).lerp(Color("8ec8d4"), clampf(_n.get_noise_2d(z * 60.0, q * 90.0) * 0.9, 0.0, 0.5) if q > 6 and q < 12 else 0.0)
			st.set_color(col.darkened(maxf(0.0, j) * 0.12))
			st.add_vertex(Vector3(r[0] + (j * 0.9 if q > 1 else 0.0) + 0.6 * sin(z * 0.45), r[1] * k + j * 0.25, z))
	for i in FETTE:
		for q in n - 1:
			var a := i * n + q
			for v: int in [a, a + n, a + 1, a + 1, a + n, a + n + 1]:
				st.add_index(v)
	st.generate_normals()
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	m.roughness = 1.0
	m.emission_enabled = true
	m.emission = Color("1c3a5c")
	m.emission_energy_multiplier = 0.35
	var f := MeshInstance3D.new()
	f.mesh = st.commit()
	f.material_override = m
	_muro = Node3D.new()
	_muro.add_child(f)
	add_child(_muro)
	for y: float in [0.6, 6.4]:
		var p := Arredi.polvere(_muro, Vector3(1.2, 0.8, 14.0), Vector3(0.9, y, 2.0), Color(1, 1, 1, 0.85), 70, 0.13)
		p.gravity = Vector3(2.0, -1.4, 0)
	_muro.position.x = -80.0

func parte_onda() -> void:
	if pos.x > -20.0:   # presi: si riparte da dove c'era ancora fiato
		await riporta(Vector2(maxf(-26.0, pos.x - 14.0), 2.4))
	onda = pos.x - 12.5
	corre = true
	Suoni.musica("battaglia")

func ferma_onda() -> void:
	corre = false
	onda = pos.x - 12.0

func _process(dt: float) -> void:
	super(dt)
	dt = minf(dt, 0.05)
	if corre and not occupato and not Gioco.in_cambio:
		onda = maxf(onda + PASSO_ONDA * dt, pos.x - TIENE)
		_rombo -= dt
		if _rombo < 0.0:
			_rombo = 1.7
			Suoni.fx("onda", 0.6, 0.7)
			_regia("scossa", "0.25")
		if onda > pos.x - 1.2:
			corre = false
			Suoni.fx("acqua", 0.6)
			recita("ir_cor_presa")
	if Gioco.vale("ir_cor_inizio"):
		_muro.position = Vector3(onda, -0.3 + 0.15 * sin(_orologio * 3.0), 0)
