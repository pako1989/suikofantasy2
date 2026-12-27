extends Node
## Partita intera fatta da sola, con tocchi veri sullo schermo:
## godot --headless --path . --fixed-fps 30 res://test/giro.tscn [-- foto=/tmp/giro battaglia cap2 relitto cap3 cap4 cap5 scelta=0..2 iride]
## iride gioca la storia a parte dal titolo. cap2 comincia dalla fine del capitolo 1; scelta dice che cosa rispondere alla ronda.
## Esce con 1 se qualcosa si blocca.

var foto := ""
var solo_battaglia := false
var da_cap2 := false
var da_relitto := false
var da_cap3 := false
var da_cap4 := false
var da_cap5 := false
var scelta := 0
var da_chiocciola := false
var da_isola := false
var da_iride := false
var _k := 0
var errori := 0
var albero: SceneTree

func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("foto="):
			foto = a.substr(5)
		if a == "isola":
			da_isola = true
		if a == "chiocciola":
			da_chiocciola = true
		if a == "iride":
			da_iride = true
		if a == "relitto":
			da_relitto = true
		if a == "cap5":
			da_cap5 = true
		if a == "cap4":
			da_cap4 = true
		if a == "cap3":
			da_cap3 = true
		if a == "cap2":
			da_cap2 = true
		if a.begins_with("scelta="):
			scelta = int(a.substr(7))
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
	get_tree().create_timer(6000.0).timeout.connect(func() -> void: muori("tempo scaduto"))
	if solo_battaglia:
		Gioco.brodi = 3
		Gioco.scontro = "campana"
		Gioco.vai("battaglia")
		await scena("Battaglia")
		await battaglia()
		await scena("SantaChiglia")
	elif da_isola:
		for x: String in ["arrivo", "reso", "campana", "strada_affiora", "c2", "via_vista", "via1", "iride_vista", "iride", "braccia", "braccia_vista", "marosa", "corda", "passaggio"]:
			Gioco.segna(x)
		Gioco.gruppo = ["nora", "lina", "ulisse", "rocco", "sandro", "iride"]
		Gioco.squadra = ["nora", "lina", "ulisse", "rocco"]
		Gioco.prove = 5
		Gioco.brodi = 2
		Gioco.vai("bracciamare")
		await arriva("Bracciamare")
		await _isola()
		await parla(Vector2(13.0, 0.9), ["Ho l'atto di proprietà. È di Isola Piccola."], "dragan e l'atto")
		await arriva("Bracciamare")
		e(Gioco.vale("gratis nave_presa dr_isola"), "la nave torna di chi la fa navigare")
	elif da_chiocciola:
		for x: String in ["arrivo", "reso", "campana", "dormito", "notte_fine", "secca_vista", "lanterna_vista", "sandro_visto"]:
			Gioco.segna(x)
		Gioco.gruppo = ["nora", "lina", "ulisse", "rocco"]
		Gioco.squadra = ["nora", "lina", "ulisse", "rocco"]
		Gioco.prove = 3
		Gioco.brodi = 2
		Gioco.vai("lanterna")
		await arriva("Lanterna")
		await _chiocciola()
	elif da_iride:
		await iride()
	elif da_cap5:
		for x: String in ["arrivo", "reso", "campana", "dormito", "notte_fine", "nave_fine", "tecla", "cena", "cap1", "c2", "cap2", "bordo_visto", "lettera_compito", "c3", "c3_verita", "p_mattina", "lista_fatta", "c3_notte", "c3_ritorno", "cap3", "iride", "rocco", "sandro", "cala", "c4", "cap4", "casa_piatti"] + ([["sandro_dentro", "prova_resi", "prova_olio", "arc_olio", "arc_prima", "sedia3"], ["sandro_dentro", "prova_resi"], ["sandro_fuori"]][scelta] as Array):
			Gioco.segna(x)
		Gioco.gruppo = ["nora", "lina", "ulisse", "rocco", "iride", "cala"] + (["sandro"] if scelta < 2 else [])
		Gioco.squadra = ["nora", "lina", "rocco", "iride"]
		for i in 16:
			Gioco.lettere.append(["conta_sale", "strada", "lampada", "tegola", "restituita", "compito", "elio_1", "elio_2", "elio_3", "x1", "x2", "x3", "x4", "x5", "x6", "x7"][i])
		Gioco.debiti = [{"id": "cena", "t": "x"}]
		Gioco.prove = 21
		Gioco.brodi = 4
		Gioco.vai("fine")
		await scena("Fine")
		await capitolo5()
	elif da_cap4:
		for x: String in ["arrivo", "reso", "campana", "dormito", "notte_fine", "nave_fine", "tecla", "cena", "cap1", "c2", "cap2", "bordo_visto", "lettera_compito", "c3", "c3_verita", "p_mattina", "lista_fatta", "c3_notte", "c3_ritorno", "cap3", "iride", "rocco", "sandro", "cala"]:
			Gioco.segna(x)
		Gioco.gruppo = ["nora", "lina", "ulisse", "rocco", "sandro", "iride", "cala"]
		Gioco.squadra = ["nora", "lina", "rocco", "iride"]
		for i in 13:
			Gioco.lettere.append(["conta_sale", "strada", "lampada", "tegola", "restituita", "compito", "elio_1", "elio_2", "elio_3", "x1", "x2", "x3", "x4"][i])
		Gioco.prove = 16
		Gioco.brodi = 4
		Gioco.vai("fine")
		await scena("Fine")
		await capitolo4()
		await capitolo5()
	elif da_cap3:
		for x: String in ["arrivo", "reso", "campana", "dormito", "notte_fine", "nave_fine", "tecla", "cena", "cap1", "c2", "cap2", "bordo_visto", "lettera_compito"]:
			Gioco.segna(x)
		Gioco.gruppo = ["nora", "lina", "ulisse", "rocco", "sandro", "iride"]
		Gioco.squadra = ["nora", "lina", "rocco", "iride"]
		Gioco.lettere = ["conta_sale", "strada", "lampada", "tegola", "restituita", "compito", "elio_1", "elio_2", "elio_3"]
		Gioco.prove = 10
		Gioco.brodi = 4
		Gioco.vai("fine")
		await scena("Fine")
		await capitolo3()
		await capitolo4()
		await capitolo5()
	elif da_cap2 or da_relitto:
		for x: String in ["arrivo", "reso", "campana", "dormito", "notte_fine", "nave_fine", "tecla", "cena", "cap1", "promessa_mirta", "lettera_strada", "rocco", "sandro", "ada", "oreste"]:
			Gioco.segna(x)
		Gioco.gruppo = ["nora", "lina", "ulisse", "rocco", "sandro"]
		Gioco.squadra = ["nora", "lina", "ulisse", "rocco"]
		Gioco.lettere = ["conta_sale", "strada", "lampada"]
		Gioco.prove = 5
		Gioco.brodi = 3
		if da_relitto:   # la parte che cambia con la scelta
			for x: String in ["c2", "iride", "braccia_vista", "nave_presa", "segni", "br_dorme", "nave2_fine", "lettera_tegola"]:
				Gioco.segna(x)
			Gioco.gruppo.append("iride")
			Gioco.lettere.append("tegola")
			Gioco.prove = 7
			Gioco.vai("relitto")
			await relitto()
		else:
			Gioco.vai("fine")
			await scena("Fine")
			await capitolo2()
		await capitolo3()
		await capitolo4()
		await capitolo5()
	else:
		await tutto()
		await capitolo2()
		await capitolo3()
		await capitolo4()
		await capitolo5()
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
		if n.text.trim_suffix("  •") == testo and n.is_visible_in_tree():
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
	for g in 32:   # prima i posti ben lontani dagli altri, poi, fra due vicini, quelli appena più comodi
		var p := vicino + Vector2.from_angle(PI / 2 + g * TAU / 16) * 1.25
		var altri := l.punti.any(func(x: Dictionary) -> bool: return x.pos.distance_to(vicino) > 0.1 and x.pos.distance_to(p) < (1.75 if g < 16 else 1.4) and (x.get("se", "") == "" or Gioco.vale(x.se)))
		if not altri and l.libero(p) and await cammina(p):
			fatto = true
			break
	e(fatto, "raggiunto: " + che)
	await fermi(3)
	e(l.comandi.azione.visible and l._vicino.get("pos", Vector2.INF).distance_to(vicino) < 0.1, "pulsante per %s (%s, %s, %s)" % [che, l.pos, l._vicino.get("testo", "niente"), l.occupato])
	await scatta(che)
	await bottone(l.comandi.azione)
	await dialoghi(scelte)

func dialoghi(scelte: Array = []) -> void:
	var l := albero.current_scene
	for i in 6000:
		await albero.process_frame
		if not is_instance_valid(l) or albero.current_scene != l or Gioco.in_cambio:
			return
		if l is Luogo and not l.occupato and i > 5:
			return
		if l is Luogo and await _mossa_duello(l):
			continue
		var d: Dialogo = l.dialogo
		if not d.aperto:
			continue
		if d._scelte.get_child_count() > 0:
			var preso := false
			for b: Button in d._scelte.get_children():
				if b.text in scelte:
					scelte.erase(b.text)   # una domanda che ritorna: si passa alla voce dopo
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
	Gioco.introduzione("titolo")
	await scena("Introduzione")
	await fermi(10)
	await bottone(trova(albero.current_scene.ui, "Salta"))
	await scena("Titolo")
	Gioco.nuova()
	await scena("Introduzione")
	for i in 900:
		if not albero.current_scene or albero.current_scene.name != "Introduzione":
			break
		await tocca(Vector2(700, 640))
	await scena("SantaChiglia")
	var l: Luogo = albero.current_scene
	await fermi(20)
	await scatta("arrivo")
	await dialoghi()
	e(Gioco.vale("apertura"), "Tino racconta la torre")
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
	# menu: la carta, la mappa del villaggio, un racconto rivisto, e si torna dov'eravamo
	var dove := l.pos
	await bottone(trova(l.ui, "Menu"))
	await fermi(4)
	await bottone(trova(l.ui, "Diario"))
	await fermi(4)
	await bottone(trova(l.ui, "Mappe"))
	await fermi(4)
	await scatta("carta")
	await tocca((l.ui.find_children("*", "CartaMare", true, false)[0].get_child(0) as Button).get_global_rect().get_center())
	await fermi(4)
	e(trova(l.ui, "Carta") != null, "si apre la mappa del villaggio")
	await scatta("mappa")
	await bottone(trova(l.ui, "Rileggi"))
	await fermi(4)
	await bottone(trova(l.ui, "La storia fin qui"))
	await scena("Introduzione")
	await bottone(trova(albero.current_scene.ui, "Salta"))
	await scena("SantaChiglia")
	l = albero.current_scene
	e(l.pos.distance_to(dove) < 0.1 and Gioco.vale("reso"), "dopo il racconto si riprende da dove si era")
	await fermi(20)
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
	await parla(Vector2(-15.0, 3.4), [], "pina e le vongole")
	await parla(Vector2(-18.3, -2.3), [["«Quasi».", "«Domani».", "«Pina»."][scelta]], "il nome della barca")
	e(Gioco.nome_barca() == ["Quasi", "Domani", "Pina"][scelta], "la barca ha il suo nome")
	await parla(Vector2(-18.3, -2.3), [], "la vernice si asciuga")
	await parla(Vector2(-13.5, -2.6), [], "nome sullo scafo")
	e(await cammina(Vector2(-0.9, 1.4)), "davanti alla pozza")
	await scatta("pozza")
	await bottone(l.comandi.azione)
	await dialoghi()
	e(Gioco.vale("ponte"), "zattera tirata")
	await parla(Vector2(7.0, -4.3), [], "la polena")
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
	await parla(Vector2(3.0, 7.6), [], "beppe la sera")
	await parla(Vector2(5.9, 7.5), [], "la barca nella pozza")
	await parla(Vector2(-9.6, 1.0), [], "zita la sera")
	await parla(Vector2(2.4, 2.4), ["Andiamo a dormire. Domani ci pensiamo."], "lina la sera")
	await capitolo1()

## Aspetta il luogo e ascolta la scena d'arrivo.
func arriva(nome: String, scelte: Array = []) -> void:
	await scena(nome)
	await fermi(6)
	await scatta(nome)
	await dialoghi(scelte)

## Cammina finché non parte una scena da sola.
func avanza(a: Vector2, che: String, scelte: Array = []) -> void:
	var l: Luogo = albero.current_scene
	for p in strada(l, a):
		l.meta = p
		for i in 90:
			await albero.process_frame
			if not is_instance_valid(l) or Gioco.in_cambio or l.occupato or l.meta == null:
				break
		if not is_instance_valid(l) or Gioco.in_cambio or l.occupato:
			break
	e(not is_instance_valid(l) or l.occupato or Gioco.in_cambio, "parte da sola: " + che)
	if is_instance_valid(l):
		await dialoghi(scelte)

func scontro(nome: String, dove: String, scelte: Array = []) -> void:
	await scena("Battaglia")
	e(Gioco.scontro == nome, "scontro " + nome)
	await battaglia()
	await arriva(dove, scelte)

func capitolo1() -> void:
	await arriva("SantaChiglia")
	var l: Luogo = albero.current_scene
	await parla(Vector2(-3.0, 3.6), [], "ulisse di notte")
	await parla(Vector2(1.0, -1.9), [], "orso di notte")
	await parla(Vector2(-9.6, 1.0), [], "zita di notte")
	await parla(Vector2(-4.6, -2.0), [], "soldato")
	await parla(Vector2(3.6, 1.4), [], "lina di notte")
	await parla(Vector2(8.4, 4.0), [], "mirta di notte")
	await arriva("SantaChiglia")
	await parla(Vector2(3.0, -2.1), [], "orso al mattino")
	await parla(Vector2(-3.4, 4.6), [], "tino al mattino")
	await parla(Vector2(7.4, 4.5), ["Lo cerchiamo. Te lo prometto."], "mirta al mattino")
	await parla(Vector2(14.6, 2.3), [], "orologio")
	await parla(Vector2(-9.6, 1.0), [], "zita al mattino")
	e(Gioco.perle == ["corallo"], "prima perla")
	await parla(Vector2(12.8, 4.9), ["Partiamo."], "lina al mattino")
	await arriva("Secca")
	await avanza(Vector2(-17.6, 2.4), "la spiegazione delle perle")
	await corde()
	await parla(Vector2(-15.0, -1.6), [], "palo")
	await parla(Vector2(-17.6, 5.8), [], "prima lettera")
	await avanza(Vector2(-8.8, 2.2), "primo scontro")
	await scena("Battaglia")
	await albero.current_scene._persa()
	await arriva("Secca")
	l = albero.current_scene
	e(not l.occupato and l.libero(l.pos), "dopo una sconfitta si riparte liberi")
	await avanza(Vector2(-8.8, 2.2), "di nuovo il primo scontro")
	await scontro("secca1", "Secca")
	await parla(Vector2(-3.4, 5.4), [], "nassa")
	await parla(Vector2(-0.6, -2.2), [["Undici soldi. Te li devo, li scrivo nel quaderno.", "Niente luce, niente pedaggio.", "E se ne accendessimo uno?"][scelta]], "bice al casello")
	e(Gioco.vale("cs_fatto") and Gioco.vale(["cs_debito", "cs_no", "cs_lume"][scelta]), "il pedaggio è deciso")
	await parla(Vector2(-0.6, -2.2), [], "bice dopo")
	await parla(Vector2(14.0, -5.0), [], "nello al mulino")
	await parla(Vector2(2.6, -3.4), [], "chiave")
	await parla(Vector2(7.4, 5.9), [], "seconda lettera")
	await parla(Vector2(11.2, 2.2), [], "strada che affiora")
	await avanza(Vector2(16.4, 3.0), "incontro alla secca")
	await scontro("secca2", "Secca")
	e(Gioco.vale("rocco") and "rocco" in Gioco.squadra, "un compagno in più")
	await parla(Vector2(28.6, 2.2), ["Entriamo in città."], "uscita dalla secca")
	await arriva("Lanterna")
	await parla(Vector2(-2.6, -4.3), [], "usciere")
	await parla(Vector2(-5.2, -5.2), [], "avviso")
	await parla(Vector2(8.6, -3.4), [], "cittadina")
	await parla(Vector2(3.5, 2.3), [], "terza lettera")
	await parla(Vector2(9.4, 6.4), [], "ada")
	await parla(Vector2(6.0, 3.7), [], "mercante")
	await parla(Vector2(9.4, 6.4), [], "ada e il panno")
	await parla(Vector2(-12.4, 6.2), [], "oreste")
	await parla(Vector2(-7.0, 3.7), [], "pescivendola")
	await parla(Vector2(-4.0, 7.6), [], "baccala in città")
	await parla(Vector2(-12.4, 6.2), [], "oreste e il fischietto")
	await parla(Vector2(12.2, 4.2), [], "teo")
	await parla(Vector2(1.2, 6.6), [], "cittadino")
	await parla(Vector2(-9.0, 3.0), [], "perla del mercato")
	await parla(Vector2(-13.4, 3.6), [], "barattolo")
	await _chiocciola()
	await parla(Vector2(1.7, -3.7), ["Saliamo dal Provveditore."], "sandro")
	await arriva("Sala")
	await parla(Vector2(4.6, -1.8), [], "pietra")
	await parla(Vector2(-5.3, -3.4), [], "carta")
	await parla(Vector2(3.4, -3.5), [], "finestra")
	await parla(Vector2(0, -2.4), ["Leggo il contratto. Tutto.", "E l'olio di pietra che cos'è?"], "provveditore")
	e(Gioco.vale("patto clausola olio") and "sandro" in Gioco.gruppo, "patto concluso")
	await parla(Vector2(0, 4.6), [], "uscita dalla sala")
	await arriva("Lanterna")
	await parla(Vector2(-8.4, 8.2), ["Si torna a Santa Chiglia."], "barca")
	await arriva("Nave")
	await parla(Vector2(-4.2, 1.6), [], "nave uno")
	await parla(Vector2(0.4, -1.2), [], "nave due")
	await parla(Vector2(-8.6, -1.2), [], "nave tre")
	await parla(Vector2(8.0, -0.6), [], "nave quattro")
	await arriva("SantaChiglia")
	await parla(Vector2(2.2, -3.2), [], "porta")
	await avanza(Vector2(4.2, 3.2), "prima da zita")
	await parla(Vector2(-9.6, 1.0), [], "zita sola")
	await avanza(Vector2(4.2, 3.2), "gli esattori")
	await scontro("esattori", "SantaChiglia")
	await avanza(Vector2(10.0, 3.2), "il molo")
	await scontro("tecla", "SantaChiglia")
	await arriva("SantaChiglia")
	e(Gioco.vale("cena"), "tutti a tavola")
	for q: Array in [[0.9, 1.5, "orso"], [4.6, 2.4, "rocco"], [4.2, 5.0, "sandro"], [-1.0, 4.0, "mirta"], [1.0, 5.2, "ulisse"], [-9.6, 1.0, "zita"], [-4.4, 5.0, "tino"], [-7.9, 5.0, "lina"], [-6.6, 6.9, "baccala"]]:
		await parla(Vector2(q[0], q[1]), [], "a cena " + q[2])
	e(Gioco.lettere.size() == 3, "tre lettere")
	await parla(Vector2(14.8, 3.2), ["Vado sola."], "riva")
	await scena("Strada")
	await dialoghi_duello()
	await scena("Fine")
	await fermi(20)
	await scatta("fine")
	e(Gioco.vale("cap1") and Gioco.debiti.filter(func(x: Dictionary) -> bool: return not x.get("fatto", false)).size() > 0, "capitolo chiuso, con qualcosa in sospeso")

func capitolo2() -> void:
	await intermezzo(2)
	await arriva("SantaChiglia")
	e(Gioco.vale("c2"), "la mattina dopo")
	for q: Array in [[-9.6, 1.0, "zita"], [3.0, -2.1, "orso"], [7.4, 4.5, "mirta"], [-3.4, 4.6, "tino"], [2.6, 1.4, "sandro"], [10.6, 1.2, "rocco"], [4.2, 6.4, "ulisse"]]:
		await parla(Vector2(q[0], q[1]), [], "capitolo 2, " + q[2])
	await parla(Vector2(12.8, 4.9), ["Andiamo a vedere."], "partenza")
	await arriva("Via")
	await parla(Vector2(-18.0, -1.0), [], "tacche")
	await avanza(Vector2(-11.0, 2.4), "le murene")
	await scena("Battaglia")
	await albero.current_scene._persa()
	await arriva("Via")
	await avanza(Vector2(-11.0, 2.4), "di nuovo le murene")
	await scontro("via1", "Via")
	await _posta()
	await parla(Vector2(-4.4, 5.2), [], "tegola")
	await parla(Vector2(3.0, -1.9), [], "conchiglia")
	await parla(Vector2(8.8, -1.6), [], "insegna")
	await avanza(Vector2(12.0, 2.4), "la ragazza sulla strada")
	await scena("Battaglia")
	await albero.current_scene._persa()
	await arriva("Via")
	await avanza(Vector2(12.0, 2.4), "di nuovo sotto la lastra")
	await scontro("via2", "Via")
	await parla(Vector2(22.0, -1.6), [], "arco")
	e("iride" in Gioco.gruppo and albero.current_scene.compagni.size() == 5, "si cammina in sei")
	await parla(Vector2(28.6, 2.2), ["Andiamo a conoscere la nonna."], "fine della strada")
	await arriva("Bracciamare")
	await parla(Vector2(-0.6, -1.5), [], "corda, prima di chiedere")
	await parla(Vector2(-3.4, -0.6), [], "marosa")
	await parla(Vector2(-0.6, -1.5), [], "corda")
	await parla(Vector2(-3.4, -0.6), [], "marosa e la guida")
	e(Gioco.vale("passaggio"), "serve una nave")
	for q: Array in [[3.6, 3.8, "pepe"], [-8.0, -0.8, "tessitrice"], [-11.6, 3.4, "nomade"], [-7.4, 5.4, "bottiglia"], [6.4, 5.6, "biglia"], [10.8, -1.4, "scafo"], [15.4, -1.4, "targa"], [19.0, -1.4, "stiva"]]:
		await parla(Vector2(q[0], q[1]), [], q[2])
	await _isola()
	await parla(Vector2(13.0, 0.9), ["La gloria? Quelle ammaccature sono moli.", "Continuiamo.", "La contessa viaggiava con due capre?", "Continuiamo.", "Nella stiva ci sono le triglie."], "dragan")
	e(Gioco.vale("gratis nave_presa"), "nave gratis")
	await arriva("Bracciamare")
	e(Gioco.vale("oreste_bordo ada_bordo"), "rinforzi per la nave")
	await parla(Vector2(0.6, 4.4), [], "fuoco")
	for q: Array in [[-1.8, 5.6, "iride", "Mi racconti della voce?"], [3.0, 5.8, "pepe", ""], [-3.4, 1.4, "marosa", ""], [3.6, 2.4, "ulisse", ""], [-6.2, 4.4, "lina", ""], [8.0, 4.4, "rocco", ""], [-9.2, 1.2, "sandro", ""], [-13.4, 3.2, "ada", ""], [11.0, 1.4, "dragan", ""], [15.8, 0.6, "oreste", ""]]:
		await parla(Vector2(q[0], q[1]), [q[3]], "la sera, " + q[2])
	e(Gioco.vale("legame_iride"), "una sola serata, con qualcuno")
	await parla(Vector2(5.4, -1.9), ["Andiamo a dormire."], "dormire")
	await arriva("Nave")
	for q: Array in [[1.8, -0.5], [-3.0, -1.4], [-8.6, -1.2], [8.0, -0.6]]:
		await parla(Vector2(q[0], q[1]), [], "seconda notte sulla nave")
	await relitto()

## L'ufficio postale sulla Via: chi chiede, chi sa dov'è, il sacco, la scelta.
func _posta() -> void:
	await parla(Vector2(-8.2, -3.3), [], "remigio")
	await parla(Vector2(-3.1, -4.9), [], "olimpia")
	for q: Array in [[-0.5, -4.3, "cassetta rossa"], [0.9, 5.0, "pietra miliare"]]:
		await parla(Vector2(q[0], q[1]), [], q[2])
	await parla(Vector2(6.4, 5.4), [], "sacco")
	e(Gioco.vale("ps_sacco"), "trentasei lettere asciutte")
	await parla(Vector2(-8.2, -3.3), [], "remigio e il nodo")
	await parla(Vector2(-3.1, -4.9), ["Ci penso un momento."], "olimpia, senza decidere")
	e(not Gioco.vale("ps_fatto"), "si può pensarci")
	await parla(Vector2(-3.1, -4.9), [["Le porto io. Dovunque sia.", "Apriamone una. Ci dirà dov'è.", "Tenetele qui: chi le aspetta passerà."][scelta]], "olimpia e la scelta")
	e(Gioco.vale("ps_fatto") and Gioco.vale(["ps_porto", "ps_apre", "ps_aspetta"][scelta]), "le lettere hanno una strada")
	await parla(Vector2(-3.1, -4.9), [], "olimpia dopo")
	await parla(Vector2(-8.2, -3.3), [], "remigio dopo")

func _debito_posta() -> void:
	e(Gioco.debiti.all(func(x: Dictionary) -> bool: return x.id != "posta" or x.get("fatto", false)), "la posta è arrivata")

func relitto() -> void:
	await arriva("Relitto")
	await parla(Vector2(3.2, -1.7), [], "scafo, troppo presto")
	await parla(Vector2(-9.6, 0.2), [], "barca blu")
	await parla(Vector2(-6.4, 5.4), [], "compito di scuola")
	await parla(Vector2(3.2, -1.7), [], "scafo")
	e(Gioco.vale("confessione"), "la voce nello scafo")
	await parla(Vector2(-2.0, 4.4), [], "stuoie")
	await parla(Vector2(8.6, -2.0), [], "perla del timoniere")
	await parla(Vector2(1.4, 1.6), [], "rocco")
	await parla(Vector2(4.6, 3.2), [], "nico")
	await parla(Vector2(9.0, 2.6), [], "agnese")
	await parla(Vector2(6.0, 1.2), [["Tutti nello scafo. Io non ho visto nessuno.", "Consegniamoli. Hanno navi, medici, coperte.", "Gemma, decidete voi. È la vostra vita."][scelta]], "gemma")
	await scena("Battaglia")
	await albero.current_scene._persa()
	await arriva("Relitto")
	await avanza(Vector2(7.4, 3.0), "di nuovo la ronda")
	await scontro("ronda_l" if scelta == 2 else "ronda", "Relitto")
	await arriva("Relitto")
	e(Gioco.vale("faro_acceso") and Gioco.vale("recluta_gemma") == (scelta != 1), "il faro si accende")
	for q: Array in [[6.0, 1.2, "gemma"], [9.6, 2.6, "ulisse"], [11.4, 4.2, "iride"]]:
		await parla(Vector2(q[0], q[1]), [], "prima del faro, " + q[2])
	await parla(Vector2(16.4, 2.6), ["Al faro. Adesso."], "al faro")
	await scena("Battaglia")
	await albero.current_scene._persa()
	await arriva("Relitto")
	await avanza(Vector2(19.0, 2.8), "di nuovo il faro")
	await scontro("faro", "Relitto")
	await arriva("Buonanotte")
	for q: Array in [[-9.6, -0.9, "oreste"], [-6.6, -1.7, "gemma"], [-7.2, 1.6, "ada"], [-3.6, 0.2, "nico"], [-4.2, 2.8, "dragan"], [3.2, -1.7, "sandro"], [5.6, 2.2, "iride"], [1.0, -2.0, "emergenze"], [8.6, 2.7, "baccala"], [2.2, 1.9, "lina manda da ulisse"], [6.0, -1.3, "ulisse"], [9.8, -0.6, "rocco"]]:
		await parla(Vector2(q[0], q[1]), [], "a bordo, " + q[2])
	await parla(Vector2(2.2, 1.9), ["Fammi vedere."], "la mappa")
	await scena("Fine")
	await fermi(20)
	await scatta("fine 2")
	e(Gioco.salvataggio().segni.has("cap2"), "la fine del capitolo 2 è nel salvataggio")
	e(Gioco.vale("cap2") and Gioco.lettere.size() == 9, "capitolo 2 chiuso, nove lettere (%d)" % Gioco.lettere.size())

func intermezzo(n: int) -> void:
	await bottone(trova(albero.current_scene, "Continua: capitolo %d" % n))
	await scena("Introduzione")
	for i in 900:
		if not albero.current_scene or albero.current_scene.name != "Introduzione":
			break
		await tocca(Vector2(700, 640))

## Prima si perde, poi si vince: l'altra strada dopo una sconfitta deve funzionare.
func perdi(dove: String) -> void:
	await scena("Battaglia")
	await albero.current_scene._persa()
	await arriva(dove)

func capitolo3() -> void:
	await intermezzo(3)
	await arriva("Casa")
	await parla(Vector2(2.6, -1.9), [], "delia, troppo presto")
	await parla(Vector2(-0.6, 1.4), [], "tavola")
	await parla(Vector2(-1.6, -2.4), [], "bottoni")
	await parla(Vector2(-4.1, -2.6), [], "finestra")
	await parla(Vector2(2.6, -1.9), [], "delia")
	await arriva("Buonanotte")
	for q: Array in [[6.4, -1.4, "ulisse"], [5.4, 2.4, "iride"], [-3.0, -1.6, "sandro"], [9.8, -0.6, "rocco"], [-4.2, 2.8, "dragan"], [4.6, -1.5, "gemma"], [8.4, 1.6, "nico"], [-9.6, -0.9, "oreste"], [-7.2, 1.6, "ada"]]:
		await parla(Vector2(q[0], q[1]), [], "al varco, " + q[2])
	await parla(Vector2(2.2, 1.9), ["Avanti. Tutti ai remi."], "lina al varco")
	await perdi("Buonanotte")
	await parla(Vector2(2.2, 1.9), [], "di nuovo i fili")
	await scontro("varco", "Buonanotte")
	await arriva("Ponteluce")
	for q: Array in [[-3.0, 1.4, "aren"], [-5.6, 1.4, "milo"], [2.6, 2.0, "pia"], [-13.4, 7.0, "gradini"], [-9.6, 7.0, "molo"], [9.6, -1.9, "porta, la sera"]]:
		await parla(Vector2(q[0], q[1]), [], "la sera, " + q[2])
	await parla(Vector2(5.4, -2.2), ["Entriamo alla locanda."], "locanda")
	await arriva("Locanda")
	await parla(Vector2(-5.8, -3.0), [], "finestra della locanda")
	await scatta("finestra accesa")
	for q: Array in [[-8.3, -2.6, "latta"], [-2.5, 0.7, "dragan"], [-5.4, 1.9, "lina"], [-3.4, -2.0, "nives"], [8.8, -1.2, "ricetta"], [7.3, -1.2, "perla"]]:
		await parla(Vector2(q[0], q[1]), [], "alla locanda, " + q[2])
	await parla(Vector2(5.9, -0.9), ["Scendiamo in cantina."], "brando")
	await perdi("Locanda")
	await parla(Vector2(5.9, -0.9), ["Scendiamo in cantina."], "di nuovo in cantina")
	await scontro("cantina", "Locanda")
	e(Gioco.vale("luccio"), "pentola riportata")
	await parla(Vector2(5.9, -0.9), ["A tavola."], "cena")
	await arriva("Ponteluce")
	e(Gioco.vale("cena_fatta p_mattina"), "la mattina dopo")
	for q: Array in [[-3.0, 1.4, "aren"], [-5.6, 1.4, "milo"], [2.2, 1.4, "pia"], [3.4, 3.0, "rocco"], [13.6, 3.4, "iride"], [-13.2, 6.4, "sandro"], [1.8, -1.6, "panca"], [14.6, -1.6, "perla"], [-7.9, 4.4, "lanterna"], [19.4, -0.9, "diga"], [7.2, 0.4, "lina"]]:
		await parla(Vector2(q[0], q[1]), [], "la mattina, " + q[2])
	if Gioco.vale("ps_fatto"):
		for x in ["la prima volta", "ancora"]:
			await parla(Vector2(-12.6, -1.2), [], "l'altra olimpia, " + x)
		_debito_posta()
	await parla(Vector2(9.6, -1.9), [], "porta azzurra")
	await arriva("Casa")
	e(Gioco.vale("c3_verita"), "a tavola")
	await parla(Vector2(2.4, -1.9), [], "delia, dopo")
	await parla(Vector2(5.4, 2.4), [], "uscire coi piatti sporchi")
	await parla(Vector2(0.4, -2.1), [], "piatti")
	await parla(Vector2(5.4, 2.4), ["Esci."], "uscita di casa")
	await arriva("Ponteluce")
	await parla(Vector2(12.0, -1.8), [], "elio")
	await parla(Vector2(10.6, 5.2), [], "nives, prima")
	await parla(Vector2(-16.0, 6.2), [], "ulisse")
	await _salita()
	await parla(Vector2(10.6, 5.2), [["Leggiamola in piazza. Tutta, ad alta voce.", "Bruciamola. Si parte tutti, o ci si prova.", "Manca un nome. Lo scrivo io."][scelta]], "la lista")
	e(Gioco.vale("lista_fatta"), "deciso")
	await parla(Vector2(7.4, 2.6), [], "lina, dopo la lista")
	await parla(Vector2(19.4, -0.9), ["Andiamo all'officina."], "alla diga")
	await arriva("Laboratorio")
	e("cala" in Gioco.gruppo and albero.current_scene.compagni.size() == 5, "una compagna in più")
	await parla(Vector2(-5.6, -2.4), [], "banco")
	await parla(Vector2(-10.0, 1.4), [], "piatti")
	await parla(Vector2(2.0, -2.0), [], "argano")
	await perdi("Laboratorio")
	await parla(Vector2(2.0, -2.0), [], "di nuovo l'argano")
	await scontro("provini", "Laboratorio")
	await scena("Battaglia")
	e(Gioco.scontro == "undici", "scontro undici")
	await albero.current_scene._persa()
	await arriva("Laboratorio")
	await parla(Vector2(2.0, -2.0), [], "ancora l'argano")
	await scontro("undici", "Laboratorio")
	await arriva("Ponteluce")
	for q: Array in [[-1.4, 3.1, "aren"], [5.6, -0.8, "brando"], [1.4, 4.6, "elio"], [5.0, 3.6, "pia"], [12.0, 2.8, "teo"], [15.2, 5.6, "fosco"], [12.9, -0.9, "traslochi"]]:
		if q[2] != "aren":
			await parla(Vector2(q[0], q[1]), [], "la notte, " + q[2])
	await parla(Vector2(9.4, -0.6), [], "la notte, delia")
	await parla(Vector2(1.0, 2.2), ["Teniamo il ponte."], "al ponte")
	await perdi("Ponteluce")
	await parla(Vector2(1.0, 2.2), [], "di nuovo al ponte")
	await scontro(["ponte_letta", "ponte_bruciata", "ponte_firmata"][scelta], "Ponteluce")
	await arriva("Buonanotte")
	for q: Array in [[-5.6, -1.6, "delia"], [9.8, 2.6, "elio"], [-9.4, 1.8, "teo"], [-7.6, -1.5, "nives"], [-1.0, -0.2, "brando"], [3.4, 2.6, "altra lina"], [5.0, 2.6, "lina"], [-3.4, 2.6, "rocco"], [6.8, 1.0, "iride"], [3.0, -1.6, "ulisse"]]:
		await parla(Vector2(q[0], q[1]), [], "il ritorno, " + q[2])
	await parla(Vector2(10.4, -0.7), ["Prima di che cosa, Sandro?"], "sandro a prua")
	await scena("Fine")
	await fermi(20)
	await scatta("fine 3")
	e(Gioco.salvataggio().segni.has("cap3"), "la fine del capitolo 3 è nel salvataggio")
	e(Gioco.lettere.size() == 13, "tredici lettere (%d)" % Gioco.lettere.size())

## scelta=0: tutto a favore; 1: quasi tutto contro; 2: Sandro resta fuori e la sedia non basta.
func capitolo4() -> void:
	await intermezzo(4)
	await arriva("Magazzino")
	await parla(Vector2(0.4, -0.8), [], "delia, troppo presto")
	for q: Array in [[-7.9, -1.4, "bambini"], [10.4, 1.6, "nives"], [-3.4, -1.6, "elio"]]:
		await parla(Vector2(q[0], q[1]), [], "al magazzino, " + q[2])
	await parla(Vector2(0.4, -0.8), [], "delia")
	await arriva("Lanterna")
	for q: Array in [[-2.6, -4.3, "usciere"], [9.4, 6.4, "ada"], [6.0, 3.7, "mercante"], [-7.0, 3.7, "pescivendola"], [12.2, 4.2, "teo"], [-12.4, 6.2, "oreste"], [1.2, 6.6, "cittadino"], [8.6, -3.4, "cittadina"], [-5.2, -5.2, "avviso"], [-4.0, -4.6, "grata chiusa"]]:
		await parla(Vector2(q[0], q[1]), [], "di giorno, " + q[2])
	await _arco_su()
	for q: Array in [[2.6, 4.2, "i bambini"], [-5.6, -1.6, "onorina"], [2.4, -2.4, "ettore"], [18.8, 3.6, "astolfo"]]:
		await parla(Vector2(q[0], q[1]), [], "alla Chiocciola, " + q[2])
	await _arco_giu()
	await parla(Vector2(1.7, -3.7), ["Prendi la chiave. Lui resta qui." if scelta == 2 else "Prendi la chiave. E vieni con noi."], "sandro sui gradini")
	e(Gioco.vale("sandro_dentro") == (scelta != 2), "sandro dentro o fuori")
	if Gioco.luogo != "archivio" and not Gioco.in_cambio:
		await parla(Vector2(-4.0, -4.6), ["Scendiamo."], "grata")
	await arriva("Archivio")
	await parla(_punto("Macchina"), [], "macchina, troppo presto")
	for t: String in ["Leggi", "Registro", "Guarda", "Apri", "Raccogli"]:
		await parla(_punto(t), [], "in archivio, " + t)
	await parla(_punto("Macchina"), [], "macchina")
	await perdi("Archivio")
	await parla(_punto("Macchina"), [], "di nuovo la macchina")
	await scontro("contabile", "Archivio")
	await arriva("Lanterna")
	await arriva("Lanterna")
	e(Gioco.vale("nl_fatto"), "la città dorme")
	for q: Array in [[-2.6, -4.3, "usciere"], [9.0, 5.4, "ada"], [6.0, 3.7, "mercante"], [0.8, 6.4, "cittadini"], [-12.4, 6.2, "oreste"], [3.6, -2.8, "poltrona"], [-4.0, 7.6, "baccala"], [14.0, 6.8, "portone, troppo presto"], [4.2, 7.4, "latta"]]:
		await parla(Vector2(q[0], q[1]), [], "al buio, " + q[2])
	await _arco_su()
	for q: Array in [[-3.2, 0.6, "ettore"], [1.5, 2.6, "i bambini"], [-5.6, -1.6, "onorina"]]:
		await parla(Vector2(q[0], q[1]), [], "la Chiocciola di notte, " + q[2])
	await parla(Vector2(16.4, 1.4), ["Lasciarlo dormire."], "astolfo che dorme")
	await parla(Vector2(16.4, 1.4), ["Svegliarlo."], "il cielo intero")
	e(Gioco.vale("chn_cielo"), "il cielo ha di nuovo i nomi")
	await parla(Vector2(16.4, 1.4), [], "astolfo, tutta la notte")
	await _arco_giu()
	await parla(Vector2(14.0, 6.8), [], "portone")
	await perdi("Lanterna")
	await parla(Vector2(14.0, 6.8), [], "di nuovo il portone")
	await scontro("insonni", "Lanterna")
	await arriva("SantaChiglia")
	for q: Array in [[3.0, -2.1, "orso"], [7.0, 4.7, "mirta"], [-3.4, 4.6, "tino"], [-9.6, 1.2, "zita"], [2.4, 7.0, "marosa"], [-6.0, 0.9, "nives"], [10.6, 1.2, "rocco"], [13.9, 5.8, "ulisse"], [-10.9, 4.4, "dragan"], [8.6, 0.4, "salinara"], [0.0, 8.6, "bottiglia"], [12.8, 7.6, "perla"]]:
		await parla(Vector2(q[0], q[1]), [], "al rifugio, " + q[2])
	if Gioco.vale("cs_fatto"):
		await parla(Vector2(-11.4, 6.6), [], "al rifugio, bice")
	if Gioco.vale("ps_fatto"):
		await parla(Vector2(4.85, 5.9), [], "al rifugio, le due olimpie")
		_debito_posta()
	if scelta != 2:
		await parla(Vector2(2.4, 2.2), [], "al rifugio, sandro")
	await parla(Vector2(-0.4, 2.6), ["È ora di cena."], "lina, la cena")
	await scena("SantaChiglia")
	await fermi(6)
	var l: Node = albero.current_scene
	await dialoghi([["C'è una sedia.", "Non deve raccontarci niente.", "Allora la porti con sé, la sedia."], ["Non insistere. Lascialo andare."], ["C'è una sedia.", "Va bene. Come vuole lei."]][scelta])
	e(Gioco.vale("sedia3") == (scelta == 0), "la sedia")
	await _altra(l)
	await scena("Buonanotte")
	await fermi(6)
	await dialoghi([["Aprire i porti. Chi arriva, arriva.", "Tino ha contato i letti. Ci stanno, dentro le chiglie.", "Due mani tirano. Devono allentare insieme.", "Questo. Sessantuno nomi, e chi li ha cancellati.", "Falco aspetta una risposta. Che cosa gli dici?"], ["Spegnere i dodici fari, tutti insieme.", "È la cosa giusta.", "Il mare lo comandiamo noi, stavolta.", "La mia parola.", "Capisco. Resta fuori."], ["Chiudere il varco, con tutti al sicuro di qua.", "Tino ha contato i letti. Ci stanno, dentro le chiglie.", "Lei è vecchia, Marosa. Pensi ai giovani.", "Questo. Sessantuno nomi, e chi li ha cancellati.", "Falco aspetta una risposta. Che cosa gli dici?"]][scelta])
	e(Gioco.vale("voto_pieno") == (scelta != 1), "il conto dei voti")
	await arriva("Mezzomare")
	for q: Array in [[-4.2, 2.6, "iride"], [-2.6, 3.4, "lina"], [-7.4, 2.8, "ulisse"], [-9.0, 1.2, "teo"], [-8.4, -1.4, "dragan"], [-1.0, 1.2, "rocco"], [-4.4, 0.6, "cala"], [5.0, -1.4, "marinaio"], [-9.6, -1.9, "navi bianche"], [1.0, 3.8, "pagina"], [2.8, 0.2, "falco"]]:
		await parla(Vector2(q[0], q[1]), ["Rocco, tocca a te."], "a mezzomare, " + q[2])
	await parla(Vector2(8.2, 1.4), ["Parliamo, signor Provveditore."], "anselmo")
	await perdi("Mezzomare")
	await parla(Vector2(-4.4, 0.6), [], "di nuovo, gli echi")
	await scontro("echi", "Mezzomare")
	await perdi("Mezzomare")
	await parla(Vector2(-4.4, 0.6), [], "di nuovo, l'ago")
	await scontro("ago" if scelta == 1 else "ago_pieno", "Mezzomare")
	await scena("Fine")
	await fermi(20)
	await scatta("fine 4")
	e(Gioco.salvataggio().segni.has("cap4"), "la fine del capitolo 4 è nel salvataggio")
	e(Gioco.lettere.size() == 16, "sedici lettere (%d)" % Gioco.lettere.size())

func capitolo5() -> void:
	var fuori := Gioco.vale("sandro_fuori !sandro_dentro")
	await intermezzo(5)
	await arriva("Buonanotte")
	await parla(_punto("Quaderno"), [], "quaderno, troppo presto")
	for id: String in ["lina", "ulisse", "iride", "rocco", "cala", "elio", "delia", "gemma", "dragan", "sandro", "teo", "latta", "diciassette"]:
		await parla(albero.current_scene.gente[id].pos, [], "la discesa, " + id)
	e(not fuori or "sandro" in Gioco.gruppo, "sandro è tornato")
	await parla(_punto("Quaderno"), ["Aspetta. Dimmelo prima tu.", "Nora. Mi chiamo Nora."], "quaderno")
	await arriva("Incrocio")
	for id: String in ["zita", "zita_la", "usciere", "usciere_la", "tino", "orso", "brando"]:
		await parla(albero.current_scene.gente[id].pos, [], "l'incrocio, " + id)
	await parla(_punto("Raccogli"), [], "busta")
	await parla(Vector2(1.2, 1.0), [], "perla delle due rive")
	if scelta != 1:   # senza i punti d'oro la fiducia arriva più tardi
		await parla(Vector2(-9.4, 4.0), ["È tuo, Cala."], "bottoni, sbagliato")
		await parla(Vector2(-9.4, 4.0), ["È mio. Me l'ha lasciato papà la mattina che è partito."], "bottoni")
		await parla(Vector2(0.4, 4.0), ["È tuo. Eri tu che apparecchiavi."], "piatto")
		await parla(Vector2(8.6, 4.0), ["È di tutte e due."], "fischio")
	e(Gioco.vale("fiducia_cala") == (scelta != 1), "la fiducia di Cala")
	await parla(_punto("Scala"), ["Tagliamo questo filo e scendiamo."], "il filo")
	await perdi("Incrocio")
	await parla(_punto("Scala"), ["Tagliamo questo filo e scendiamo."], "di nuovo il filo")
	await scontro("punti", "Incrocio")
	await parla(_punto("Scala"), ["Scendiamo."], "scala")
	await arriva("FaroRovescio")
	await parla(_punto("Porta"), [], "porta, troppo presto")
	await parla(albero.current_scene.gente.tecla.pos, [], "tecla")
	await parla(albero.current_scene.gente.lampista.pos, [], "lampista")
	await parla(_punto("Raccogli"), [], "perla di lume")
	if scelta != 2:
		await parla(Vector2(-4.6, -0.4), [], "casse")
		await parla(Vector2(1.0, -0.7), [], "scrittoio")
	await parla(_punto("Rocchetti"), ["Fermiamoli."], "rocchetti")
	await perdi("FaroRovescio")
	await parla(_punto("Rocchetti"), ["Fermiamoli."], "di nuovo i rocchetti")
	await scontro("rocchetti", "FaroRovescio")
	await parla(_punto("Porta"), ["Entriamo."], "porta")
	await scena("FaroRovescio")
	await fermi(6)
	await dialoghi(["Il registro con il nastro nero. Sessantuno nomi.", "Con che cosa è accesa, questa luce?", "«Gentile signor Quaranta, di anni trentatré.»"])
	var carte := ["prova_resi", "prova_olio", "arc_prima"].filter(func(x: String) -> bool: return Gioco.vale(x)).size()
	e(Gioco.vale("causa_vinta") == (carte >= 2), "la causa (%d carte)" % carte)
	await perdi("FaroRovescio")
	await parla(_punto("Lampada"), [], "di nuovo la lampada")
	await scena("Battaglia")
	e(Gioco.scontro == ("lampada" if carte >= 2 else "lampada_dura"), "la lampada alta")
	await battaglia()
	var l: Node
	await scena("FaroRovescio")
	l = albero.current_scene
	await fermi(6)
	await dialoghi()
	await _altra(l)
	await arriva("FaroRovescio")
	e(Gioco.vale("causa_chiusa fr_fatto"), "la causa è chiusa")
	await parla(albero.current_scene.gente.anselmo.pos, [], "anselmo")
	await parla(_punto("Il filo"), ["Scendiamo dal filo."], "botola")
	await arriva("Nodo")
	await parla(albero.current_scene.gente.riparatore.pos, [], "riparatore, troppo presto")
	for id: String in ["lina", "ulisse", "iride", "rocco", "cala", "sandro"]:
		await parla(albero.current_scene.gente[id].pos, [], "al nodo, " + id)
	await parla(Vector2(-7.4, 3.8), [], "il patto")
	await parla(Vector2(7.6, 4.0), [], "perla doppia")
	await parla(_punto("Guarda"), [], "il nodo piccolo")
	e(Gioco.vale("fiducia_cala nd_mela"), "la mela")
	await parla(albero.current_scene.gente.riparatore.pos, ["Teo. Fermati."], "riparatore")
	await perdi("Nodo")
	await parla(albero.current_scene.gente.riparatore.pos, [], "di nuovo il telaio")
	await scena("Battaglia")
	await battaglia()
	await scena("Nodo")
	await fermi(6)
	await dialoghi([["Com'era, lui?"], ["Hai già cenato?", "Com'era, lui?"], ["Perché proprio lei doveva ripararlo?", "Com'era, lui?"]][scelta])
	e(Gioco.vale("teo_seduto nd_scelta"), "teo si è seduto")
	await parla(albero.current_scene.gente.riparatore.pos, [], "riparatore, dopo")
	# prima un altro finale, poi si torna al nodo e si fa quello vero
	await parla(_punto("I due capi"), [["Tagliarlo.", "Lo taglio."], ["Stringerlo, finché le due rive diventano una.", "Lo stringo."], ["Lasciarlo a chi si è offerto di tenerlo.", "Glielo lascio."]][scelta], "i due capi")
	await _finale(["capo", "riva", "marea"][scelta])
	Gioco.vai("titolo")
	await scena("Titolo")
	await bottone(trova(albero.current_scene, "Continua"))
	await scena("Fine")
	await fermi(20)
	await bottone(trova(albero.current_scene, "Torna al nodo"))
	await arriva("Nodo")
	e(not Gioco.vale("cap5"), "di nuovo prima della scelta")
	await parla(_punto("I due capi"), ["Fare un nodo.", "«Dove sono nata.» Vado sulla riva di Ponteluce." if scelta == 1 else "«Dove sono cresciuta.» Resto sulla riva di Santa Chiglia."], "il nodo")
	await arriva("SantaChiglia")
	for id: String in ["tino", "zita", "orso", "mirta", "ulisse", "rocco", "gemma", "iride", "dragan", "sandro", "anselmo", "teo", "lina", "delia", "elio", "cala"]:
		await parla(albero.current_scene.gente[id].pos, [], "sei mesi dopo, " + id)
	await parla(Vector2(-6.6, 6.9), [], "baccala")
	await parla(_punto("A tavola"), ["Sediamoci."], "a tavola")
	await _finale("nodo")
	e(Gioco.lettere.size() == 18 or scelta == 1 or da_cap5, "diciotto lettere (%d)" % Gioco.lettere.size())
	print("  debiti aperti: ", Gioco.debiti.filter(func(d: Dictionary) -> bool: return not d.get("fatto", false)).map(func(d: Dictionary) -> String: return d.id))

func _finale(quale: String) -> void:
	await scena("Introduzione")
	for i in 900:
		if not albero.current_scene or albero.current_scene.name != "Introduzione":
			break
		await tocca(Vector2(700, 640))
	await scena("Fine")
	await fermi(20)
	await scatta("finale " + quale)
	e(Gioco.salvataggio().segni.has("visto_" + quale) and Gioco.vale("esito_" + quale), "finale " + quale)

func _punto(testo: String) -> Vector2:
	for x: Dictionary in albero.current_scene.punti:
		if x.testo == testo:
			return x.pos
	e(false, "punto " + testo)
	return Vector2.ZERO

## Aspetta che un luogo lasci il posto al prossimo.
func _altra(l: Node) -> void:
	for i in 900:
		if not is_instance_valid(l) or albero.current_scene != l:
			return
		await albero.process_frame

## Dal menu: lega una perla alla corda di Nora.
func corde() -> void:
	var l: Luogo = albero.current_scene
	await bottone(trova(l.ui, "Menu"))
	for voce: String in ["Diario", "Squadra", "Corde"]:
		await fermi(4)
		await bottone(trova(l.ui, voce))
		await fermi(4)
		await scatta(voce)
	for b: Button in l.ui.find_children("*", "Button", true, false):
		if b.is_visible_in_tree() and b.text.contains("Perla di corallo"):
			await bottone(b)
			break
	await fermi(3)
	e(not Gioco.corde.is_empty(), "perla legata")
	await scatta("perla legata")
	await bottone(trova(l.ui, "Riprendi"))

## In un duello risponde sempre con la mossa che vince.
func _mossa_duello(l: Luogo) -> bool:
	for d: Node in l.ui.get_children():
		if d is Duello and d.in_attesa:
			for m: String in Duello.MOSSE:
				if Duello.esito(m, d.mossa) == 1:
					await scatta("duello")
					await bottone(d._bottoni.get_node(m))
					return true
	return false

func dialoghi_duello() -> void:
	var l: Luogo = albero.current_scene
	for i in 9000:
		await albero.process_frame
		if not is_instance_valid(l) or Gioco.in_cambio:
			return
		if not await _mossa_duello(l) and l.dialogo.aperto and l.dialogo._attesa:
			await tocca(Vector2(700, 640))
	muori("duello senza fine")

## Il quartiere facoltativo di Ponteluce, in quest'ordine: chi chiede, chi non vuole dare, la prova.
func _salita() -> void:
	await parla(Vector2(17.5, -2.4), [], "la scala della Salita")
	await arriva("Salita")
	await parla(Vector2(-14.2, -2.3), [], "campanelli")
	await parla(Vector2(-6.3, -0.6) + Vector2(-1.5, -0.5), ["Buon lavoro."], "traslochi")
	await parla(Vector2(-1.1, -1.4), ["Torno per i consigli."], "parrucchiera")
	await parla(Vector2(5.4, -0.6), ["Mi fate provare?"], "bambini")
	await parla(Vector2(2.0, -1.7), [], "maestro")
	await parla(Vector2(19.8, -1.2), [], "belvedere, zitte")
	await parla(Vector2(-11.0, -1.3), [], "lampionaio")
	await parla(Vector2(-11.0, -1.3), [], "lampionaio, tre specchi")
	await parla(Vector2(-6.3, -0.6) + Vector2(-1.5, -0.5), ["Ci serve lo specchio che c'è dentro l'anta."], "un gradino in anticipo")
	e(Gioco.vale("sl_spec1"), "primo specchio")
	await scatta("armadio in cima")
	await parla(Vector2(-1.1, -1.4), ["Che cosa c'è sotto il lenzuolo?"], "lo specchio coperto")
	await parla(Vector2(-1.1, -1.4), [], "il consiglio")
	await parla(Vector2(5.4, -0.6), ["Le abbiamo trovato una casa più grande."], "la lucciola")
	await parla(Vector2(19.8, -1.2), [], "belvedere")
	e(Gioco.vale("sl_belv"), "al belvedere")
	await parla(Vector2(-11.0, -1.3), ["Un momento, per prepararci."], "la prova col sole")
	await parla(Vector2(-11.0, -1.3), ["Adesso."], "adesso")
	await perdi("Salita")
	await parla(Vector2(-11.0, -1.3), ["Adesso."], "di nuovo i fili sui tetti")
	await scontro("salita", "Salita")
	await fermi(20)
	e(Gioco.vale("sl_specchi") and "riflesso" in Gioco.perle, "collega")
	await parla(Vector2(-11.0, -1.3), [], "lampionaio, dopo")
	await parla(Vector2(-18.0, 3.4), ["Scendiamo in piazza."], "giù in piazza")
	await arriva("Ponteluce")

func _arco_su() -> void:
	await parla(Vector2(-10.9, -3.6), [], "l'arco della Chiocciola")
	await arriva("Chiocciola")

func _arco_giu() -> void:
	await parla(Vector2(-13.0, 3.0), ["Torniamo in piazza."], "giù in piazza")
	await arriva("Lanterna")

func _chiocciola() -> void:
	await _arco_su()
	await parla(Vector2(-5.6, -1.6), ["E lei quando dorme?"], "albergatrice")
	await parla(Vector2(2.4, -2.4), ["Buona attesa."], "guardia notturna")
	await parla(Vector2(16.0, 1.0), ["Continui a disegnare."], "astronomo")
	await parla(Vector2(13.4, -1.4), [], "trecento cieli")
	await parla(Vector2(-0.6, 3.4), [], "pozzo")
	await parla(Vector2(0.4, -4.4), [], "faro da vicino")
	await parla(Vector2(2.6, 4.2), [], "nascondino")
	await parla(Vector2(2.6, 4.2), [], "nascondino, tre teli")
	await parla(Vector2(-5.6, -1.6), ["Ci presta una tenda?"], "la tenda numero tre")
	await parla(Vector2(2.4, -2.4), ["Ci presta il suo mantello?"], "il mantello")
	await parla(Vector2(16.0, 1.0), ["Ci presta il drappo del cannocchiale?"], "il drappo")
	e(Gioco.vale("ch_telo1 ch_telo2 ch_telo3"), "tre teli")
	await parla(Vector2(2.6, 4.2), ["Un momento, per prepararci."], "il telo sale")
	await parla(Vector2(2.6, 4.2), ["Eccole. Adesso."], "adesso")
	await perdi("Chiocciola")
	await parla(Vector2(2.6, 4.2), ["Eccole. Adesso."], "di nuovo le falene")
	await scontro("chiocciola", "Chiocciola")
	await fermi(20)
	e(Gioco.vale("ch_stella") and "sera" in Gioco.perle, "la prima della sera")
	await parla(Vector2(-0.6, 3.4), [], "in su")
	for q: Array in [[-5.6, -1.6, "albergatrice"], [2.4, -2.4, "ronda"], [16.0, 1.0, "astronomo"], [2.6, 4.2, "nascondino"]]:
		await parla(Vector2(q[0], q[1]), [], "dopo la stella, " + q[2])
	await _arco_giu()

func _isola() -> void:
	await parla(Vector2(-14.6, 6.4), [], "la freccia per Isola Piccola")
	await arriva("Isola")
	await fermi(20)
	for q: Array in [[-13.6, 0.2, "ambasciatore"], [-17.3, -2.6, "torniamo subito"], [-3.2, 4.6, "guardia costiera"], [3.2, 1.7, "monumento"], [6.0, 0.4, "pastora"], [13.4, -1.4, "dal molo"], [25.4, 2.4, "capre, prima di chiedere"]]:
		await parla(Vector2(q[0], q[1]), [], q[2])
	await parla(Vector2(18.2, -0.4), ["Sarà per domani."], "traghettatore")
	await parla(Vector2(16.0, -0.8), [], "orario")
	await parla(Vector2(24.2, -0.2), [], "la cima arrotolata")
	await parla(Vector2(18.2, -0.4), ["La cima è arrotolata. Il vento non arrotola.", "Glielo dica lei."], "il nodo")
	e(Gioco.vale("ip_confessa"), "il nodo sciolto")
	await parla(Vector2(0.4, -1.4), [], "sindaca")
	await parla(Vector2(0.4, -1.4), ["Perché avete eletto una capra?"], "perché una capra")
	await parla(Vector2(0.4, -1.4), ["Ve la riportiamo noi."], "ve la riportiamo")
	await parla(Vector2(25.4, 2.4), ["Nascondete la mela, e i cappelli."], "salgono")
	await parla(Vector2(25.4, 2.4), ["Una alla volta! Una alla volta!"], "adesso")
	await perdi("Isola")
	await parla(Vector2(25.4, 2.4), ["Una alla volta! Una alla volta!"], "di nuovo le capre")
	await scontro("isola", "Isola")
	await fermi(20)
	e(Gioco.vale("ip_capre") and "scoglio" in Gioco.perle, "un accordo")
	await parla(Vector2(0.4, -1.4), [["«Circondata dal mare, quando c'è.»", "«Circondata.» E basta.", "Lasciatela com'è."][scelta]], "il voto")
	e(Gioco.vale("ip_fine ip_campana ip_art%d" % (scelta + 1)), "articolo uno")
	for q: Array in [[-2.4, -1.0, "ambasciatore"], [-0.4, -1.8, "fornaia"], [2.8, 0.2, "pastora"], [-3.6, 1.6, "verbale"], [1.8, 1.8, "traghettatore"]]:
		await parla(Vector2(q[0], q[1]), [], "dopo il voto, " + q[2])
	await parla(Vector2(-19.8, 3.0), ["Scendiamo a Bracciamare."], "giù a Bracciamare")
	await arriva("Bracciamare")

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
			await tocca(b.cam.unproject_position(b.centro(m.c) + Vector3(0, maxf(0.0, b.livello - b.centro(m.c).y), -0.45)))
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
		# un bersaglio grande è in mira da una sua casella qualsiasi, e ritoccare chi è già in mira conferma
		var segnato: Dictionary = b.s.chi_in(m.b)
		var preso := func() -> bool: return b.mira.x >= 0 and (segnato.is_empty() or b.mira in b.s.caselle(segnato))
		if not preso.call():
			await tocca(b.cam.unproject_position(b.centro(m.b) + Vector3(0, maxf(0.05, b.livello - b.centro(m.b).y), 0)))
			await fermi(2)
			if not preso.call() and not segnato.is_empty():
				await tocca(b.cam.unproject_position(b.fig[segnato.i].position + Vector3(0, 0.8, 0)))
				await fermi(2)
			if b.sel == "" and not (b.in_attesa and b.chi == u):   # il secondo tocco ha già confermato
				continue
			if not preso.call():
				e(false, "bersaglio %s non preso col dito (%s; %s di %s in %s, su %s, pronte %s)" % [m.b, b.mira, m.ab, u.tipo, u.c, segnato.get("tipo", "vuoto"), b.pronte])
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

# --- La strada di Iride --------------------------------------------------------

func iride() -> void:
	Gioco.storia = "iride"
	Gioco.nuova()
	await scena("Introduzione")
	for i in 900:
		if not albero.current_scene or albero.current_scene.name != "Introduzione":
			break
		await tocca(Vector2(700, 640))
	await arriva("IrBorgo")
	e(Gioco.vale("ir_inizio"), "si comincia")
	for q: Array in [[0.2, 5.0, "pentola"], [-0.6, -1.5, "corda"], [-8.0, -0.8, "tessitrice"], [-13.8, 5.4, "nomade"], [1.6, 4.6, "pepe"], [3.6, -1.0, "ottavio"], [7.6, 3.6, "nerina"], [11.5, 1.4, "tazio"], [15.6, -0.9, "costanzo"]]:
		await parla(Vector2(q[0], q[1]), [], q[2])
	await parla(Vector2(-3.4, -0.6), ["Tutti. Anche la pentola."], "partenza")
	await _ancore()
	await _canne()
	await _portoalto()
	await _costolaia()
	await _corsa()
	await _dorso()
	await _lumaca()

func _ancore() -> void:
	await arriva("IrAncore")
	await avanza(Vector2(-12.6, 2.4), "la prova dell'ascolto")
	var l: LuogoIride = albero.current_scene
	e(Gioco.vale("ir_ascolta") and l.comandi.ascolto.visible, "il pulsante Ascolta")
	await fermi(40)
	await bottone(l.comandi.ascolto)
	await fermi(4)
	e(l.echi.any(func(d: Dictionary) -> bool: return d.nodo != null), "gli echi compaiono")
	for i in range(0, l.CATENA.size() - 1):   # si cammina sopra la catena, un pezzo alla volta
		if l.CATENA[i].x > l.pos.x:
			for k in 5:
				var q: Vector2 = l.CATENA[i].lerp(l.CATENA[i + 1], k / 5.0)
				l.meta = q
				for j in 90:
					await albero.process_frame
					if l.meta == null or l.occupato:
						break
				await dialoghi()
	if not Gioco.vale("ir_anc_passata"):
		await avanza(Vector2(2.0, l.CATENA[-1].y), "oltre le sabbie")
	await parla(Vector2(5.0, -2.4), [], "tavola dei segni")
	await avanza(Vector2(13.4, 2.4), "le granseole")
	await perdi("IrAncore")
	await avanza(Vector2(14.6, 2.4), "di nuovo le granseole", [_prima("ir_anc_ancora")])
	await scontro("ir_ancore1", "IrAncore")
	await parla(Vector2(28.4, 2.2), [_prima("ir_anc_uscita")], "verso le canne")

## La prima voce di una scelta, com'è scritta nel testo.
func _prima(id: String) -> String:
	for r: Dictionary in Testi.tutti()[id]:
		if r.has("scelta"):
			return r.scelta[0].t
	return ""

func _canne() -> void:
	await arriva("IrCanne")
	var l: Luogo = albero.current_scene
	for x: float in [-16.0, -13.6, -9.6]:
		await _aspetta_lama(l, x)
	await parla(Vector2(-6.6, -1.6), [], "canna tagliata")
	await avanza(Vector2(-4.4, 2.4), "la seconda lama")
	e(Gioco.vale("ir_can_tazio"), "dopo la lama")
	await _aspetta_lama(l, 0.4)
	await parla(Vector2(4.6, -2.2), [], "seconda tavola")
	await _aspetta_lama(l, 7.4)
	await _aspetta_lama(l, 11.4)
	await avanza(Vector2(15.0, 2.4), "le murene delle canne")
	await scontro("ir_canne1", "IrCanne")
	await parla(Vector2(28.4, 2.2), [_prima("ir_can_uscita")], "verso la città")

## Va fino a x lungo la strada, e se deve passare una corsia parte appena è libera.
func _aspetta_lama(l: Luogo, x: float) -> void:
	for d: Dictionary in l._lame:
		if (d.x - l.pos.x) * (d.x - x) < 0.0:
			for i in 400:
				await albero.process_frame
				if l.fase(d) == 0 and fposmod(d.t, l.GIRO) < 0.4 and fposmod(d.t, l.GIRO) > 0.05:
					break
	l.meta = Vector2(x, 2.4)
	for i in 400:
		await albero.process_frame
		if l.meta == null or l.occupato:
			break
	await dialoghi()

func _portoalto() -> void:
	await arriva("IrCitta")
	for q: Array in [[-15.6, 3.6, "guardia"], [-17.0, -4.9, "porto"], [-9.0, 4.2, "stoffe"], [-1.8, 1.0, "zoe"], [1.6, 4.9, "fontana"], [5.0, 4.6, "signora"]]:
		await parla(Vector2(q[0], q[1]), [], q[2])
	await parla(Vector2(23.4, 2.2), [], "uscita troppo presto")
	e(albero.current_scene.name == "IrCitta", "prima la campana")
	await parla(Vector2(1.5, -3.5), [], "torre muta")
	e(Gioco.vale("ir_cit_torre"), "la campana non suona")
	await parla(Vector2(-1.1, -3.4), [], "vespera")
	await parla(Vector2(-10.6, -0.7), [], "incudine")
	await parla(Vector2(10.6, 6.5), [], "peso")
	await parla(Vector2(17.7, -1.8), [], "fermaporta")
	await perdi("IrCitta")
	await parla(Vector2(17.7, -1.8), [], "di nuovo le oche")
	await scontro("ir_oche1", "IrCitta")
	e(Gioco.vale("ir_cit_campana") and "lume" in Gioco.perle, "la campana suona")
	for q: Array in [[-0.1, -4.0, "costanzo"], [14.4, -1.6, "oste"], [-1.1, -3.4, "vespera"], [-1.8, 1.0, "zoe"]]:
		var l: Luogo = albero.current_scene
		for p in l.punti:
			if p.get("chi", "") == q[2]:
				await parla(p.pos, [], "dopo, " + q[2])
				break
	var c: LuogoIride = albero.current_scene
	e(await cammina(Vector2(-16.0, 5.0)), "verso il muretto")
	c.ascolta()
	await fermi(20)
	e(Gioco.vale("ir_cit_sentita"), "qualcosa sotto l'erba")
	await parla(Vector2(-18.8, 6.4), [], "perla nell'erba")
	await parla(Vector2(23.4, 2.2), [_prima("ir_cit_uscita")], "verso la Costolaia")

func _costolaia() -> void:
	await arriva("IrCostole")
	await parla(Vector2(-12.4, -3.4), [], "terza tavola")
	for q: Array in [[9.5, 1.0, "tazio"], [-3.0, 4.4, "nerina"], [3.2, 4.6, "ottavio"], [-6.6, 0.6, "costanzo"], [1.2, 6.2, "pepe"]]:
		await parla(Vector2(q[0], q[1]), [], "la sera, " + q[2])
	await parla(Vector2(-1.8, 6.6), [_prima("ir_cos_dormi")], "dormire")
	await arriva("IrCostole")
	e(Gioco.vale("ir_cos_notte") or Gioco.vale("ir_bui_inizio"), "la notte")
	for id: String in ["ottavio", "nerina", "tazio"]:
		var l: Luogo = albero.current_scene
		await parla(l.NEL_BUIO[id], [], "nel buio, " + id)
	await fermi(10)
	await dialoghi()
	e(Gioco.vale("ir_bui_tutti"), "ritrovati tutti")
	await perdi("IrCostole")
	await parla(Vector2(13.4, 0.4), [_prima("ir_bui_ancora")], "di nuovo la luce falsa")
	await scontro("ir_buio1", "IrCostole")

func _corsa() -> void:
	await arriva("IrCorsa")
	for k in 6:
		if albero.current_scene.name != "IrCorsa" or Gioco.in_cambio:
			break
		await avanza(Vector2(albero.current_scene.VIA_LIBERA + 1.0, 2.4), "la corsa")
		await fermi(8)
	await scontro("ir_corsa1", "IrCorsa")
	await arriva("IrDorso")

func _dorso() -> void:
	for q: Array in [[4.6, -2.6, "quarta tavola"], [-3.4, 0.4, "costanzo"]]:
		await parla(Vector2(q[0], q[1]), [], q[2])
	await parla(Vector2(14.4, 1.2), [_prima("ir_dor_testa")], "la testa")
	await perdi("IrDorso")
	if albero.current_scene.name == "IrDorso":
		await parla(Vector2(14.4, 1.2), ["Riproviamo. Tutti insieme."], "di nuovo la testa")
	await scontro("ir_testuggine", "IrDorso", ["Più basso.", "Un poco più alto.", "Così. Tienila."])

func _lumaca() -> void:
	await arriva("IrLumaca")
	e(Gioco.vale("ir_dor_vinto ir_lum_inizio"), "l'arrivo")
	for id: String in ["nerina", "ivo", "ottavio", "costanzo", "pepe", "palmira", "tazio"]:
		var l: Luogo = albero.current_scene
		await parla(l.gente[id].pos, [], "la festa, " + id)
	await parla(Vector2(14.6, 2.6), [_prima("ir_lum_molo"), _prima("ir_lum_marosa")], "il molo")
	await scena("Fine")
	e(Gioco.vale("ir_fine"), "fine della storia")
	e(FileAccess.file_exists("user://iride.json"), "il salvataggio suo")
