extends Luogo
## Sotto il fondo del mare: una spiaggia mezza bianca e mezza nera, due fili e il telaio.

const CAPI := Vector2(0.0, -0.4)
var filo: Node3D
var telaio: Figura
var _n := FastNoiseLite.new()

func _init() -> void:
	_n.seed = 12
	_n.frequency = 0.03

func quota(x: float, z: float) -> float:
	return _n.get_noise_2d(x * 8.0, z * 8.0) * 0.12 - smoothstep(6.5, 12.0, z) * 1.6 - smoothstep(-14.0, -24.0, z) * 2.0

func colore_suolo(x: float, z: float, _y: float) -> Color:
	var m := smoothstep(-0.9, 0.9, x + _n.get_noise_2d(z * 22.0, 4.0) * 1.8)
	return Color("f0e8dc").lerp(Color("3a3654"), m).darkened(0.1 * absf(_n.get_noise_2d(x * 40.0, z * 40.0)))

func costruisci() -> void:
	limiti = Rect2(-10.6, -1.8, 21.2, 7.0)
	limiti_cam = Rect2(-6.0, 0.4, 12.0, 2.2)
	cam_dist = 15.0
	cam_pitch = 11.0
	cam_alza = 3.0
	if pos == Vector2.ZERO:
		pos = Vector2(-1.2, 4.0)
	ambiente({"alto": Color("05040f"), "mezzo": Color("16123a"), "basso": Color("4a3a78"), "sole_col": Color("ffe9b0"), "sole": Vector3(0.0, 0.3, -1), "stelle": 3.0, "ambiente": Color("b4a8dc"), "forza_ambiente": 0.7, "nebbia": Color("221c4c"), "luce": Color("ffeccc"), "forza": 1.2, "angolo": Vector3(-44, 30, 0), "da": 26.0, "a": 95.0})
	Costruttore.distesa(self, Costruttore.assi(-18, 18, 0.45, 120), Costruttore.assi(-20, 13, 0.45, 80), quota, colore_suolo, "sabbia", 5)
	var a := Costruttore.acqua(self, Costruttore.assi(-20, 20, 0.6, 160), Costruttore.assi(-26, 14, 0.6, 160), quota, 3)
	a.set_shader_parameter("cielo", Color("8a78c8"))
	a.set_shader_parameter("basso", Color("4a4888"))
	a.set_shader_parameter("fondo", Color("100e2c"))
	a.set_shader_parameter("schiuma", Color("e8dcff"))
	(get_node("Acqua") as Node3D).position.y = -0.5
	a.set_shader_parameter("quota", -0.5)
	var g := RandomNumberGenerator.new()
	g.seed = 12
	for i in 40:
		var p := Vector2(g.randf_range(-16, 16), g.randf_range(-12, 7))
		if limiti.grow(0.6).has_point(p):
			continue
		c.zona = 1 + i % 3
		c.roccia(Vector3(p.x, quota(p.x, p.y), p.y), g.randf_range(0.2, 0.9), Color("e8e0d4") if p.x < 0 else Color("2c2844"), i, 0.8)
	c.zona = 5
	filo = Node3D.new()
	add_child(filo)
	var k := Costruttore.new()
	Arredi.due_fili(k, Vector3(CAPI.x, 1.5, CAPI.y - 1.2), 15.0)
	k.luce(Vector3(CAPI.x, 2.4, CAPI.y + 0.4), Color("fff0d0"), 3.0, 9.0)
	k.posa(filo)
	c.blocca(Vector2(CAPI.x, CAPI.y - 1.4), Vector2(1.6, 0.6))
	# il nodo piccolo: un laccio e un nastro
	if not sfondo:
		c.anello(0.05, 0.11, "tela", Color("8a5a38"), Arredi.T(Vector3(-0.1, 1.42, CAPI.y - 0.84), Vector3(PI / 2, 0, 0.5)))
		c.anello(0.05, 0.11, "tela", Color("4f8ad0"), Arredi.T(Vector3(0.08, 1.42, CAPI.y - 0.82), Vector3(PI / 2, 0.4, -0.5)))
	if not Gioco.vale("lettera_nodo"):
		c.scatola(Vector3(0.4, 0.02, 0.5), "tela", Color("fbf6ea"), Arredi.T(Vector3(-7.4, quota(-7.4, 3.8) + 0.04, 3.8), Vector3(0, 0.3, 0)))
		c.roccia(Vector3(-7.5, 0.08, 3.7), 0.13, Color("f8f4ec"), 1)
		c.roccia(Vector3(-7.25, 0.08, 3.9), 0.13, Color("24222f"), 2)
	if not Gioco.vale("nd_perla"):
		c.sfera(0.1, "lume", Color("fff4e0"), Arredi.T(Vector3(7.56, quota(7.6, 4.0) + 0.12, 4.0)))
		c.sfera(0.1, "biolume", Color("8a78d8"), Arredi.T(Vector3(7.66, quota(7.6, 4.0) + 0.12, 4.0)))
		c.alone(Vector3(7.6, 0.25, 4.1), 1.2, Color(0.95, 0.9, 1, 0.6))
	Arredi.polvere(self, Vector3(12, 5, 6), Vector3(0, 3, -1), Color(1, 0.94, 0.85, 0.7), 60, 0.05)
	_gente()
	Suoni.musica("nodo")
	if not Gioco.vale("nd_inizio"):
		cartello("Il nodo", "Dove i due fili si toccano")
		Gioco.dopo = "nd_inizio"

func _gente() -> void:
	var vinto := Gioco.vale("nd_vinto") or Gioco.dopo == "nd_vinto_inizio"
	persona("lina", Vector2(-3.6, 1.6), recita.bind("nd_lina"), "dx")
	persona("ulisse", Vector2(-6.2, 0.4), recita.bind("nd_ulisse"), "dx")
	persona("iride", Vector2(-0.4, 5.0), recita.bind("nd_iride"), "su")
	persona("rocco", Vector2(-8.8, 1.4), recita.bind("nd_rocco"), "dx")
	persona("cala", Vector2(2.4, 3.4), recita.bind("nd_cala"), "sx")
	if Gioco.vale("sandro_dentro"):
		persona("sandro", Vector2(-5.0, 4.4), recita.bind("nd_sandro"), "dx")
	persona("teo", Vector2(3.4, 0.8), func() -> void: pass, "dx", "", "mai")
	persona("latta", Vector2(4.4, 1.6), func() -> void: pass, "dx", "", "mai")
	telaio = metti("telaio", Vector2(6.4, -1.3), "sx", 1.0)
	telaio.name = "Telaio"
	c.blocca(Vector2(6.4, -1.3), Vector2(1.8, 0.8))
	persona("riparatore", Vector2(5.8, 0.7), _teo, "sx")
	if vinto:
		telaio.suona("ko")
		Arredi.sedia(c, Arredi.T(Vector3(5.8, 0.06, 0.4), Vector3(0, 0.3, 0.09)))
	elif Gioco.vale("sedia3"):
		Arredi.sedia(c, Arredi.T(Vector3(7.6, 0.06, 0.9), Vector3(0, -0.6, 0.09)))
	if not Gioco.vale("nd_scelta"):
		punto(CAPI + Vector2(0, 0.7), 1.8, "Guarda", recita.bind("nd_mela"), "!nd_scelta", 2.0)
	punto(CAPI + Vector2(0, 0.7), 1.9, "I due capi", recita.bind("nd_filo"), "nd_scelta", 2.0)
	punto(Vector2(-7.4, 3.8), 1.6, "Raccogli", recita.bind("nd_lettera"), "!lettera_nodo", 0.8)
	punto(Vector2(7.6, 4.0), 1.6, "Raccogli", recita.bind("nd_perla"), "!nd_perla", 0.8)

func _teo() -> void:
	if Gioco.vale("nd_scelta"):
		await recita("nd_riparatore")
	elif Gioco.vale("nd_vinto"):
		await recita("nd_domanda")
	else:
		await recita("nd_ancora" if Gioco.vale("nd_provato") else "nd_teo")

func scontro_telaio() -> void:
	await _regia("scontro", "telaio")

## Da qui si riparte dopo ogni finale: "Torna al nodo".
func salva_nodo() -> void:
	Gioco.dopo = ""
	Gioco.punto = pos
	Gioco.salva()
	await get_tree().process_frame

func lega_nodo() -> void:
	dialogo.nascondi()
	var k := Costruttore.new()
	var o := Vector3(CAPI.x, 1.5, CAPI.y - 0.9)
	for i in 3:
		k.anello(0.26, 0.5, "lume", [Color("fff2cc"), Color("b9a6ff"), Color("ffd97a")][i], Arredi.T(o + Vector3((i - 1) * 0.3, 0, 0), Vector3(PI / 2 + 0.5 * (i - 1), 0.4 * i, 0.6 * (i - 1))))
	k.alone(o + Vector3(0, 0, 0.6), 14.0, Color(1.0, 0.95, 0.85, 0.7))
	var n := Node3D.new()
	add_child(n)
	k.posa(n)
	cam_fissa = Vector2(0.0, 1.0)
	Suoni.fx("luce", 0.7)
	var e := (get_tree().get_first_node_in_group("ambiente") as WorldEnvironment).environment
	await create_tween().tween_property(e, "ambient_light_energy", 1.6, 1.6).finished

func finale(quale: String) -> void:
	dialogo.chiudi()
	Gioco.finale(quale)
	await mai
