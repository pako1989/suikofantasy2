class_name Luogo
extends Node3D
## Base dei posti da esplorare: camminare, seguire con la camera, parlare, esaminare.

const PASSO := 4.4
var c := Costruttore.new()
var nora: Figura
var compagni: Array[Figura] = []
var scia: Array[Vector2] = []
var pos := Vector2.ZERO
var gente: Dictionary = {}           # id -> {fig, pos}
var punti: Array[Dictionary] = []    # {pos, r, testo, fa: Callable, se: String, alto: float}
var passerelle: Array[Dictionary] = []  # {r: Rect2, y}
var inneschi: Array[Dictionary] = []
var limiti := Rect2(-16, -9, 32, 20)
var cam: Camera3D
var cam_dist := 15.4
var cam_pitch := 12.5
var cam_alza := 2.8
var limiti_cam := Rect2(-9, -4, 18, 12)
var comandi: Comandi
var dialogo: Dialogo
var ui: Control
var testi: Dictionary
var occupato := false
var meta: Variant = null             # per le prove automatiche
var _freccia: Label3D
var _vicino: Dictionary = {}
var _passi := 0.0
var _bloccato := 0.0
var _avviso: PanelContainer
signal mai     # dopo un cambio di scena il resto del copione non prosegue
var salvabile := true
var sfondo := false                   # solo da guardare, dietro a un racconto
var eroe := "nora"                    # chi si muove (negli intermezzi non è Nora)
var cam_su := 0.5                     # quanto la camera segue i dislivelli
var cam_fissa: Variant = null         # inquadratura decisa dalla regia
var con_compagni := true

func quota(_x: float, _z: float) -> float:
	return 0.0

func costruisci() -> void:
	pass

func _ready() -> void:
	if sfondo:
		costruisci()
		c.posa(self)
		set_process(false)
		set_process_unhandled_input(false)
		return
	testi = Testi.tutti()
	ui = Tema.radice(5, self)
	comandi = Comandi.new()
	ui.add_child(comandi)
	comandi.agisci.connect(agisci)
	comandi.apri_menu.connect(menu)
	dialogo = Dialogo.new()
	ui.add_child(dialogo)
	costruisci()
	c.posa(self)
	if Gioco.punto.is_finite():
		pos = Gioco.punto
	nora = metti(eroe, pos)
	for i in compagni.size():
		var q := pos + Vector2(-0.8 * (i + 1), 0.25 - 0.5 * i)
		compagni[i].position = Vector3(q.x, suolo(q), q.y)
	for i in 60:
		scia.append(pos)
	cam = Camera3D.new()
	cam.fov = 35.0
	cam.far = 400.0
	add_child(cam)
	_freccia = Label3D.new()
	_freccia.text = "▼"
	_freccia.font_size = 72
	_freccia.pixel_size = 0.006
	_freccia.outline_size = 18
	_freccia.modulate = Tema.OTTONE
	_freccia.outline_modulate = Tema.INCHIOSTRO
	_freccia.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_freccia.no_depth_test = true
	add_child(_freccia)
	_camera(1.0)
	Gioco.applica_opzioni()
	Gioco.salva()
	if Gioco.dopo != "":
		occupato = true
		_seguito.call_deferred()

## La scena che segue uno scontro o un cambio di luogo. Resta nel salvataggio finché non è finita.
func _seguito() -> void:
	while Gioco.in_cambio:
		await get_tree().process_frame
	var id := Gioco.dopo
	await recita(id)
	if Gioco.dopo == id:
		Gioco.dopo = ""
		Gioco.punto = pos
		Gioco.salva()

## Una scena che parte da sola quando Nora entra nel riquadro.
func innesco(r: Rect2, scena: String, se: String) -> void:
	inneschi.append({"r": r, "scena": scena, "se": se})

func _controlla_inneschi() -> void:
	if occupato or Gioco.in_cambio or Gioco.dopo != "":
		return
	for x in inneschi:
		if x.r.has_point(pos) and Gioco.vale(x.se):
			meta = null
			recita(x.scena)
			return

func ambiente(o: Dictionary) -> void:
	var w := Costruttore.ambiente(self, o)
	w.add_to_group("ambiente")
	(get_node("Sole") as Node).add_to_group("sole")
	var a := CameraAttributesPractical.new()
	a.dof_blur_far_distance = 24.0
	a.dof_blur_far_transition = 16.0
	a.dof_blur_amount = 0.06
	w.camera_attributes = a

func suolo(p: Vector2) -> float:
	for r in passerelle:
		if r.r.has_point(p):
			return r.y
	return quota(p.x, p.y)

func metti(id: String, p: Vector2, verso := "giu", scala := 1.0) -> Figura:
	var f := Figura.crea(id, scala)
	add_child(f)
	f.verso = verso
	f.position = Vector3(p.x, suolo(p), p.y)
	return f

func persona(id: String, p: Vector2, scena: Callable, verso := "giu", verbo := "Parla", se := "", aspetto := "") -> Figura:
	var f := metti(aspetto if aspetto != "" else id, p, verso)
	c.blocca_tondo(p, 0.45)
	gente[id] = {"fig": f, "pos": p, "verso": verso, "ingombro": c.ostacoli[-1]}
	punti.append({"pos": p, "r": 1.9, "testo": verbo, "fa": scena, "chi": id, "alto": 2.35 if id != "tino" else 1.7, "se": se})
	return f

## Un'insegna dipinta: il testo sta su una tavola già messa.
func insegna(t: String, p: Vector3, misura := 34) -> void:
	var l := Label3D.new()
	l.text = t
	l.font_size = misura
	l.pixel_size = 0.006
	l.outline_size = 0
	l.modulate = Tema.INCHIOSTRO
	l.position = p
	add_child(l)

## Chi cammina dietro a Nora.
func seguaci(chi: Array) -> void:
	for id: String in chi:
		compagni.append(metti(id, pos + Vector2(-0.7 - compagni.size() * 0.7, 0.2)))

## Qualcuno che era fermo nel luogo si mette a seguirla.
func unisci_seguace(id: String) -> void:
	compagni.append(gente[id].fig)
	gente.erase(id)
	for x in punti.duplicate():
		if x.get("chi", "") == id:
			punti.erase(x)

func punto(p: Vector2, r: float, testo: String, fa: Callable, se := "", alto := 1.2) -> Dictionary:
	var d := {"pos": p, "r": r, "testo": testo, "fa": fa, "se": se, "alto": alto}
	punti.append(d)
	return d

func libero(p: Vector2) -> bool:
	if not limiti.has_point(p):
		return false
	for o in c.ostacoli:
		var d: Vector2 = p - o.c
		if o.has("r"):
			if d.length() < o.r + 0.22:
				return false
		else:
			d = d.rotated(o.a)
			if absf(d.x) < o.m.x + 0.22 and absf(d.y) < o.m.y + 0.22:
				return false
	for r in passerelle:
		if r.r.has_point(p):
			return true
	return quota(p.x, p.y) > -0.16

func _process(dt: float) -> void:
	dt = minf(dt, 0.05)
	var d := Vector2.ZERO
	comandi.visible = not occupato
	if not occupato and not Gioco.in_cambio:
		d = comandi.direzione + Input.get_vector("sinistra", "destra", "alto", "basso")
		if meta is Vector2:
			var m: Vector2 = meta
			d = (m - pos)
			if d.length() < 0.15:
				meta = null
				d = Vector2.ZERO
			else:
				d = d.normalized()
		d = d.limit_length(1.0)
	_muovi(d, dt)
	_segui(dt)
	_camera(1.0 - exp(-dt * 5.0))
	_cerca()
	_controlla_inneschi()

func _muovi(d: Vector2, dt: float) -> void:
	if d.length() < 0.05:
		nora.suona("fermo")
		return
	var s := d * PASSO * dt
	var prima := pos
	if libero(pos + s):
		pos += s
	else:
		# scivola lungo l'ostacolo
		for a in [0.5, -0.5, 1.0, -1.0, 1.4, -1.4]:
			var q := s.rotated(a) * cos(a * 0.6)
			if libero(pos + q):
				pos += q
				break
	if pos.distance_to(prima) > 0.001:
		nora.guarda(d)
		nora.suona("cammina")
		_bloccato = 0.0
		_passi += pos.distance_to(prima)
		if _passi > 1.15:
			_passi = 0.0
			Suoni.fx("acqua" if quota(pos.x, pos.y) < 0.02 and suolo(pos) < 0.05 else "passo", 1.0, 0.35)
		if scia[0].distance_to(pos) > 0.12:
			scia.push_front(pos)
			scia.resize(60)
	else:
		_bloccato += dt
		nora.suona("fermo")
	var y := suolo(pos)
	nora.position = Vector3(pos.x, lerpf(nora.position.y, y, 1.0 - exp(-dt * 21.0)), pos.y)

func _segui(dt: float) -> void:
	for i in compagni.size():
		var f := compagni[i]
		var m := scia[mini((i + 1) * 9, scia.size() - 1)]
		# da fermi si aprono ai lati di Nora, invece di stare in fila uno sull'altro
		var lato := m + Vector2([-0.75, 0.75, -1.45, 1.45, -2.1, 2.1][i % 6], -0.3 - 0.12 * i)
		if nora.anim != "cammina" and libero(lato):
			m = lato
		var p := Vector2(f.position.x, f.position.z)
		var d := m - p
		if d.length() > 0.12:
			p += d.limit_length(PASSO * 1.05 * dt)
			f.guarda(d)
			f.suona("cammina")
		else:
			f.suona("fermo")
		f.position = Vector3(p.x, lerpf(f.position.y, suolo(p), 1.0 - exp(-dt * 21.0)), p.y)

func _camera(k: float) -> void:
	var m := (cam_fissa if cam_fissa is Vector2 else pos).clamp(limiti_cam.position, limiti_cam.end) as Vector2
	var t := Vector3(m.x, suolo(pos) * cam_su + cam_alza, m.y)
	if cam_fissa is Vector2:
		k *= 0.45
	var a := deg_to_rad(cam_pitch)
	var v := t + Vector3(0, sin(a), cos(a)) * cam_dist
	cam.position = cam.position.lerp(v, k)
	cam.rotation = Vector3(-a, 0, 0)

func _cerca() -> void:
	_vicino = {}
	var v := 99.0
	for p in punti:
		if p.get("se", "") != "" and not Gioco.vale(p.se):
			continue
		var d := pos.distance_to(p.pos)
		if d < p.r and d < v:
			v = d
			_vicino = p
	var c_e := not _vicino.is_empty() and not occupato
	comandi.azione.visible = c_e
	_freccia.visible = c_e
	if c_e:
		comandi.azione.text = _vicino.testo
		_freccia.position = Vector3(_vicino.pos.x, suolo(_vicino.pos) + _vicino.alto + sin(Time.get_ticks_msec() * 0.005) * 0.08, _vicino.pos.y)

func _unhandled_input(e: InputEvent) -> void:
	if occupato:
		return
	if e.is_action_pressed("conferma"):
		agisci()
	elif e.is_action_pressed("menu"):
		menu()

func agisci() -> void:
	if occupato or _vicino.is_empty() or Gioco.in_cambio:
		return
	var p := _vicino
	occupato = true
	Suoni.fx("tocco")
	if p.has("chi") and gente.has(p.chi):
		var g: Dictionary = gente[p.chi]
		g.fig.guarda(pos - g.pos)
		nora.guarda(g.pos - pos)
	await p.fa.call()
	if p.has("chi") and gente.has(p.chi):
		gente[p.chi].fig.verso = gente[p.chi].verso
	occupato = false

func menu() -> void:
	if occupato or Gioco.in_cambio:
		return
	Gioco.punto = pos
	var m := MenuGioco.new(true)
	ui.add_child(m)

func _notification(cosa: int) -> void:
	if cosa == NOTIFICATION_WM_GO_BACK_REQUEST and nora and not get_tree().paused:
		menu()

# --- dialoghi ------------------------------------------------------------------

## Righe: {c,t} parla · {se} salta la riga se falso · {segna} · {debito,id} · {fatto:id} · {scelta:[{t,vai,se}]} · {fai:metodo argomenti} · {vai:scena}
func recita(id: String) -> void:
	occupato = true
	dialogo.apri()
	await _righe(id)
	dialogo.chiudi()
	occupato = false

func _righe(id: String) -> void:
	for r: Dictionary in testi[id]:
		if r.has("se") and not Gioco.vale(r.se):
			continue
		if r.has("t") and r.has("c"):
			await dialogo.riga(r.c, r.t, r.get("u", ""))
			await dialogo.toccato
		if r.has("segna"):
			Gioco.segna(r.segna)
		if r.has("debito"):
			if not Gioco.debiti.any(func(x: Dictionary) -> bool: return x.id == r.id):
				Gioco.debiti.append({"id": r.id, "t": r.debito})
				avviso("Un nodo nuovo sulla corda" if Gioco.storia != "" else "Scritto nel quaderno")
		if r.has("fatto"):
			for x: Dictionary in Gioco.debiti:
				if x.id == r.fatto:
					x.fatto = true
		if r.has("brodi"):
			Gioco.brodi += int(r.brodi)
			avviso("Hai ricevuto: %s ×%d" % [Gioco.cibo(), int(r.brodi)])
			Suoni.fx("premio")
		if r.has("fai"):
			var f: PackedStringArray = r.fai.split(" ", false)
			await callv(f[0], Array(f.slice(1)))
		if r.has("regia"):
			await _regia(r.regia[0], r.regia[1])
		if r.has("scelta"):
			var v: Array = r.scelta.filter(func(x: Dictionary) -> bool: return not x.has("se") or Gioco.vale(x.se))
			if v.is_empty():
				continue
			var i: int = await dialogo.scegli(v.map(func(x: Dictionary) -> String: return x.t))
			if v[i].has("vai"):
				await _righe(v[i].vai)
				return
		if r.has("vai"):
			await _righe(r.vai)
			return

## Comandi di regia dei testi: movimenti, camera, suoni, cambi di scena.
func _regia(cosa: String, resto: String) -> void:
	var p := resto.split(" ", false)
	match cosa:
		"pausa":
			dialogo.nascondi()
			await get_tree().create_timer(float(resto)).timeout
		"suono": Suoni.fx(p[0], float(p[1]) if p.size() > 1 else 1.0)
		"musica": Suoni.musica(resto)
		"camera": cam_fissa = Vector2(float(p[0]), float(p[1])) if p.size() > 1 else null
		"guarda":
			var f := figura(p[0])
			if f:
				f.verso = p[1]
		"anim":
			var f := figura(p[0])
			if f:
				f.suona(p[1])
		"muovi":
			dialogo.nascondi()
			await cammina(p[0], Vector2(float(p[1]), float(p[2])))
		"via":
			if gente.has(resto):
				gente[resto].fig.visible = false
				gente[resto].ingombro.c = Vector2.INF
		"luce_elmo":
			Suoni.fx("tonfo", 1.6, 0.5)
			if gente.has("berto"):
				gente.berto.fig.cambia("berto")
		"buio": await Gioco.velo(float(p[0]), float(p[1]))
		"scossa":
			var w := create_tween()
			var forza := float(resto) * float([0.0, 0.4, 1.0][int(Gioco.opzioni.scossa)])
			w.tween_method(func(t: float) -> void: cam.h_offset = sin(t * 60.0) * 0.18 * forza * (1.0 - t), 0.0, 1.0, 0.8)
		"perla":
			Gioco.perle.append(resto)
			Suoni.fx("premio")
			avviso("Hai trovato: %s (%s)" % [Gioco.PERLE[resto].nome, Gioco.PERLE[resto].testo])
		"lettera":
			if resto not in Gioco.lettere:
				Gioco.lettere.append(resto)
				Gioco.segna("lettera_" + resto)
				Suoni.fx("pagina")
				avviso("Una pagina per il Diario")
			var v := Diario.lettera(resto)
			await dialogo.riga("", v.testo)
			await dialogo.toccato
		"unisce": Gioco.unisci(resto)
		"lascia": Gioco.lascia(resto)
		"avviso": avviso(resto)
		"luogo":
			dialogo.chiudi()
			Gioco.dopo = ""
			Gioco.vai(p[0], Vector2(float(p[1]), float(p[2])) if p.size() > 2 else Vector2.INF)
			await mai
		"scontro":
			dialogo.chiudi()
			Gioco.scontro = resto
			Gioco.punto = pos
			Gioco.dopo = ""
			Gioco.salva()
			Gioco.vai("battaglia")
			await mai
		_: push_error("regia sconosciuta: " + cosa)

func figura(id: String) -> Figura:
	if id == eroe:
		return nora
	if gente.has(id):
		return gente[id].fig
	for f in compagni:
		if f.id == id:
			return f
	return null

## Le lettere non trovate per strada le raccoglie il pellicano: nessuna si perde.
const DA_TROVARE := ["conta_sale", "strada", "lampada", "tegola", "restituita", "compito"]

func mancano(fino := DA_TROVARE.size()) -> bool:
	return DA_TROVARE.slice(0, fino).any(func(x: String) -> bool: return x not in Gioco.lettere)

func pagine_perse(fino := DA_TROVARE.size()) -> void:
	for x: String in DA_TROVARE.slice(0, fino):
		if x not in Gioco.lettere:
			await _regia("lettera", x)

## Chi dorme: tre zeta che salgono piano.
func dorme(f: Figura, y := 2.2) -> void:
	for i in 3:
		var z := Label3D.new()
		z.text = "z"
		z.font_size = 44 + i * 16
		z.pixel_size = 0.006
		z.outline_size = 10
		z.modulate = Color("cfd8ff")
		z.outline_modulate = Tema.INCHIOSTRO
		z.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		f.add_child(z)
		var w := z.create_tween().set_loops()
		var x := 0.2 + i * 0.2
		w.tween_method(func(t: float) -> void:
			z.position = Vector3(x + sin(t * 6.0) * 0.06, y + i * 0.22 + t * 0.25, 0.1)
			z.modulate.a = sin(t * PI), 0.0, 1.0, 2.2 + randf()).set_delay(i * 0.3)

## Un personaggio va in un punto da solo, durante una scena.
func cammina(id: String, a: Vector2, v := 2.6) -> void:
	var f := figura(id)
	if f == null:
		return
	var da := Vector2(f.position.x, f.position.z)
	f.guarda(a - da)
	f.suona("cammina")
	var w := create_tween()
	w.tween_method(func(q: Vector2) -> void: f.position = Vector3(q.x, suolo(q), q.y), da, a, da.distance_to(a) / v)
	await w.finished
	f.suona("fermo")
	if gente.has(id):
		gente[id].pos = a
		gente[id].ingombro.c = a
		for x in punti:
			if x.get("chi", "") == id:
				x.pos = a
	elif f == nora:
		pos = a

func avviso(t: String) -> void:
	if is_instance_valid(_avviso):
		_avviso.queue_free()
	_avviso = PanelContainer.new()
	_avviso.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_avviso.add_child(Tema.etichetta(t, 28, Tema.OTTONE, true))
	ui.add_child(_avviso)
	_avviso.reset_size()
	_avviso.position = Vector2((ui.size.x - _avviso.size.x) * 0.5, 24)
	var a := _avviso
	var w := a.create_tween()
	a.modulate.a = 0.0
	w.tween_property(a, "modulate:a", 1.0, 0.25)
	w.tween_interval(2.2)
	w.tween_property(a, "modulate:a", 0.0, 0.5)
	w.tween_callback(a.queue_free)

func cartello(t: String, sotto: String) -> void:
	if sfondo:
		return
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_theme_constant_override("separation", -4)
	var a := Tema.titolo(t, 66)
	var b := Tema.etichetta(sotto, 30, Tema.CARTA)
	b.add_theme_color_override("font_outline_color", Tema.INCHIOSTRO)
	b.add_theme_constant_override("outline_size", 8)
	v.add_child(a)
	v.add_child(b)
	v.position = Vector2(70, 70)
	v.modulate.a = 0.0
	ui.add_child(v)
	var w := v.create_tween()
	w.tween_interval(0.5)
	w.tween_property(v, "modulate:a", 1.0, 0.8)
	w.tween_interval(3.0)
	w.tween_property(v, "modulate:a", 0.0, 1.0)
	w.tween_callback(v.queue_free)

## Una persona cambia posto di colpo, mentre lo schermo è nero.
func _sposta(id: String, p: Vector2, verso: String) -> void:
	var g: Dictionary = gente[id]
	g.pos = p
	g.ingombro.c = p
	g.fig.position = Vector3(p.x, suolo(p), p.y)
	g.fig.verso = verso
	for x in punti:
		if x.get("chi", "") == id:
			x.pos = p
