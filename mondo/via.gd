extends Luogo
## La Via Sommersa: una strada fra le colonne, sul fondo, con il mare in piedi ai due lati. A metà c'è l'ufficio postale.

const POZZE := [Vector4(-21, -3.4, 3.0, 1.1), Vector4(-9.0, 5.6, 2.8, 1.0), Vector4(3.4, -3.8, 3.4, 1.0), Vector4(11.5, 6.0, 3.0, 1.0), Vector4(22.0, -3.2, 3.2, 1.0)]
const IRIDE := Vector2(15.4, 2.0)
const SACCO := Vector2(6.4, 5.4)
var _n := FastNoiseLite.new()
var _sacco: Node3D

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
	Arredi.mare_in_piedi(self)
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
		if i not in [3, 8]:   # qui stanno l'ufficio postale e l'arco
			Arredi.colonna(c, Vector3(x + 2.0, quota(x + 2.0, -9.4), -9.4), h + 1.6, i + 20, i % 3 == 1)
	for i in 26:
		var x := g.randf_range(-30, 35)
		var z := g.randf_range(-10.5, -5.2) if i % 3 else g.randf_range(8.0, 10.0)
		zone.call(x)
		var r := g.randf_range(0.4, 1.4) if z < 0 else g.randf_range(0.2, 0.5)
		if z < 0 and (absf(x + 3.0) < 5.4 or absf(x - 22.0) < 3.4):
			continue
		c.roccia(Vector3(x, quota(x, z) + r * 0.15, z), r, Color("6f9498").lightened(g.randf() * 0.15), i, 0.8)
		c.blocca_tondo(Vector2(x, z), r * 0.9)
	var tinte := [Color("ef7f78"), Color("f0a95e"), Color("7fd6c8"), Color("d65f96")]
	for i in 26:
		var x := g.randf_range(-29, 34)
		var z := g.randf_range(-5.4, -3.6) if i % 2 else g.randf_range(7.0, 9.0)
		if z < 0 and absf(x + 3.0) < 3.6:   # davanti al bancone
			continue
		zone.call(x)
		Arredi.corallo(c, x, z, quota(x, z), g.randf_range(0.5, 1.1), tinte[i % 4], i, i % 4 == 2)
	for i in 50:
		var x := g.randf_range(-29, 35)
		var z := g.randf_range(-7, 9)
		if absf(z - 2.2) < 2.4 or z < 0 and absf(x + 5.0) < 5.6:
			continue
		zone.call(x)
		Arredi.alga(c, x, z, quota(x, z), g.randf_range(0.6, 2.0), Color("4f9e84") if i % 3 else Color("8a6ab0"), i)
	_paese()
	_posta()
	_arco()
	_cose()
	Arredi.polvere(self, Vector3(30, 2, 6), Vector3(3, 2, 2), Color(0.85, 1.0, 0.98, 0.6), 60, 0.05)
	seguaci(["lina", "ulisse", "rocco", "sandro"] + (["iride"] if Gioco.vale("iride") else []))
	Suoni.musica("fondale")
	if not Gioco.vale("via_vista"):
		Gioco.segna("via_vista")
		cartello("La Via Sommersa", "Due giorni di fondale asciutto")
		Gioco.dopo = "via_inizio"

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

## Le case che stavano lungo la strada: restano i muri.
func _paese() -> void:
	c.zona = 300
	var muri := [[-20.6, -11.4, 4.6, 3.6, "d8c8b0"], [-13.2, -10.6, 4.4, 4.4, "c8a898"], [5.2, -10.2, 4.2, 4.0, "e0d0a8"], [11.0, -11.6, 4.8, 5.0, "b8c4c0"], [16.8, -10.4, 4.0, 3.4, "d4b8a0"], [27.8, -10.8, 4.6, 4.2, "c4ccb8"]]
	for i in muri.size():
		var q: Array = muri[i]
		Citta.rudere(c, Vector3(q[0], quota(q[0], q[1]) - 0.1, q[1]), q[2], q[3], Color(q[4]), i + 3)
	for q: Array in [[-15.4, -8.2, 0.9, "ef7f78"], [-10.8, -8.4, 1.1, "f0a95e"], [3.2, -7.8, 0.9, "d65f96"], [13.6, -8.8, 1.2, "7fd6c8"], [25.4, -8.0, 1.0, "ef7f78"]]:
		Arredi.corallo(c, q[0], q[1], quota(q[0], q[1]), q[2], Color(q[3]), int(q[0]), false)

## L'ufficio postale di Mezza Strada: la casa, il bancone, la cassetta e la pietra che segna la metà.
func _posta() -> void:
	c.zona = 310
	var p := Vector3(-3.0, 0.1, -8.4)
	Citta.palazzo(c, p, 6.2, 3.2, 2, 4, {"porta": -1.9, "anta": Color("2f4f86"), "fronte": true, "accese": 0, "terra": false, "spento": Color("4f8a98"), "tetto": Color("4a7f9c"), "muro": Color("e4dcc0"), "sfondo": true})
	for i in 7:   # i coralli rimasti attaccati ai muri
		var a := Vector3(p.x - 3.1 + i * 1.04, 0.5 + (i * 5 % 4) * 0.45, p.z + 1.72)
		c.sfera(0.2 + 0.07 * (i % 3), "roccia", [Color("ea7f6c"), Color("4f9e84"), Color("d8b070")][i % 3], Arredi.T(a), 7)
	c.scatola(Vector3(4.6, 0.74, 0.12), "assi", Color("f1e0b8"), Arredi.T(Vector3(p.x, 2.72, p.z + 2.02)))
	insegna("POSTE · MEZZA STRADA", Vector3(p.x, 2.72, p.z + 2.1), 48)
	# la tenda a strisce sopra il bancone
	for i in 8:
		c.scatola(Vector3(0.5, 0.05, 1.7), "tela", Color("3a62a0") if i % 2 else Color("f4ead2"), Arredi.T(Vector3(p.x - 1.0 + i * 0.5, 2.1, p.z + 2.5), Vector3(0.26, 0, 0)))
	for x: float in [p.x - 1.15, p.x + 2.65]:
		c.tratto(Vector3(x, 0.1, p.z + 3.24), Vector3(x, 1.92, p.z + 3.24), 0.05, 0.05, "legno", Arredi.TRAVE)
	# le caselle per smistare, dietro
	var o := Arredi.T(Vector3(p.x + 1.4, 0.2, p.z + 1.78))
	c.scatola(Vector3(2.5, 1.5, 0.2), "assi", Color("7a5236"), o * Arredi.T(Vector3(0, 0.95, 0)))
	for i in 15:
		var q := o * Arredi.T(Vector3(-0.96 + (i % 5) * 0.48, 0.5 + (i / 5) * 0.46, 0.09))
		c.scatola(Vector3(0.4, 0.36, 0.06), "legno", Color("33241c"), q)
		if i % 4 != 1:
			c.scatola(Vector3(0.28, 0.16, 0.05), "tela", Color("f6ead2") if i % 3 else Color("8ab0bc"), q * Arredi.T(Vector3(0, -0.09, 0.03), Vector3(0, 0, 0.1 * sin(i * 2.0))))
	# il bancone
	var b := Vector3(p.x, quota(p.x, -4.7), -4.7)
	c.scatola(Vector3(3.0, 0.8, 0.6), "pietra", Color("a8bab4"), Arredi.T(b + Vector3(0, 0.3, 0)))
	c.scatola(Vector3(3.3, 0.12, 0.8), "assi", Color("8a6040"), Arredi.T(b + Vector3(0, 0.76, 0)))
	c.scatola(Vector3(0.5, 0.05, 0.36), "tela", Color("f6ead2"), Arredi.T(b + Vector3(-0.8, 0.85, 0.06), Vector3(0, 0.2, 0)))
	c.scatola(Vector3(0.16, 0.2, 0.16), "legno", Color("c8483c"), Arredi.T(b + Vector3(0.62, 0.92, 0.1)))
	Arredi.lanterna(c, b + Vector3(1.3, 0.84, 0.0))
	c.luce(b + Vector3(1.2, 1.4, 0.9), Color("ffcf90"), 1.2, 4.5)
	c.blocca(Vector2(b.x, b.z), Vector2(1.7, 0.45))
	persona("olimpia", Vector2(b.x - 0.1, b.z - 0.7), recita.bind("ps_olimpia"), "giu")
	punti[-1].pos = Vector2(b.x - 0.1, b.z - 0.2)   # si parla da davanti al bancone
	persona("remigio", Vector2(-8.2, -3.3), recita.bind("ps_remigio"), "dx")
	if not Gioco.vale("ps_fatto"):   # un postino fermo è un signore con una borsa
		gente.remigio.fig.suona("cammina")
	# la cassetta rossa
	var k := Vector2(-0.5, -4.3)
	var y := quota(k.x, k.y)
	c.cilindro(0.08, 0.1, 0.9, "metallo", Arredi.FERRO, Arredi.T(Vector3(k.x, y + 0.45, k.y)), 8)
	c.scatola(Vector3(0.6, 0.8, 0.44), "scafo", Color("c8483c"), Arredi.T(Vector3(k.x, y + 1.25, k.y)))
	c.cilindro(0.22, 0.22, 0.6, "scafo", Color("d8584a"), Arredi.T(Vector3(k.x, y + 1.65, k.y), Vector3(0, 0, PI / 2)), 12)
	c.scatola(Vector3(0.4, 0.07, 0.04), "metallo", Color("2a2030"), Arredi.T(Vector3(k.x, y + 1.42, k.y + 0.23)))
	c.scatola(Vector3(0.36, 0.26, 0.03), "tela", Color("f4ead2"), Arredi.T(Vector3(k.x, y + 1.1, k.y + 0.23)))
	c.blocca_tondo(k, 0.32)
	punto(k, 1.6, "Leggi", recita.bind("ps_cassetta"), "", 2.3)
	# la pietra miliare
	var m := Vector2(0.9, 5.0)
	y = quota(m.x, m.y)
	c.scatola(Vector3(0.56, 1.0, 0.4), "pietra", Color("c4d0c8"), Arredi.T(Vector3(m.x, y + 0.45, m.y), Vector3(0, 0.12, 0.05)))
	c.cilindro(0.28, 0.28, 0.4, "pietra", Color("c4d0c8"), Arredi.T(Vector3(m.x - 0.02, y + 0.95, m.y), Vector3(PI / 2, 0.12, 0.05)), 14)
	c.blocca_tondo(m, 0.4)
	punto(m, 1.6, "Leggi", recita.bind("ps_miliare"), "", 1.6)
	# il sacco sotto le alghe viola
	for i in 7:
		var a := i * TAU / 7.0
		var q := SACCO + Vector2(cos(a) * 0.7, sin(a) * 0.4 + 0.1)
		Arredi.alga(c, q.x, q.y, quota(q.x, q.y), 0.5 + 0.12 * (i % 3), Color("8a6ab0"), i + 60)
	if not Gioco.vale("ps_sacco"):
		var n := Costruttore.new()
		var s := Vector3(SACCO.x, quota(SACCO.x, SACCO.y), SACCO.y)
		n.sfera(0.42, "tela", Color("a88a5c"), Arredi.T(s + Vector3(0, 0.16, 0), Vector3(0, 0, 0.3)).scaled_local(Vector3(1.2, 0.8, 0.85)), 12)
		n.cilindro(0.1, 0.18, 0.24, "tela", Color("a88a5c"), Arredi.T(s + Vector3(-0.46, 0.34, 0), Vector3(0, 0, 1.0)), 10)
		n.scatola(Vector3(0.1, 0.74, 0.8), "legno", Color("6a4630"), Arredi.T(s + Vector3(0.08, 0.17, 0), Vector3(0, 0, 0.3)))
		_sacco = Node3D.new()
		n.posa(_sacco)
		add_child(_sacco)
	punto(SACCO, 1.7, "Raccogli", recita.bind("ps_sacco"), "ps_olimpia !ps_sacco", 1.0)

func sacco_su() -> void:
	dialogo.nascondi()
	var w := create_tween()
	w.tween_property(_sacco, "position:y", 0.9, 0.9).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	w.tween_interval(0.5)
	await w.finished
	Suoni.fx("premio")
	_sacco.queue_free()

## L'arco da cui partiva un'altra strada, che non affiora più.
func _arco() -> void:
	c.zona = 320
	var p := Vector3(22.0, -0.4, -5.6)
	var col := Color("c8d2c4")
	for s: float in [-1.0, 1.0]:
		for i in 6:
			c.scatola(Vector3(1.3 - 0.06 * (i % 2), 0.66, 1.3), "pietra", col.darkened(fposmod(i * 0.37 + s * 0.1, 0.16)), Arredi.T(p + Vector3(s * 2.1, 0.33 + i * 0.68, 0), Vector3(0, 0.02 * s * (i % 3), 0)))
		c.scatola(Vector3(1.6, 0.24, 1.6), "pietra", col.lightened(0.08), Arredi.T(p + Vector3(s * 2.1, 4.2, 0)))
		c.blocca(Vector2(p.x + s * 2.1, p.z), Vector2(0.7, 0.7))
	for i in 11:   # i conci
		var a := PI * i / 10.0
		c.scatola(Vector3(0.8, 0.6, 1.2), "pietra", col.darkened(0.12 * (i % 2)), Arredi.T(p + Vector3(cos(a) * 1.95, 4.3 + sin(a) * 1.95, 0), Vector3(0, 0, a)))
	c.scatola(Vector3(5.8, 0.4, 1.4), "pietra", col.darkened(0.06), Arredi.T(p + Vector3(0, 6.75, 0), Vector3(0, 0, 0.02)))
	var m := Arredi.T(p + Vector3(0, 6.2, 0.66))   # la mano che saluta
	c.scatola(Vector3(0.36, 0.34, 0.1), "intonaco", Color("f4ecd8"), m)
	for i in 4:
		c.scatola(Vector3(0.07, 0.34, 0.09), "intonaco", Color("f4ecd8"), m * Arredi.T(Vector3(-0.14 + i * 0.094, 0.3, 0), Vector3(0, 0, 0.14 - i * 0.09)))
	c.scatola(Vector3(0.08, 0.26, 0.09), "intonaco", Color("f4ecd8"), m * Arredi.T(Vector3(0.25, 0.06, 0), Vector3(0, 0, -0.8)))
	for q: Array in [[-2.6, 0.6], [-1.7, 3.4], [1.6, 0.9], [2.5, 2.6]]:
		c.sfera(0.22, "roccia", Color("ea7f6c") if q[1] < 2.0 else Color("4f9e84"), Arredi.T(p + Vector3(q[0], q[1], 0.66)), 7)
	punto(Vector2(22.0, -1.6), 1.9, "Guarda", recita.bind("ps_arco"), "", 2.4)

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
