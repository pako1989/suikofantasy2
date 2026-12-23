extends Luogo
## La Via Sommersa: una strada fra le colonne, sul fondo, con il mare in piedi ai due lati.

const POZZE := [Vector4(-21, -3.4, 3.0, 1.1), Vector4(-9.0, 5.6, 2.8, 1.0), Vector4(3.4, -3.8, 3.4, 1.0), Vector4(11.5, 6.0, 3.0, 1.0), Vector4(22.0, -3.2, 3.2, 1.0)]
const IRIDE := Vector2(15.4, 2.0)
var _n := FastNoiseLite.new()

func _init() -> void:
	_n.seed = 47
	_n.frequency = 0.02

func quota(x: float, z: float) -> float:
	var h := 0.18 + _n.get_noise_2d(x * 5.0, z * 5.0) * 0.2 + _n.get_noise_2d(x * 22.0, z * 22.0) * 0.03
	for p: Vector4 in POZZE:
		var d := Vector2((x - p.x) / p.z, (z - p.y) / p.w).length() + _n.get_noise_2d(x * 28.0, z * 28.0) * 0.2
		h -= smoothstep(1.12, 0.5, d) * 0.6
	h = lerpf(0.2, h, smoothstep(1.7, 2.6, absf(z - 2.2)))
	h += smoothstep(-5.4, -12.0, z + _n.get_noise_2d(x * 7.0, 9.0) * 3.0) * 1.7
	h -= smoothstep(9.0, 14.0, z) * 1.8
	return h

func colore_suolo(x: float, z: float, y: float) -> Color:
	var k := _n.get_noise_2d(x * 9.0 + 50.0, z * 9.0) * 0.5 + 0.5
	var a := Color("8fae9e").lerp(Color("dde2c4"), k)
	a = a.lerp(Color("3f8474"), smoothstep(0.6, 0.8, _n.get_noise_2d(x * 14.0, z * 14.0 + 80.0) * 0.5 + 0.5) * 0.55)
	return Color("4f7f84").lerp(a, smoothstep(-0.12, 0.18, y))

func costruisci() -> void:
	limiti = Rect2(-26.4, -4.4, 57.0, 11.8)
	limiti_cam = Rect2(-20, 0.0, 45, 4.6)
	if pos == Vector2.ZERO:
		pos = Vector2(-24.4, 2.4)
	ambiente({"alto": Color("1f5a92"), "mezzo": Color("6ab4c8"), "basso": Color("cfeadc"), "sole_col": Color("fffbe0"), "sole": Vector3(0.3, 0.5, -1), "stelle": 0.0, "ambiente": Color("a6d2de"), "forza_ambiente": 0.95, "nebbia": Color("7fbcc8"), "luce": Color("fff4d2"), "forza": 1.6, "angolo": Vector3(-46, 34, 0), "da": 20.0, "a": 78.0, "densita": 0.85})
	Costruttore.distesa(self, Costruttore.assi(-32, 36, 0.42, 200), Costruttore.assi(-16, 12, 0.42, 200), quota, colore_suolo, "sabbia", 7)
	var a := Costruttore.acqua(self, Costruttore.assi(-32, 36, 0.6, 200), Costruttore.assi(-16, 12, 0.6, 200), quota, 4)
	a.set_shader_parameter("cielo", Color("b8e4e4"))
	a.set_shader_parameter("basso", Color("3aa8a8"))
	a.set_shader_parameter("fondo", Color("17587c"))
	_pareti_di_mare()
	_strada()
	var g := RandomNumberGenerator.new()
	g.seed = 31
	var zone := func(x: float) -> void: c.zona = 100 + int((x + 40.0) / 13.0)
	for i in 10:
		var x := -24.0 + i * 6.0
		zone.call(x)
		var h := 5.8 - (i * 3 % 4) * 0.9
		Arredi.colonna(c, Vector3(x, quota(x, -1.9), -1.9), h, i, i in [2, 5, 8])
		c.blocca_tondo(Vector2(x, -1.9), 0.95)
		Arredi.colonna(c, Vector3(x + 2.0, quota(x + 2.0, -9.4), -9.4), h + 1.6, i + 20, i % 3 == 1)
	for i in 26:
		var x := g.randf_range(-30, 35)
		var z := g.randf_range(-10.5, -5.2) if i % 3 else g.randf_range(8.0, 10.0)
		zone.call(x)
		var r := g.randf_range(0.4, 1.4) if z < 0 else g.randf_range(0.2, 0.5)
		c.roccia(Vector3(x, quota(x, z) + r * 0.15, z), r, Color("6f9498").lightened(g.randf() * 0.15), i, 0.8)
		c.blocca_tondo(Vector2(x, z), r * 0.9)
	var tinte := [Color("ef7f78"), Color("f0a95e"), Color("7fd6c8"), Color("d65f96")]
	for i in 26:
		var x := g.randf_range(-29, 34)
		var z := g.randf_range(-5.4, -3.6) if i % 2 else g.randf_range(7.0, 9.0)
		zone.call(x)
		Arredi.corallo(c, x, z, quota(x, z), g.randf_range(0.5, 1.1), tinte[i % 4], i, i % 4 == 2)
	for i in 50:
		var x := g.randf_range(-29, 35)
		var z := g.randf_range(-7, 9)
		if absf(z - 2.2) < 2.4:
			continue
		zone.call(x)
		Arredi.alga(c, x, z, quota(x, z), g.randf_range(0.6, 2.0), Color("4f9e84") if i % 3 else Color("8a6ab0"), i)
	_cose()
	Arredi.polvere(self, Vector3(30, 2, 6), Vector3(3, 2, 2), Color(0.85, 1.0, 0.98, 0.6), 60, 0.05)
	seguaci(["lina", "ulisse", "rocco", "sandro"] + (["iride"] if Gioco.vale("iride") else []))
	Suoni.musica("fondale")
	if not Gioco.vale("via_vista"):
		Gioco.segna("via_vista")
		cartello("La Via Sommersa", "Due giorni di fondale asciutto")
		Gioco.dopo = "via_inizio"

## Il mare lontano, in piedi come un muro.
func _pareti_di_mare() -> void:
	var g := GradientTexture2D.new()
	g.gradient = Gradient.new()
	g.gradient.offsets = PackedFloat32Array([0.0, 0.05, 0.12, 1.0])
	g.gradient.colors = PackedColorArray([Color(1, 1, 1, 0), Color("e8fbf4"), Color("6cc4cc"), Color("1a5f8c")])
	g.fill_to = Vector2(0, 1)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_texture = g
	m.disable_fog = true
	for i in 9:
		var q := MeshInstance3D.new()
		var k := QuadMesh.new()
		k.size = Vector2(26, 19.0 + (i * 5 % 4) * 0.7)
		q.mesh = k
		q.material_override = m
		q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		q.position = Vector3(-88 + i * 23.0, 5.0, -58.0 - (i % 2) * 2.0)
		q.rotation.y = 0.12 * (1 if i % 2 else -1)
		add_child(q)

func _strada() -> void:
	var g := RandomNumberGenerator.new()
	g.seed = 8
	for i in 62:
		c.zona = 60 + i / 13
		for k in 3:
			if g.randf() < 0.07:
				continue
			var x := -29.0 + i * 1.04
			c.scatola(Vector3(0.98, 0.22, 1.06), "pietra", Color("c4d0c8").darkened(g.randf() * 0.2), Arredi.T(Vector3(x, 0.13 + g.randf() * 0.03, 1.1 + k * 1.1), Vector3(g.randf_range(-0.03, 0.03), g.randf_range(-0.04, 0.04), g.randf_range(-0.03, 0.03))))

func _cose() -> void:
	c.zona = 84
	punto(Vector2(-18.0, -1.0), 1.7, "Guarda", recita.bind("via_colonna"), "", 2.2)
	for i in 9:
		c.scatola(Vector3(0.28, 0.035, 0.04), "tela", Color("4a5a60"), Arredi.T(Vector3(-18.0, 1.1 + i * 0.11, -1.32)))
	if not Gioco.vale("via1"):
		for q: Array in [["murena", -7.6, 1.2], ["murena", -6.6, 3.6], ["riccio", -8.6, 3.0]]:
			metti(q[0], Vector2(q[1], q[2]), "sx", 0.95).mat.set_shader_parameter("acqua", 0.0)
	innesco(Rect2(-13.0, -5, 2.6, 14), "via_scontro1", "!via1")
	# la tegola
	var t := Vector2(-4.4, 5.2)
	c.scatola(Vector3(0.66, 0.08, 0.5), "ciottoli", Color("c8704c"), Arredi.T(Vector3(t.x, quota(t.x, t.y) + 0.24, t.y), Vector3(0.6, 0.3, 0)))
	if not Gioco.vale("lettera_tegola"):
		c.alone(Vector3(t.x, quota(t.x, t.y) + 0.4, t.y + 0.2), 1.5, Color(1, 0.85, 0.6, 0.45))
	punto(t, 1.7, "Leggi", recita.bind("via_lettera"), "!lettera_tegola", 0.9)
	# la conchiglia
	var p := Vector2(3.0, -1.9)
	var y := quota(p.x, p.y)
	c.scafo(1.5, 1.1, 0.4, -1.0, Color("f2d8d0"), Arredi.T(Vector3(p.x, y + 0.42, p.y), Vector3(0.1, 0.3, 0)))
	c.scafo(1.5, 1.1, 0.5, 1.0, Color("e8b8b8"), Arredi.T(Vector3(p.x, y + 0.6, p.y - 0.42), Vector3(-1.0, 0.3, 0)))
	if not Gioco.vale("via_scrigno"):
		c.sfera(0.15, "lume", Color("e8f0ff"), Arredi.T(Vector3(p.x, y + 0.44, p.y + 0.1)), 10)
		c.alone(Vector3(p.x, y + 0.5, p.y + 0.3), 1.9, Color(0.8, 0.9, 1, 0.5))
	c.blocca_tondo(p, 0.6)
	punto(p, 1.8, "Raccogli", recita.bind("via_scrigno"), "!via_scrigno", 1.1)
	# l'insegna
	var n := Vector2(8.8, -1.6)
	y = quota(n.x, n.y)
	c.scatola(Vector3(2.0, 0.85, 0.22), "pietra", Color("a8bab4"), Arredi.T(Vector3(n.x, y + 0.75, n.y), Vector3(-0.14, 0.1, 0.12)))
	for i in 5:
		c.scatola(Vector3(0.16, 0.3 if i % 2 else 0.22, 0.04), "tela", Color("4a5c60"), Arredi.T(Vector3(n.x - 0.5 + i * 0.27, y + 0.82, n.y + 0.13), Vector3(-0.14, 0.1, 0.12)))
	c.blocca(n, Vector2(1.0, 0.2))
	punto(n, 1.8, "Leggi", recita.bind("via_nome"), "", 1.7)
	# la roccia dove si sale
	c.roccia(Vector3(19.0, 0.1, -0.6), 1.5, Color("7f9ea0"), 4, 0.45)
	if not Gioco.vale("iride"):
		persona("iride", IRIDE, func() -> void: await recita("iride_ancora" if Gioco.vale("iride_vista") else "iride_incontro"), "dx")
		var b := metti("baccala", Vector2(16.6, 1.4), "sx", 0.8)
		b.suona("cappello" if Gioco.vale("reso") else "fermo")
		c.blocca_tondo(Vector2(16.6, 1.4), 0.3)
		if Gioco.dopo != "iride_dopo":
			innesco(Rect2(11.0, -5, 1.6, 14), "iride_incontro", "via1 !iride_vista")
			innesco(Rect2(11.0, -5, 1.6, 14), "iride_ancora", "iride_vista !iride")
	punto(Vector2(28.6, 2.2), 2.4, "Prosegui", recita.bind("via_uscita"), "", 1.8)
	_zattere_lontane()

func _zattere_lontane() -> void:
	c.zona = 86
	for i in 12:
		var p := Vector3(36.0 + (i % 4) * 3.4, 0.4, -1.0 - (i / 4) * 4.4)
		c.scatola(Vector3(3.0, 0.3, 3.2), "assi", Arredi.LEGNO, Arredi.T(p, Vector3(0, i * 0.2, 0)))
		Arredi.tenda(c, p + Vector3(0, 0.1, 0), 1.3, 2.2, [Color("d8604c"), Color("3f9a94"), Color("e0a040")][i % 3])

## Una lama d'acqua attraversa la strada dove si trovavano un momento prima.
func lingua_acqua() -> void:
	dialogo.nascondi()
	var via := [[nora, Vector2(18.2, 1.1)]]
	for i in compagni.size():
		via.append([compagni[i], Vector2(19.2 + (i % 2) * 1.0, 0.4 + i * 0.7)])
	via.append([gente.iride.fig, Vector2(17.0, 2.0)])
	set_process(false)
	var w := create_tween().set_parallel()
	for q: Array in via:
		var f: Figura = q[0]
		var da := Vector2(f.position.x, f.position.z)
		f.guarda(q[1] - da)
		f.suona("cammina")
		w.tween_method(func(x: Vector2) -> void: f.position = Vector3(x.x, suolo(x), x.y), da, q[1], 1.1)
	w.chain().tween_interval(0.15)
	await w.finished
	for q: Array in via:
		q[0].suona("fermo")
		q[0].verso = "sx"
	pos = Vector2(18.2, 1.1)
	gente.iride.pos = Vector2(17.0, 2.0)
	gente.iride.ingombro.c = Vector2(17.0, 2.0)
	for i in scia.size():
		scia[i] = pos + Vector2(0.08 * i, 0.0)
	cam_fissa = Vector2(15.5, 1.6)
	set_process(true)
	Suoni.fx("onda", 1.3)
	var k := Costruttore.new()
	for i in 6:
		k.scafo(3.4, 9.0, 1.3, 1.0, Color("bfeef0") if i % 3 == 0 else Color("4fb4c0"), Arredi.T(Vector3((i % 3) * 1.5 - 1.5, 0, -2.0 * i), Vector3(0, 0.1 * i, 0)))
	var o := Node3D.new()
	k.posa(o, false)
	add_child(o)
	var a := create_tween()
	a.tween_method(func(z: float) -> void: o.position = Vector3(12.6, -0.45 - 0.7 * smoothstep(6.0, 16.0, absf(z)), z), -16.0, 24.0, 1.5)
	await get_tree().create_timer(0.7).timeout
	await _regia("scossa", "0.6")
	Suoni.fx("acqua", 0.7)
	await a.finished
	o.queue_free()
	cam_fissa = null

func iride_segue() -> void:
	gente.iride.ingombro.c = Vector2.INF
	unisci_seguace("iride")
