extends Node
## Partita intera fatta da sola, con tocchi veri sullo schermo:
## godot --headless --path . --fixed-fps 30 res://test/giro.tscn [-- foto=/tmp/giro battaglia]
## Esce con 1 se qualcosa si blocca.

var foto := ""
var solo_battaglia := false
var _k := 0
var errori := 0
var albero: SceneTree

func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("foto="):
			foto = a.substr(5)
		if a == "battaglia":
			solo_battaglia = true
	albero = get_tree()
	if foto != "":
		RenderingServer.render_loop_enabled = false
	_sposta.call_deferred()

func _sposta() -> void:
	get_parent().remove_child(self)
	albero.root.add_child(self)
	Gioco.opzioni.testo = 2
	Gioco.opzioni.qualita = 2
	get_tree().create_timer(1500.0).timeout.connect(func() -> void: muori("tempo scaduto"))
	if solo_battaglia:
		Gioco.brodi = 3
		Gioco.vai("battaglia")
		await scena("Battaglia")
		await battaglia()
		await scena("SantaChiglia")
	else:
		await tutto()
	print("GIRO FINITO, errori: ", errori, ", tempo di gioco ", int(Gioco.secondi), " s")
	albero.quit(1 if errori else 0)

func muori(t: String) -> void:
	printerr("GIRO FALLITO: ", t)
	albero.quit(1)

func e(ok: bool, che: String) -> void:
	print("  ok  " if ok else "  NO  ", che)
	if not ok:
		errori += 1

func fermi(n: int) -> void:
	for i in n:
		await albero.process_frame

func scatta(nome: String) -> void:
	if foto == "":
		return
	RenderingServer.render_loop_enabled = true
	await albero.process_frame
	await RenderingServer.frame_post_draw
	_k += 1
	albero.root.get_texture().get_image().save_png("%s_%02d_%s.png" % [foto, _k, nome.replace(" ", "-")])
	RenderingServer.render_loop_enabled = false

func scena(nome: String) -> void:
	for i in 900:
		await albero.process_frame
		if albero.current_scene and albero.current_scene.name == nome and not Gioco.in_cambio:
			await fermi(12)
			return
	muori("la scena %s non arriva (ora %s, cambio %s, segni %s)" % [nome, albero.current_scene, Gioco.in_cambio, Gioco.segni.keys()])
	await fermi(5)

func tocca(p: Vector2) -> void:
	var fin := albero.root.get_final_transform()
	for giu in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = giu
		ev.position = fin * p
		ev.global_position = ev.position
		albero.root.push_input(ev)
		await fermi(2)

func bottone(b: Control) -> void:
	await tocca(b.get_global_rect().get_center())

func trova(padre: Node, testo: String) -> Button:
	for n in padre.find_children("*", "Button", true, false):
		if n.text == testo and n.is_visible_in_tree():
			return n
	return null

# --- esplorazione --------------------------------------------------------------

func strada(l: Luogo, a: Vector2) -> Array[Vector2]:
	var q := 0.35
	var k := func(p: Vector2) -> Vector2i: return Vector2i((p / q).round())
	var da: Vector2i = k.call(l.pos)
	var prec := {da: da}
	var coda: Array[Vector2i] = [da]
	var i := 0
	while i < coda.size():
		var c := coda[i]
		i += 1
		if Vector2(c).distance_to(a / q) < 1.0:
			var via: Array[Vector2] = []
			while c != da:
				via.push_front(Vector2(c) * q)
				c = prec[c]
			return via
		for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var n := c + d
			if not prec.has(n) and l.libero(Vector2(n) * q) and l.libero((Vector2(n) + Vector2(c)) * 0.5 * q):
				prec[n] = c
				coda.append(n)
	return []

func cammina(a: Vector2) -> bool:
	var l: Luogo = albero.current_scene
	var via := strada(l, a)
	if via.is_empty() and l.pos.distance_to(a) > 0.6:
		return false
	for p in via:
		l.meta = p
		for i in 90:
			await albero.process_frame
			if l.meta == null:
				break
		if l.meta != null:
			l.meta = null
			printerr("  fermo a ", l.pos, " verso ", p)
			return false
	return true

## Va vicino a un punto d'interazione e preme il pulsante. scelte = testi da scegliere quando compaiono.
func parla(vicino: Vector2, scelte: Array = [], che := "") -> void:
	var l: Luogo = albero.current_scene
	var fatto := false
	for g in 16:
		var p := vicino + Vector2.from_angle(PI / 2 + g * TAU / 16) * 1.25
		var altri := l.punti.any(func(x: Dictionary) -> bool: return x.pos.distance_to(vicino) > 0.1 and x.pos.distance_to(p) < 1.25 + 0.5 and (x.get("se", "") == "" or Gioco.vale(x.se)))
		if not altri and l.libero(p) and await cammina(p):
			fatto = true
			break
	e(fatto, "raggiunto: " + che)
	await fermi(3)
	e(l.comandi.azione.visible and l._vicino.get("pos", Vector2.INF).distance_to(vicino) < 0.1, "pulsante per " + che)
	await scatta(che)
	await bottone(l.comandi.azione)
	await dialoghi(scelte)

func dialoghi(scelte: Array = []) -> void:
	var l := albero.current_scene
	for i in 600:
		await albero.process_frame
		if not is_instance_valid(l) or albero.current_scene != l or Gioco.in_cambio:
			return
		if l is Luogo and not l.occupato and i > 5:
			return
		var d: Dialogo = l.dialogo
		if not d.aperto:
			continue
		if d._scelte.get_child_count() > 0:
			var preso := false
			for b: Button in d._scelte.get_children():
				if b.text in scelte:
					await scatta("scelta")
					await bottone(b)
					preso = true
					break
			if not preso:
				await bottone(d._scelte.get_child(d._scelte.get_child_count() - 1))
		else:
			await tocca(Vector2(700, 640))
	muori("dialogo senza fine")

func tutto() -> void:
	Gioco.vai("titolo")
	await scena("Titolo")
	await fermi(20)
	await scatta("titolo")
	Gioco.nuova()
	await scena("SantaChiglia")
	var l: Luogo = albero.current_scene
	await fermi(20)
	await scatta("arrivo")
	await parla(Vector2(-6.6, 3.9), [], "cappellino")
	e(Gioco.vale("cappellino"), "cappellino raccolto")
	await parla(Vector2(3.0, -2.1), ["È di Tino?"], "orso senza indizi")
	e(not Gioco.vale("reso"), "senza indizi non si indovina")
	await parla(Vector2(-5.4, 5.6), [], "tino")
	await parla(Vector2(-9.6, 1.0), [], "zita")
	await parla(Vector2(7.4, 4.5), [], "mirta")
	await parla(Vector2(-6.6, 6.7), [], "baccala")
	await parla(Vector2(3.0, -2.1), ["L'hai fatto tu. Ti ho scoperto."], "orso")
	e(Gioco.vale("reso") and Gioco.brodi == 3, "cappellino reso, tre brodi")
	# menu: quaderno, salva, riprendi
	await bottone(trova(l.ui, "Menu"))
	await fermi(4)
	await scatta("quaderno")
	await bottone(trova(l.ui, "Opzioni"))
	await fermi(4)
	await scatta("opzioni")
	await bottone(trova(l.ui, "Salva"))
	await fermi(3)
	await bottone(trova(l.ui, "Riprendi"))
	e(not albero.paused, "la pausa finisce")
	e(Gioco.salvataggio().get("brodi", 0) == 3, "salvataggio scritto")
	await parla(Vector2(14.6, 5.6), [], "ulisse")
	await parla(Vector2(14.2, 3.7), ["Andiamo."], "lina")
	await scena("Fondale")
	await fermi(80)
	await dialoghi()
	l = albero.current_scene
	e(strada(l, Vector2(8, 1.5)).is_empty(), "senza ponte non si passa")
	await parla(Vector2(-13.5, -2.6), [], "nome sullo scafo")
	e(await cammina(Vector2(-0.9, 1.4)), "davanti alla pozza")
	await scatta("pozza")
	await bottone(l.comandi.azione)
	await dialoghi()
	e(Gioco.vale("ponte"), "zattera tirata")
	await parla(Vector2(15.0, -4.0), [], "cassetta")
	e(Gioco.brodi == 4, "brodo nella cassetta")
	e(await cammina(Vector2(32.0, 1.6)), "arrivati alla boa")
	await scatta("boa")
	await bottone(l.comandi.azione)
	await dialoghi()
	await scena("Battaglia")
	await battaglia()
	await scena("SantaChiglia")
	await fermi(30)
	await scatta("notte")
	await parla(Vector2(-9.6, 1.0), [], "zita la sera")
	await parla(Vector2(2.4, 2.4), ["Andiamo a dormire. Domani ci pensiamo."], "lina la sera")
	await scena("Fine")
	await fermi(20)
	await scatta("fine")

# --- battaglia -----------------------------------------------------------------

func battaglia() -> void:
	var b: Node = albero.current_scene
	var turni := 0
	var attese := 0
	while is_instance_valid(b) and b.s.esito == "":
		await albero.process_frame
		attese += 1
		if attese > 4000:
			muori("battaglia bloccata")
			return
		if not b.in_attesa:
			continue
		attese = 0
		turni += 1
		await fermi(4)
		var u: Dictionary = b.chi
		var m: Dictionary = Pilota.scegli(b.s, u)
		if m.c != u.c:
			if turni in [2, 5]:
				await scatta("scelta della casella")
			await tocca(b.cam.unproject_position(b.centro(m.c) + Vector3(0, maxf(0.0, b.livello - b.centro(m.c).y), 0)))
			for i in 200:
				if b.in_attesa and u.mosso:
					break
				await albero.process_frame
			if u.c != m.c:
				e(false, "la casella toccata %s non è quella giusta %s" % [u.c, m.c])
				b.s.annulla_mossa(u)
				b.s.muovi(u, m.c)
				b.fig[u.i].position = b.centro(u.c)
				b._deseleziona()
			await fermi(12)
		if m.ab == "":
			await bottone(trova(b.azioni, "Passa"))
			continue
		await bottone(b.azioni.get_node(m.ab))
		await fermi(2)
		if b.mira != m.b:
			await tocca(b.cam.unproject_position(b.centro(m.b) + Vector3(0, 0.05, 0)))
			await fermi(2)
			if b.mira != m.b:
				var t: Dictionary = b.s.chi_in(m.b)
				if not t.is_empty():
					await tocca(b.cam.unproject_position(b.fig[t.i].position + Vector3(0, 0.8, 0)))
					await fermi(2)
			var a: Dictionary = b.s.chi_in(m.b)
			if b.mira.x < 0 or (not a.is_empty() and b.mira not in b.s.caselle(a)):
				e(false, "bersaglio %s non preso col dito (%s)" % [m.b, b.mira])
				b.punta(m.b)
		await fermi(4)
		if turni % 6 == 1 or turni == 3:
			await scatta("anteprima")
		await bottone(b.conferma_b)
		await fermi(2)
		if b.in_attesa and b.chi == u and b.sel != "":
			e(false, "il pulsante Conferma non risponde")
			b.conferma()
		if turni % 6 == 3:
			await fermi(16)
			await scatta("azione")
	print("  battaglia: ", b.s.esito, " dopo ", turni, " turni degli eroi")
	e(b.s.esito == "vinta", "battaglia vinta")
	await fermi(60)
	await scatta("vittoria")
	for i in 2000:
		await albero.process_frame
		if Gioco.in_cambio or not is_instance_valid(b):
			return
		if b.dialogo.aperto:
			await tocca(Vector2(700, 640))
