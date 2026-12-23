extends Luogo
## La Schiena: una scogliera nera con una nave spezzata sopra. Di giorno, poi di notte con il faro da campo a oriente.

const BUCO := Vector2(3.2, -1.7)       # da dove si esce dallo scafo
const FARO := Vector2(26.0, 0.4)
const RIFUGIATI := {"gemma": Vector2(6.0, 1.2), "nico": Vector2(4.6, 3.2), "profugo": Vector2(8.2, 0.0), "profuga": Vector2(9.0, 2.6)}
const VOCI := {"gemma": "r_gemma", "nico": "r_nico", "profugo": "r_profughi", "profuga": "r_profughi"}
const ALTRI := [["profuga", 1.0, -0.9], ["profugo", 5.2, -1.0], ["profuga", 7.0, -1.2], ["profugo", 10.6, 0.8], ["profuga", 10.2, 4.4], ["profugo", 7.0, 4.8]]
var notte := false
var folla: Array[Figura] = []
var pattuglia: Array[Figura] = []
var lampada: Figura
var fascio: Node3D
var luce_faro: OmniLight3D
var strappo: Node3D
var _n := FastNoiseLite.new()

func _init() -> void:
	_n.seed = 88
	_n.frequency = 0.02

func quota(x: float, z: float) -> float:
	var h := 0.24 + _n.get_noise_2d(x * 7.0, z * 7.0) * 0.26 + _n.get_noise_2d(x * 24.0, z * 24.0) * 0.05
	h += smoothstep(-5.0, -10.0, z + _n.get_noise_2d(x * 9.0, 9.0) * 3.0) * 1.8 - smoothstep(-15.0, -24.0, z) * 5.0
	h -= smoothstep(8.2, 12.5, z + _n.get_noise_2d(x * 9.0, 30.0) * 2.0) * 3.0
	# la gobba che nasconde la conca del faro
	h += smoothstep(4.0, 0.0, absf(x - 14.6)) * smoothstep(0.6, -3.0, z) * 2.6
	return h

func colore_suolo(x: float, z: float, y: float) -> Color:
	var k := _n.get_noise_2d(x * 12.0 + 50.0, z * 12.0) * 0.5 + 0.5
	var a := Color("4c5064").lerp(Color("868a98"), k)
	a = a.lerp(Color("5a6a58"), smoothstep(0.66, 0.84, _n.get_noise_2d(x * 14.0, z * 14.0 + 80.0) * 0.5 + 0.5) * 0.5)
	return Color("343848").lerp(a, smoothstep(-0.2, 0.2, y))

func costruisci() -> void:
	notte = Gioco.vale("ronda")
	limiti = Rect2(-19.0, -4.0, 38.4 if notte else 29.6, 11.0)
	limiti_cam = Rect2(-13.0, 0.0, 33.0, 4.4)
	if pos == Vector2.ZERO:
		pos = Vector2(-17.6, 3.0)
	if notte:
		ambiente({"alto": Color("060922"), "mezzo": Color("18204a"), "basso": Color("54405a"), "sole_col": Color("ffcf80"), "sole": Vector3(0.9, 0.0, -0.6), "stelle": 1.3, "ambiente": Color("7480c8"), "forza_ambiente": 0.55, "nebbia": Color("222a58"), "luce": Color("ffc070") if not Gioco.vale("faro_vinto") else Color("8ea4f4"), "forza": 1.1, "angolo": Vector3(-26, -72, 0)})
	else:
		ambiente({"alto": Color("55647e"), "mezzo": Color("98a4b0"), "basso": Color("dccab8"), "sole_col": Color("ffe8c8"), "sole": Vector3(-0.5, 0.14, -1), "stelle": 0.0, "ambiente": Color("b4c0ce"), "forza_ambiente": 0.9, "nebbia": Color("a0aab4"), "luce": Color("ffe6c8"), "forza": 1.4, "angolo": Vector3(-36, -44, 0), "da": 24.0, "a": 92.0})
	Costruttore.distesa(self, Costruttore.assi(-24, 36, 0.42, 200), Costruttore.assi(-16, 12, 0.42, 200), quota, colore_suolo, "roccia", 7)
	var a := Costruttore.acqua(self, Costruttore.assi(-24, 36, 0.6, 200), Costruttore.assi(-16, 12, 0.6, 200), quota, 4)
	a.set_shader_parameter("cielo", Color("5a6ab0") if notte else Color("b4c0cc"))
	a.set_shader_parameter("basso", Color("1c4468") if notte else Color("4a8494"))
	a.set_shader_parameter("fondo", Color("0a1638") if notte else Color("1c3e58"))
	var g := RandomNumberGenerator.new()
	g.seed = 52
	for i in 46:
		var x := g.randf_range(-23, 35)
		var z := g.randf_range(-11.0, -4.6) if i % 3 else g.randf_range(7.4, 9.6)
		if x > -7.0 and x < 12.0 and z > -8.0 and z < 0.0:
			continue
		c.zona = 100 + int((x + 40.0) / 13.0)
		var r := g.randf_range(0.6, 2.1) if z < 0 else g.randf_range(0.3, 0.8)
		c.roccia(Vector3(x, quota(x, z) + r * 0.15, z), r, Color("4a4e62").lightened(g.randf() * 0.14), i, 0.95)
		c.blocca_tondo(Vector2(x, z), r * 0.9)
	for i in 40:
		var x := g.randf_range(-22, 34)
		var z := g.randf_range(-3, 8)
		c.zona = 100 + int((x + 40.0) / 13.0)
		c.roccia(Vector3(x, quota(x, z), z), 0.07 + g.randf() * 0.2, Color("70748a") if i % 3 else Color("d8d4cc"), i)
	Arredi.relitto_spezzato(c, Vector3(3.4, 0.7, -6.4), 0.05)
	c.blocca(Vector2(-3.4, -5.0), Vector2(5.6, 2.3))
	c.blocca(Vector2(10.4, -5.0), Vector2(4.6, 2.3))
	_barca_blu()
	_riparo()
	_faro_da_campo()
	Arredi.polvere(self, Vector3(28, 2, 6), Vector3(6, 2, 2), Color(1, 1, 1, 0.4), 40, 0.05)
	if notte:
		_gente_notte()
	else:
		_gente_giorno()
	Suoni.musica("silenzio" if notte or Gioco.vale("relitto_voce") else "schiena")
	if not Gioco.vale("relitto_visto"):
		Gioco.segna("relitto_visto")
		cartello("La Schiena", "Oltre Bracciamare, sulla roccia")
		Gioco.dopo = "relitto_inizio"

func _barca_blu() -> void:
	c.zona = 60
	var p := Vector2(-9.6, 0.2)
	var o := Arredi.T(Vector3(p.x, quota(p.x, p.y) + 0.9, p.y), Vector3(0.1, 0.25, 0.1))
	c.scafo(4.4, 1.9, 1.0, -1.0, Color("3a6fae"), o)
	c.scatola(Vector3(3.2, 0.07, 1.3), "assi", Arredi.LEGNO, o * Arredi.T(Vector3(0, -0.3, 0)))
	for x: float in [-1.0, 0.7]:
		c.scatola(Vector3(0.32, 0.09, 1.6), "legno", Arredi.TRAVE, o * Arredi.T(Vector3(x, 0.0, 0)))
	for s: float in [-0.25, 0.25]:
		c.tratto(o * Vector3(-1.6, 0.14, s), o * Vector3(2.3, 0.3, s * 0.4), 0.04, 0.05, "legno", Color("d8b080"), 6)
	c.scatola(Vector3(0.36, 0.09, 0.26), "tela", Color("e8dcc0"), o * Arredi.T(Vector3(-0.3, -0.2, 0.2), Vector3(0, 0.4, 0)))
	c.blocca(p, Vector2(2.1, 0.8), 0.25)
	punto(p, 2.2, "Guarda", recita.bind("barca_elio"), "!barca_elio", 1.7)

## Le stuoie, i sassi bianchi, le coperte tirate fra le costole della nave.
func _riparo() -> void:
	c.zona = 62
	c.scatola(Vector3(2.6, 0.05, 2.2), "tela", Color("6a78a8"), Arredi.T(Vector3(1.2, 2.6, -3.0), Vector3(0.3, 0.1, 0.12)))
	c.scatola(Vector3(2.2, 0.05, 1.9), "tela", Color("a8a090"), Arredi.T(Vector3(5.8, 2.4, -3.0), Vector3(0.34, -0.1, -0.1)))
	for i in 12:
		var x := -4.4 + (i % 6) * 0.95
		var z := 4.6 + (i / 6) * 1.3
		c.scatola(Vector3(0.62, 0.05, 1.05), "tela", Color("8a8470").darkened((i % 3) * 0.08), Arredi.T(Vector3(x, quota(x, z) + 0.05, z), Vector3(0, 0.05 * (i % 3), 0)))
		c.sfera(0.1, "pietra", Color("f4f0e6"), Arredi.T(Vector3(x, quota(x, z) + 0.13, z + 0.1)), 7)
	punto(Vector2(-2.0, 4.4), 1.7, "Guarda", recita.bind("relitto_tenda"), "relitto_voce", 1.0)
	var l := Vector2(-6.4, 5.4)
	c.scatola(Vector3(0.4, 0.02, 0.3), "tela", Color("f4ecd8"), Arredi.T(Vector3(l.x, quota(l.x, l.y) + 0.08, l.y), Vector3(0, 0.4, 0)))
	c.sfera(0.1, "pietra", Color("f4f0e6"), Arredi.T(Vector3(l.x + 0.05, quota(l.x, l.y) + 0.14, l.y)), 7)
	if not Gioco.vale("lettera_compito"):
		c.alone(Vector3(l.x, quota(l.x, l.y) + 0.3, l.y + 0.2), 1.4, Color(1, 0.95, 0.8, 0.4))
	punto(l, 1.7, "Leggi", recita.bind("relitto_lettera"), "!lettera_compito", 0.9)
	var p := Vector2(8.6, -2.0)
	if not Gioco.vale("relitto_perla"):
		c.sfera(0.11, "lume", Color("d8ffe8"), Arredi.T(Vector3(p.x, 0.9, p.y - 0.4)), 9)
		c.alone(Vector3(p.x, 0.9, p.y - 0.2), 1.5, Color(0.7, 1, 0.85, 0.5))
	punto(p, 1.6, "Raccogli", recita.bind("relitto_perla"), "confessione !relitto_perla", 1.4)

func _faro_da_campo() -> void:
	if not notte:
		return
	c.zona = 64
	for q: Array in [[21.4, -3.4, 0.3], [25.0, -4.4, 0.0], [29.6, -3.6, -0.4], [31.0, 3.4, 1.4]]:
		Arredi.carro_olio(c, q[0], q[1], quota(q[0], q[1]), q[2])
	for q: Vector2 in [Vector2(23.0, 5.4), Vector2(23.8, 6.0), Vector2(28.8, 5.6)]:
		Arredi.barile(c, q.x, q.y, quota(q.x, q.y))
	c.tratto(Vector3(25.0, 0.9, -3.2), Vector3(26.2, 0.4, -0.6), 0.11, 0.11, "metallo", Color("b07a3a"), 8)
	lampada = metti("faro", FARO, "sx", 1.0)
	c.blocca(FARO, Vector2(1.9, 0.7))
	var spento := Gioco.vale("faro_vinto")
	if Gioco.dopo == "faro_vinto" or spento:
		lampada.suona("rotto")
	if spento:
		lampada.mat.set_shader_parameter("lampo", Color(0.06, 0.07, 0.16, 0.6))
		return
	var alto := 2.3 if Gioco.dopo == "faro_vinto" else 4.0
	fascio = Arredi.fascio(self, Vector3(FARO.x, alto, FARO.y - 0.2))
	luce_faro = OmniLight3D.new()
	luce_faro.position = Vector3(FARO.x - 0.4, alto, FARO.y + 1.4)
	luce_faro.light_color = Color("ffd890")
	luce_faro.light_energy = 5.0
	luce_faro.omni_range = 17.0
	add_child(luce_faro)

func _profughi(visibili: bool) -> void:
	for q: Array in ALTRI:
		var f := metti(q[0], Vector2(q[1], q[2]), "sx" if q[1] > 6.0 else "dx")
		f.visible = visibili
		folla.append(f)
		if visibili:
			c.blocca_tondo(Vector2(q[1], q[2]), 0.35)

func _gente_giorno() -> void:
	var fuori := Gioco.vale("relitto_voce")
	punto(BUCO, 2.2, "Ascolta", recita.bind("relitto_voce"), "!relitto_voce", 1.8)
	for id: String in RIFUGIATI:
		persona(id, RIFUGIATI[id], recita.bind(VOCI[id]), "sx", "Parla", "confessione !falco_visto")
		if not fuori:
			gente[id].fig.visible = false
			gente[id].ingombro.c = Vector2.INF
	if Gioco.vale("nascosti"):
		for id: String in RIFUGIATI:
			gente[id].fig.visible = false
			gente[id].ingombro.c = Vector2.INF
	_profughi(fuori and not Gioco.vale("nascosti"))
	var amici := ["lina", "ulisse", "sandro", "iride"]
	if fuori:
		persona("rocco", Vector2(1.4, 1.6), recita.bind("r_rocco"), "giu", "Parla", "confessione !falco_visto")
	else:
		amici.insert(2, "rocco")
	seguaci(amici)
	if Gioco.vale("falco_visto"):
		_metti_pattuglia(Gioco.vale("liberi"))
		gente.rocco.fig.position = Vector3(6.4, quota(6.4, 1.6), 1.6)
		gente.rocco.fig.verso = "dx"
		gente.rocco.ingombro.c = Vector2.INF
		if Gioco.dopo != "ronda_vinta":
			innesco(Rect2(6.4, -5, 1.4, 14), "ronda_ancora", "falco_visto !ronda")

func _metti_pattuglia(pochi := false) -> void:
	persona("falco", Vector2(9.4, 2.0), func() -> void: pass, "sx", "", "mai")
	for q: Array in [["marinaio", 10.8, 0.8], ["marinaio", 10.6, 3.2], ["balestriere", 12.0, 2.0]].slice(0, 1 if pochi else 3):
		pattuglia.append(metti(q[0], Vector2(q[1], q[2]), "sx"))
		c.blocca_tondo(Vector2(q[1], q[2]), 0.4)

func _gente_notte() -> void:
	_profughi(Gioco.dopo not in ["faro_vinto"])
	persona("gemma", RIFUGIATI.gemma, recita.bind("r_gemma2"), "dx", "Parla", "faro_acceso !faro_visto")
	persona("nico", RIFUGIATI.nico, recita.bind("r_nico"), "dx", "Parla", "mai")
	var visto := Gioco.vale("faro_visto")
	persona("ulisse", Vector2(18.0, 3.8) if visto else Vector2(9.6, 2.6), recita.bind("r_ulisse2"), "dx", "Parla", "faro_acceso !faro_visto")
	persona("iride", Vector2(19.0, 4.6) if visto else Vector2(11.4, 4.2), recita.bind("r_iride2"), "dx", "Parla", "faro_acceso !faro_visto")
	seguaci(["lina", "rocco", "sandro"])
	punto(Vector2(16.4, 2.6), 2.2, "Al faro", recita.bind("verso_faro"), "faro_acceso !faro_visto", 1.8)
	if Gioco.dopo != "faro_vinto":
		innesco(Rect2(18.4, -5, 1.2, 14), "faro_ancora", "faro_visto !faro_vinto")

func _process(dt: float) -> void:
	super(dt)
	if fascio:
		fascio.rotation.y = sin(Time.get_ticks_msec() * 0.0006) * 0.42 + 0.2
		luce_faro.light_energy = 4.6 + sin(Time.get_ticks_msec() * 0.011) * 0.4

# --- regia ---------------------------------------------------------------------

## Più persone camminano insieme.
func _insieme(chi: Array, v := 2.6) -> void:
	var w := create_tween().set_parallel()
	for q: Array in chi:
		var f: Figura = q[0]
		var da := Vector2(f.position.x, f.position.z)
		var ritardo: float = q[2] if q.size() > 2 else 0.0
		w.tween_method(func(x: Vector2) -> void:
			if f.anim != "cammina":
				f.guarda(q[1] - da)
				f.suona("cammina")
			f.position = Vector3(x.x, suolo(x), x.y)
			if x.is_equal_approx(q[1]):
				f.suona("fermo"), da, q[1], da.distance_to(q[1]) / v).set_delay(ritardo)
	await w.finished
	for q: Array in chi:
		q[0].suona("fermo")

func _entra(f: Figura, p: Vector2) -> void:
	f.position = Vector3(p.x, suolo(p), p.y)
	f.visible = true

func escono() -> void:
	dialogo.nascondi()
	cam_fissa = Vector2(5.0, 1.4)
	var chi := []
	for i in RIFUGIATI.size():
		var id: String = RIFUGIATI.keys()[i]
		_entra(gente[id].fig, BUCO)
		chi.append([gente[id].fig, RIFUGIATI[id], 0.5 + i * 0.35])
		gente[id].ingombro.c = RIFUGIATI[id]
	for i in folla.size():
		_entra(folla[i], BUCO)
		chi.append([folla[i], Vector2(ALTRI[i][1], ALTRI[i][2]), 1.2 + i * 0.3])
	# Nora e gli altri fanno posto; Rocco resta un passo indietro
	var r: Figura = compagni.pop_at(2)
	gente.rocco = {"fig": r, "pos": Vector2(1.4, 1.6), "verso": "giu", "ingombro": {"c": Vector2.INF, "r": 0.45}}
	punti.append({"pos": Vector2(1.4, 1.6), "r": 1.9, "testo": "Parla", "fa": recita.bind("r_rocco"), "chi": "rocco", "alto": 2.35, "se": "confessione !falco_visto"})
	chi.append([r, Vector2(1.4, 1.6)])
	chi.append([nora, Vector2(3.4, 1.6)])
	set_process(false)
	for f in compagni:
		var k := compagni.find(f)
		chi.append([f, Vector2(2.4 - k * 0.9, 2.8 + (k % 2) * 0.7)])
	for x in 20:
		_camera(1.0 / 20.0)
	await _insieme(chi)
	pos = Vector2(3.4, 1.6)
	for i in scia.size():
		scia[i] = pos + Vector2(-0.07 * i, 0.5)
	nora.verso = "dx"
	set_process(true)
	Suoni.musica("silenzio")

func arriva_ronda() -> void:
	cam_fissa = null
	await _righe("ronda")

func rientrano() -> void:
	dialogo.nascondi()
	var chi := []
	for i in RIFUGIATI.size():
		chi.append([gente[RIFUGIATI.keys()[i]].fig, BUCO, i * 0.15])
	for i in folla.size():
		chi.append([folla[i], BUCO, 0.1 + i * 0.12])
	await _insieme(chi, 4.2)
	for q: Array in chi:
		q[0].visible = false
	for id: String in RIFUGIATI:
		gente[id].ingombro.c = Vector2.INF

func entra_falco() -> void:
	dialogo.nascondi()
	cam_fissa = Vector2(7.6, 1.8)
	_metti_pattuglia()
	if Gioco.vale("liberi"):
		pattuglia.append(metti("balestriere", Vector2(12.6, 3.4), "sx"))
	var chi := [[gente.falco.fig, Vector2(9.4, 2.0)], [gente.rocco.fig, Vector2(6.4, 1.6), 0.6], [nora, Vector2(5.6, 2.4)]]
	for f in pattuglia:
		chi.append([f, Vector2(f.position.x, f.position.z)])
	gente.falco.fig.position.x += 7.0
	for f in pattuglia:
		f.position.x += 7.0
	gente.rocco.ingombro.c = Vector2.INF
	await _insieme(chi, 3.2)
	pos = Vector2(5.6, 2.4)
	nora.verso = "dx"
	gente.rocco.fig.verso = "dx"

## Tre marinai si tolgono il berretto e se ne vanno.
func disertano() -> void:
	dialogo.nascondi()
	var chi := []
	for i in 3:
		var f: Figura = pattuglia.pop_back()
		chi.append([f, Vector2(18.0, 5.0 + i * 0.5), i * 0.5])
	await _insieme(chi, 3.0)
	for q: Array in chi:
		q[0].visible = false

func scontro_ronda() -> void:
	cam_fissa = null
	await _regia("scontro", "ronda_l" if Gioco.vale("liberi") else "ronda")

func falco_via() -> void:
	dialogo.nascondi()
	if not gente.has("falco"):
		return
	var chi := [[gente.falco.fig, Vector2(17.6, 3.4)]]
	for i in pattuglia.size():
		chi.append([pattuglia[i], Vector2(17.8, 2.4 + i), 0.2 * i])
	await _insieme(chi, 3.2)
	for q: Array in chi:
		q[0].visible = false
	if Gioco.vale("nascosti"):
		chi = []
		for id: String in RIFUGIATI:
			_entra(gente[id].fig, BUCO)
			chi.append([gente[id].fig, RIFUGIATI[id]])
		for i in folla.size():
			_entra(folla[i], BUCO)
			chi.append([folla[i], Vector2(ALTRI[i][1], ALTRI[i][2]), 0.3 + i * 0.1])
		await _insieme(chi, 3.4)

func accende_faro() -> void:
	dialogo.chiudi()
	Gioco.dopo = "faro_acceso"
	Gioco.vai("relitto", Vector2(7.6, 2.4))
	await mai

func spegne_faro() -> void:
	dialogo.nascondi()
	Suoni.fx("tira", 0.6)
	var w := create_tween()
	w.tween_interval(0.8)
	await w.finished
	Suoni.fx("tonfo", 0.7)
	if fascio:
		fascio.queue_free()
		fascio = null
	Suoni.musica("")
	var sole: DirectionalLight3D = get_node("Sole")
	var s := create_tween().set_parallel()
	s.tween_property(luce_faro, "light_energy", 0.0, 0.5)
	s.tween_property(sole, "light_energy", 0.35, 0.6)
	s.tween_property(sole, "light_color", Color("8ea4f4"), 0.6)
	s.tween_method(func(k: float) -> void: lampada.mat.set_shader_parameter("lampo", Color(0.06, 0.07, 0.16, k)), 0.0, 0.62, 0.5)
	await s.finished

## Lo strappo: una fessura nell'aria con dentro un altro posto, senza una luce accesa.
func squarcio() -> void:
	dialogo.nascondi()
	strappo = Node3D.new()
	strappo.position = Vector3(22.4, 0.5, -1.4)
	add_child(strappo)
	var f := func(t: float) -> float: return pow(sin(t * PI), 0.75) * 2.3 + sin(t * 31.0) * 0.09
	for strato in 2:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		for i in 41:
			var t := i / 40.0
			var l: float = f.call(t) + (0.16 if strato == 0 else 0.0)
			var y := t * 6.6 - (0.12 if strato == 0 else 0.0) * (1.0 - 2.0 * t)
			var col := Color("d8f0ff") if strato == 0 else Color("0c1a38").lerp(Color("5a86a8"), smoothstep(0.55, 0.28, t) if t > 0.28 else 0.35 + t)
			for lato: float in [-1.0, 1.0]:
				st.set_color(col)
				st.add_vertex(Vector3(lato * l, y, strato * 0.03))
		_foglia(st.commit())
	# dentro: l'acqua, un ponte, le case con la soglia bagnata, qualcuno sulla riva
	var k := Costruttore.new()
	var scuro := Color("0a1226")
	k.scatola(Vector3(3.9, 1.5, 0.02), "biolume", Color("1a3450") * 0.6, Arredi.T(Vector3(0, 1.35, 0.06)))
	k.scatola(Vector3(4.0, 0.12, 0.02), "biolume", scuro, Arredi.T(Vector3(0, 3.05, 0.08)))
	for i in 5:
		k.cilindro(0.3, 0.3, 0.02, "biolume", scuro.lightened(0.05), Arredi.T(Vector3(-1.5 + i * 0.75, 2.7, 0.075), Vector3(PI / 2, 0, 0)), 14)
		k.scatola(Vector3(0.12, 1.0, 0.02), "biolume", scuro, Arredi.T(Vector3(-1.86 + i * 0.75, 2.55, 0.08)))
	for q: Array in [[-1.35, 0.8, 1.0], [-0.45, 0.65, 1.35], [0.6, 0.8, 1.1], [1.4, 0.6, 0.8]]:
		k.scatola(Vector3(q[1], q[2], 0.02), "biolume", scuro.lightened(0.03), Arredi.T(Vector3(q[0], 1.75 + q[2] * 0.5, 0.1)))
		k.cilindro(0.0, q[1] * 0.75, 0.42, "biolume", scuro, Arredi.T(Vector3(q[0], 1.95 + q[2], 0.1)), 4)
		k.scatola(Vector3(0.14, 0.18, 0.02), "biolume", Color("16244a"), Arredi.T(Vector3(q[0], 1.95 + q[2] * 0.4, 0.13)))
	k.posa(strappo, false)
	var chi := Figura.crea("mirta", 0.42)
	chi.mat.set_shader_parameter("lampo", Color(0.03, 0.05, 0.12, 0.92))
	chi.position = Vector3(0.1, 1.35, 0.2)
	strappo.add_child(chi)
	var l := OmniLight3D.new()
	l.light_color = Color("a8d8ff")
	l.light_energy = 3.0
	l.omni_range = 9.0
	l.position = Vector3(0, 3.0, 1.6)
	strappo.add_child(l)
	Suoni.fx("rotta", 0.5)
	Suoni.musica("silenzio")
	strappo.scale = Vector3(0.02, 0.1, 1)
	var w := create_tween()
	w.tween_property(strappo, "scale", Vector3(0.05, 1, 1), 0.35).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	w.tween_property(strappo, "scale", Vector3.ONE, 1.4).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	await w.finished

func _foglia(m: Mesh) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = m
	var s := StandardMaterial3D.new()
	s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	s.vertex_color_use_as_albedo = true
	s.vertex_color_is_srgb = true
	s.cull_mode = BaseMaterial3D.CULL_DISABLED
	s.disable_fog = true
	mi.material_override = s
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	strappo.add_child(mi)

func squarcio_chiude() -> void:
	dialogo.nascondi()
	Suoni.fx("tira", 0.5)
	var w := create_tween()
	w.tween_property(strappo, "scale", Vector3(0.03, 1, 1), 0.6).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	w.tween_property(strappo, "position:y", 7.0, 0.3)
	w.parallel().tween_property(strappo, "scale:y", 0.02, 0.3)
	await w.finished
	strappo.queue_free()
