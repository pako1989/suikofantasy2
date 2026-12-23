extends Luogo
## La strada lastricata, di notte, dritta verso il largo. Qui si parla poco.

var _n := FastNoiseLite.new()

func _init() -> void:
	_n.seed = 90
	_n.frequency = 0.02

func quota(x: float, z: float) -> float:
	var h := -0.24 + _n.get_noise_2d(x * 7.0, z * 7.0) * 0.5 - absf(z - 1.0) * 0.02
	return lerpf(0.1, h, smoothstep(1.2, 2.8, absf(z - 1.0)))

func costruisci() -> void:
	limiti = Rect2(-9, -0.4, 18, 2.8)
	limiti_cam = Rect2(-2, 0.6, 4, 0.8)
	cam_dist = 13.0
	cam_pitch = 10.0
	cam_alza = 2.2
	pos = Vector2(-7.0, 1.0)
	ambiente({"alto": Color("080c26"), "mezzo": Color("1b2658"), "basso": Color("4a66a8"), "sole_col": Color("e0e8ff"), "sole": Vector3(0.12, 0.2, -1), "stelle": 1.5, "ambiente": Color("8496dc"), "forza_ambiente": 0.6, "nebbia": Color("26386e"), "luce": Color("b4c4ff"), "forza": 1.0, "angolo": Vector3(-38, 26, 0), "da": 26.0, "a": 130.0})
	Costruttore.distesa(self, Costruttore.assi(-16, 16, 0.42, 220), Costruttore.assi(-12, 8, 0.42, 220), quota, func(_x: float, _z: float, y: float) -> Color: return Color("3c3f5e").lerp(Color("8f8a9c"), smoothstep(-0.2, 0.2, y)), "sabbia", 4)
	var a := Costruttore.acqua(self, Costruttore.assi(-16, 16, 0.6, 220), Costruttore.assi(-12, 8, 0.6, 220), quota, 3)
	a.set_shader_parameter("cielo", Color("6a88d8"))
	a.set_shader_parameter("basso", Color("1f3f74"))
	a.set_shader_parameter("fondo", Color("0c1a40"))
	a.set_shader_parameter("schiuma", Color("b8c8f4"))
	var g := RandomNumberGenerator.new()
	g.seed = 6
	for i in 34:
		c.zona = 1 + i / 12
		for k in 3:
			var x := -17.0 + i * 1.04
			var z := 0.0 + k * 1.0
			c.scatola(Vector3(0.96, 0.3, 0.92), "pietra", Color("a4a6bc").darkened(g.randf() * 0.2), Arredi.T(Vector3(x, 0.0 + g.randf() * 0.03, z), Vector3(g.randf_range(-0.03, 0.03), 0, g.randf_range(-0.03, 0.03))))
	c.zona = 8
	for i in 9:
		Arredi.nave_muta(c, Vector3(-52 + i * 13.0, -0.6, -44.0 - (i * 5 % 4) * 9.0), 11.0, 0.3 - i * 0.07)
	for i in 10:
		var x := g.randf_range(-13, 13)
		var z := -4.0 - g.randf() * 5.0
		c.roccia(Vector3(x, quota(x, z), z), g.randf_range(0.3, 0.9), Color("5a5a78"), i)
	Arredi.polvere(self, Vector3(12, 2, 5), Vector3(0, 2, 0), Color(0.7, 0.85, 1.0, 0.6), 40, 0.05)
	persona("ufficiale", Vector2(2.6, 1.0), func() -> void: pass, "sx", "", "mai")
	Suoni.musica("silenzio")

func _ready() -> void:
	super()
	if Gioco.dopo == "" and not sfondo:
		Gioco.dopo = "duello_prima"
		occupato = true
		_seguito.call_deferred()

func duello() -> void:
	dialogo.chiudi()
	await cammina("nora", Vector2(-2.0, 1.0))
	cam_fissa = Vector2(0.3, 1.0)
	Suoni.musica("capo")
	var vinta := false
	while not vinta:
		var d := Duello.new(self, nora, gente.ufficiale.fig)
		ui.add_child(d)
		vinta = await d.finito
		d.queue_free()
		dialogo.apri()
		if not vinta:
			await _righe("duello_perso")
			dialogo.chiudi()
	Suoni.musica("")
	await _righe("duello_vinto")

func elmo_cade() -> void:
	gente.ufficiale.fig.cambia("cala")
	gente.ufficiale.fig.suona("fermo")
	nora.suona("fermo")
	var k := Costruttore.new()
	k.sfera(0.2, "metallo", Color("4a5688"), Arredi.T(Vector3.ZERO), 10)
	var e := Node3D.new()
	k.posa(e)
	add_child(e)
	var p: Vector3 = gente.ufficiale.fig.position
	var w := create_tween()
	w.tween_method(func(t: float) -> void:
		e.position = p + Vector3(t * 1.6, maxf(0.0, 1.5 * (1.0 - t * 2.2)) + absf(sin(t * 9.0)) * 0.3 * (1.0 - t) + 0.24, 0.5)
		e.rotation.z = -t * 9.0, 0.0, 1.0, 1.3)

func fine_capitolo() -> void:
	dialogo.chiudi()
	Gioco.dopo = ""
	Gioco.punto = Vector2.INF
	Gioco.luogo = "santa_chiglia"
	Gioco.salva()
	Gioco.vai("fine")
	await mai
