extends LuogoIride
## Le Canne: un bosco di corallo a tubi che suona col vento. Lame d'acqua attraversano la strada, con un tempo loro.

const GIRO := 4.4                     # secondi fra una lama e l'altra
const AVVISO := 1.15                  # la riga di schiuma che la annuncia
const PASSA := 0.95                   # quanto dura la lama
const CORSIE := [-12.0, -2.0, 9.0]
const TAGLIATA := Vector2(-6.6, -2.4)
const PENTOLA := Vector2(16.2, 1.0)
var _n := FastNoiseLite.new()
var _lame: Array[Dictionary] = []     # {x, t, nodo, schiuma, echi}
var _preso := false

func _init() -> void:
	super()
	_n.seed = 23
	_n.frequency = 0.02

func quota(x: float, z: float) -> float:
	var h := 0.2 + _n.get_noise_2d(x * 5.0, z * 5.0) * 0.2 + _n.get_noise_2d(x * 22.0, z * 22.0) * 0.03
	for q: float in CORSIE:   # i solchi scavati dalle lame
		h -= smoothstep(1.5, 0.5, absf(x - q + sin(z * 0.7) * 0.2)) * 0.17
	h += smoothstep(-5.0, -12.0, z + _n.get_noise_2d(x * 7.0, 9.0) * 3.0) * 1.9
	h -= smoothstep(9.0, 14.0, z) * 1.6
	return h

func colore_suolo(x: float, z: float, _y: float) -> Color:
	var k := _n.get_noise_2d(x * 9.0 + 50.0, z * 9.0) * 0.5 + 0.5
	var a := Color("d8b4b8").lerp(Color("f0dccc"), k)
	a = a.lerp(Color("8a6a9a"), smoothstep(0.58, 0.8, _n.get_noise_2d(x * 14.0, z * 14.0 + 80.0) * 0.5 + 0.5) * 0.5)
	for q: float in CORSIE:
		a = a.lerp(Color("4a7a88"), smoothstep(1.35, 0.5, absf(x - q + sin(z * 0.7) * 0.2)) * 0.8)
	return a

func costruisci() -> void:
	limiti = Rect2(-27.0, -4.4, 57.0, 11.8)
	limiti_cam = Rect2(-20, 0.0, 44, 4.6)
	if pos == Vector2.ZERO:
		pos = Vector2(-25.0, 2.4)
	ambiente({"alto": Color("3a4a9a"), "mezzo": Color("a08ac8"), "basso": Color("ffd0b8"), "sole_col": Color("ffeed0"), "sole": Vector3(-0.4, 0.26, -1), "stelle": 0.0, "ambiente": Color("c8b8dc"), "forza_ambiente": 0.85, "nebbia": Color("c8a8c8"), "luce": Color("ffdcb8"), "forza": 1.65, "angolo": Vector3(-36, -38, 0), "da": 20.0, "a": 78.0, "densita": 0.85})
	Costruttore.distesa(self, Costruttore.assi(-34, 38, 0.42, 200), Costruttore.assi(-17, 12, 0.42, 200), quota, colore_suolo, "sabbia", 7)
	Arredi.mare_in_piedi(self, Color("8aa8d0"), Color("3a4a90"), Color("fff0f0"))
	_bosco()
	_cose()
	for x: float in CORSIE:
		_lama(x)
	Arredi.polvere(self, Vector3(30, 2, 6), Vector3(3, 2, 2), Color(1.0, 0.85, 0.95, 0.6), 60, 0.05)
	carovana()
	if sfondo:
		return
	Suoni.musica("guscio")
	arrivo("ir_can_vista", "Le Canne", "Il corallo che suona", "ir_can_inizio")

## Un ciuffo di canne d'organo: tubi di altezze diverse, con la bocca scura.
func _ciuffo(p: Vector3, n: int, h: float, col: Color, g: RandomNumberGenerator) -> void:
	for i in n:
		var a := i * 2.4
		var d := 0.16 + sqrt(float(i)) * 0.34
		var alto := h * g.randf_range(0.45, 1.0)
		var r := g.randf_range(0.15, 0.3)
		var q := p + Vector3(cos(a) * d, alto * 0.5 - 0.2, sin(a) * d * 0.7)
		var piega := Vector3(sin(a) * 0.06, 0, -cos(a) * 0.08)
		var tinta := col.lerp(Color("f4c0c8"), g.randf() * 0.35)
		var o := Arredi.T(q, piega)
		c.cilindro(r, r * 0.86, alto, "scafo", tinta, o, 9)
		c.anello(r * 0.72, r * 1.22, "tela", tinta.lightened(0.3), o * Arredi.T(Vector3(0, alto * 0.5, 0)))
		c.cilindro(r * 0.8, r * 0.8, 0.03, "tela", Color("2a1a3a"), o * Arredi.T(Vector3(0, alto * 0.5 + 0.01, 0)), 9)
		if i % 3 == 0:   # la bocca di lato, come nelle canne d'organo
			c.scatola(Vector3(r * 1.1, 0.12, 0.05), "tela", Color("2a1a3a"), o * Arredi.T(Vector3(0, -alto * 0.5 + 0.75, r * 0.93)))

func _bosco() -> void:
	var g := RandomNumberGenerator.new()
	g.seed = 77
	var tinte := [Color("c0607a"), Color("a05aa0"), Color("d88a70"), Color("7a5ab0")]
	for i in 46:   # il fondo, fitto e alto
		var x := -31.0 + i * 1.5
		var z := -7.4 - (i % 3) * 2.3
		if CORSIE.any(func(q: float) -> bool: return absf(q - x) < 1.7):
			continue
		c.zona = 10 + int((x + 32.0) / 13.0)
		_ciuffo(Vector3(x, quota(x, z), z), 5, 5.0 + (i * 7 % 5) * 1.1, tinte[i % 4], g)
	for q: Array in [[-20.0, -3.4, 4.2], [-16.4, -4.0, 3.2], [-9.6, -4.2, 5.6], [1.6, -3.6, 4.0], [6.4, -4.2, 5.0], [12.4, -3.8, 6.0], [19.0, -3.6, 4.4], [23.6, -4.0, 3.4], [-22.0, 7.6, 1.5], [-7.4, 7.8, 1.4], [3.4, 7.9, 1.6], [13.6, 8.0, 1.3], [22.0, 7.8, 1.5]]:
		c.zona = 20 + int((q[0] + 30.0) / 13.0)
		_ciuffo(Vector3(q[0], quota(q[0], q[1]), q[1]), 6 if q[1] < 0.0 else 4, q[2], tinte[int(absf(q[0])) % 4], g)
		c.blocca_tondo(Vector2(q[0], q[1]), 0.95)
	for i in 36:
		var x := g.randf_range(-29, 34)
		var z := g.randf_range(-6.4, -4.6) if i % 2 else g.randf_range(7.4, 9.2)
		c.zona = 30 + int((x + 30.0) / 13.0)
		if i % 3:
			Arredi.corallo(c, x, z, quota(x, z), g.randf_range(0.4, 0.9), [Color("f0a0b0"), Color("8fd0d8"), Color("f0c890")][i % 3], i, i % 5 == 0)
		else:
			Arredi.alga(c, x, z, quota(x, z), g.randf_range(0.5, 1.4), Color("7a6ab8"), i)

func _cose() -> void:
	c.zona = 50
	# la canna segata
	var y := quota(TAGLIATA.x, TAGLIATA.y)
	c.cilindro(1.0, 1.12, 1.0, "scafo", Color("8a4a78"), Arredi.T(Vector3(TAGLIATA.x, y + 0.4, TAGLIATA.y)), 18)
	c.cilindro(0.98, 0.98, 0.04, "intonaco", Color("fff4ec"), Arredi.T(Vector3(TAGLIATA.x, y + 0.91, TAGLIATA.y)), 18)
	c.cilindro(0.72, 0.72, 0.05, "tela", Color("1a1028"), Arredi.T(Vector3(TAGLIATA.x, y + 0.915, TAGLIATA.y)), 18)
	for i in 9:   # la polvere bianca del taglio
		var a := i * 0.7
		c.cilindro(0.2, 0.26, 0.02, "intonaco", Color("f8f0ea"), Arredi.T(Vector3(TAGLIATA.x + cos(a) * 1.5, y + 0.03, TAGLIATA.y + 0.4 + sin(a) * 0.8)), 8)
	c.blocca_tondo(TAGLIATA, 1.1)
	punto(TAGLIATA + Vector2(0, 0.8), 1.9, "Guarda", recita.bind("ir_can_taglio"), "", 1.6)
	tavola(Vector2(4.6, -2.2), "ir_can_tavola", -0.12)
	# la canna caduta, con la perla in fondo
	var p := Vector2(12.6, 6.1)
	y = quota(p.x, p.y)
	c.cilindro(0.36, 0.44, 3.0, "scafo", Color("c8708a"), Arredi.T(Vector3(p.x + 1.6, y + 0.36, p.y + 0.1), Vector3(0, 0.15, PI / 2)), 12)
	c.blocca(Vector2(p.x + 1.7, p.y + 0.1), Vector2(1.4, 0.35))
	perla(p, y + 0.1, "ir_can_perla", "ir_can_perla", Color("a8f0f4"))
	innesco(Rect2(-16.4, -6, 1.6, 16), "ir_can_lame", "ir_can_inizio !ir_can_lame")
	innesco(Rect2(-5.2, -6, 1.5, 16), "ir_can_tazio", "ir_can_lame !ir_can_tazio")
	innesco(Rect2(14.0, -6, 1.6, 16), "ir_can_battaglia", "ir_can_tazio !ir_can_vinto !ir_can_visto")
	innesco(Rect2(15.0, -6, 1.6, 16), "ir_can_ancora", "ir_can_visto !ir_can_vinto")
	if Gioco.vale("ir_can_visto"):
		_posa_pentola()
	if not Gioco.vale("ir_can_vinto") and not sfondo:
		for q: Array in [[18.6, -0.6], [19.6, 1.6], [18.4, 4.2]]:
			eco(Vector2(q[0], q[1]), 0.6, Color("ff9a8a"), "!ir_can_vinto")
	punto(Vector2(28.4, 2.2), 2.4, "Prosegui", recita.bind("ir_can_uscita"), "", 1.8)

func _posa_pentola() -> void:
	var k := Costruttore.new()
	load("res://mondo/ir_borgo.gd").pentola(k, Vector3(PENTOLA.x, quota(PENTOLA.x, PENTOLA.y), PENTOLA.y), false)
	k.posa(self)

# --- le lame -------------------------------------------------------------------

func _lama(x: float) -> void:
	var k := Costruttore.new()
	for i in 7:
		k.scafo(2.5, 7.0, 1.5, 1.0, Color("e4fbfb") if i % 3 == 0 else Color("6cc0d4"), Arredi.T(Vector3((i % 3) * 0.6 - 0.6, 0, -1.7 * i), Vector3(0, 0.08 * i, 0)))
	for i in 10:
		k.sfera(0.24 + 0.06 * (i % 3), "tela", Color("ffffff"), Arredi.T(Vector3(sin(i * 2.0) * 1.0, 1.0 + 0.2 * (i % 2), 2.4 - i * 1.0)), 7)
	var nodo := Node3D.new()
	k.posa(nodo, false)
	nodo.visible = false
	add_child(nodo)
	var f := Costruttore.new()   # la riga di schiuma che arriva prima
	for i in 40:
		f.sfera(0.2 + 0.09 * (i * 7 % 4), "tela", Color("f4ffff") if i % 3 else Color("bfeaf0"), Arredi.T(Vector3(sin(i * 2.3) * 0.62, 0.0, -9.6 + i * 0.6)).scaled_local(Vector3(1.0, 0.3, 1.5)), 7)
	var s := Node3D.new()
	f.posa(s, false)
	s.position = Vector3(x, 0.04, 0.0)
	add_child(s)
	var e: Array = []
	if not sfondo:
		for i in 6:
			e.append(eco(Vector2(x, -4.0 + i * 2.2), 0.5))
	_lame.append({"x": x, "t": 1.0 + absf(x) * 0.37, "nodo": nodo, "schiuma": s, "echi": e, "ferma": false})

## In che momento è la corsia: 0 = libera, 1 = sta arrivando, 2 = passa.
func fase(l: Dictionary) -> int:
	var t: float = fposmod(l.t, GIRO)
	return 0 if t < GIRO - AVVISO - PASSA else 1 if t < GIRO - PASSA else 2

func _mostra_lama(l: Dictionary) -> void:
	var t: float = fposmod(l.t, GIRO)
	var f := fase(l)
	l.schiuma.visible = f > 0
	l.schiuma.scale = Vector3(1.0 + 0.1 * sin(_orologio * 9.0), smoothstep(GIRO - AVVISO - PASSA, GIRO - AVVISO - PASSA + 0.35, t), 1.0)
	l.schiuma.position.z = sin(_orologio * 5.0) * 0.25
	l.nodo.visible = f == 2 or t < 0.25 and l.t > GIRO
	if l.nodo.visible:
		var u := (t - (GIRO - PASSA)) / PASSA if f == 2 else 1.0 + t / PASSA
		var z := lerpf(-13.0, 17.0, u)
		l.nodo.position = Vector3(l.x, -0.4 - 0.8 * smoothstep(5.0, 14.0, absf(z - 2.0)), z)
	for e: Dictionary in l.echi:
		e.col = [Color("8ff0e4"), Color("ffd070"), Color("ff7a6a")][f]

func _process(dt: float) -> void:
	super(dt)
	dt = minf(dt, 0.05)
	for l in _lame:
		if l.ferma:
			continue
		var prima := fase(l)
		if not occupato:
			l.t += dt
		_mostra_lama(l)
		if fase(l) == 2 and prima != 2 and absf(l.x - pos.x) < 12.0:
			Suoni.fx("onda", 1.5, 0.6 * (1.0 - absf(l.x - pos.x) / 14.0))
		if not occupato and not _preso and not Gioco.in_cambio and fase(l) == 2 and absf(pos.x - l.x) < 0.95:
			_bagna(l)

func _bagna(l: Dictionary) -> void:
	_preso = true
	occupato = true
	Suoni.fx("acqua", 0.7)
	nora.suona("colpito" if nora.ha("colpito") else "fermo")
	await _regia("scossa", "0.5")
	await riporta(Vector2(l.x - 2.6, clampf(pos.y, 0.0, 5.0)))
	l.t = 0.0
	occupato = false
	if not Gioco.vale("ir_bagnati"):
		await recita("ir_can_presa")
	else:
		avviso("Aspetta che la lama si ritiri, poi passa")
	_preso = false

## Una lama intera, guardata da vicino, mentre si parla.
func _una_lama(l: Dictionary, dopo_schiuma := 0.0) -> void:
	l.ferma = true
	l.t = GIRO * 2.0 - AVVISO - PASSA
	var w := create_tween()
	w.tween_method(func(t: float) -> void:
		l.t = t
		_mostra_lama(l), l.t, GIRO * 2.0 - PASSA, AVVISO + dopo_schiuma)
	w.tween_callback(func() -> void: Suoni.fx("onda", 1.3))
	w.tween_method(func(t: float) -> void:
		l.t = t
		_mostra_lama(l), GIRO * 2.0 - PASSA, GIRO * 2.0 + 0.24, PASSA + 0.24)
	await w.finished
	l.t = 0.0
	l.nodo.visible = false
	l.ferma = false

func mostra_lama() -> void:
	dialogo.nascondi()
	cam_fissa = Vector2(CORSIE[0], 2.0)
	await get_tree().create_timer(0.8).timeout
	await _una_lama(_lame[0])
	cam_fissa = null

## Tazio entra nella schiuma, Iride lo porta fuori.
func salva_tazio() -> void:
	dialogo.nascondi()
	set_process(false)
	var t: Figura = figura("tazio")
	cam_fissa = Vector2(CORSIE[1], 1.8)
	var l := _lame[1]
	var da := Vector2(t.position.x, t.position.z)
	_vola(t, da, Vector2(CORSIE[1] - 0.3, 1.8), 1.0)
	_una_lama(l, 0.3)
	await get_tree().create_timer(0.75).timeout
	Suoni.fx("tira", 0.9)
	_vola(nora, pos, Vector2(CORSIE[1] - 0.5, 2.1), 0.45)
	await get_tree().create_timer(0.45).timeout
	_vola(nora, Vector2(CORSIE[1] - 0.5, 2.1), Vector2(1.2, 2.3), 0.4, 0.5)
	_vola(t, Vector2(CORSIE[1] - 0.3, 1.8), Vector2(2.2, 1.7), 0.42, 0.6)
	await get_tree().create_timer(0.5).timeout
	Suoni.fx("tonfo", 0.9)
	pos = Vector2(1.2, 2.3)
	for i in scia.size():
		scia[i] = pos
	for i in compagni.size():
		if compagni[i] != t:
			_vola(compagni[i], Vector2(compagni[i].position.x, compagni[i].position.z), Vector2(-5.0 + i * 0.5, 0.6 + i * 1.0), 0.6)
	await get_tree().create_timer(1.3).timeout
	set_process(true)
	cam_fissa = Vector2(0.6, 1.8)
	create_tween().tween_callback(func() -> void: cam_fissa = null).set_delay(4.0)

func _vola(f: Figura, da: Vector2, a: Vector2, t: float, salto := 0.0) -> void:
	f.guarda(a - da)
	f.suona("cammina")
	var w := f.create_tween()
	w.tween_method(func(k: float) -> void:
		var q := da.lerp(a, k)
		f.position = Vector3(q.x, suolo(q) + sin(k * PI) * salto, q.y), 0.0, 1.0, t)
	w.tween_callback(f.suona.bind("fermo"))

## La pentola di Marosa aveva un passeggero.
func esce_pepe() -> void:
	dialogo.nascondi()
	_posa_pentola()
	var f := metti("pepe", PENTOLA, "sx")
	f.position.y += 0.2
	Suoni.fx("tocco", 0.6)
	var w := create_tween()
	var da := f.position
	w.tween_method(func(k: float) -> void: f.position = da + Vector3(-0.9 * k, sin(k * PI) * 1.3 - 0.2 * k, 0.5 * k), 0.0, 1.0, 0.7)
	await w.finished
	Suoni.fx("passo")
	compagni.append(f)
