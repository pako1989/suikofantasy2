extends Node
## Controlli che non riguardano le regole: salvataggi, canali audio, shader, dialoghi, finestre.
## godot --headless --path . res://test/controlli.tscn   (esce con 1 se qualcosa non va)

const P := "user://prova_salvataggio.json"
var errori := 0
var fatti := 0

func e(ok: bool, che: String) -> void:
	fatti += 1
	if not ok:
		errori += 1
		printerr("  NO  ", che)

func _ready() -> void:
	salvataggi()
	audio()
	shader("res://shader")
	dialoghi()
	mappe()
	await secondo_piano()
	await tempo()
	await finestre()
	print("Controlli: %d fatti, %d falliti" % [fatti, errori])
	get_tree().quit(1 if errori else 0)

func _butta(p: String, t: String) -> void:
	var f := FileAccess.open(p, FileAccess.WRITE)
	f.store_string(t)
	f.close()

func salvataggi() -> void:
	var uno := {"versione": 1, "luogo": "fondale", "punto": [1.5, -2.0], "segni": {"lina": true}, "debiti": [], "brodi": 3, "secondi": 60}
	var due := uno.duplicate(true)
	due.brodi = 2
	e(Gioco._scrivi(P, uno) and Gioco._scrivi(P, due), "scrittura")
	var d := Gioco.salvataggio(P)
	e(d.get("brodi", 0) == 2 and d.punto == [1.5, -2.0] and d.segni.has("lina"), "rilettura")
	# un salvataggio della prova (versione 1) riceve i campi nuovi
	Gioco._aggiunte(d)
	e(Gioco.gruppo == ["nora", "lina", "ulisse"] and Gioco.squadra.size() == 3 and Gioco.perle.is_empty() and Gioco.prove == 0 and Gioco.dopo == "", "salvataggio vecchio: campi di partenza")
	e(Gioco._valido(d) and d.luogo in Gioco.LUOGHI, "salvataggio vecchio ancora buono")
	_butta(P, "{\"versione\": 1, \"luo")
	e(Gioco.salvataggio(P).get("brodi", 0) == 3 and Gioco.avviso_salva != "", "file rovinato: si usa la copia, e lo si dice")
	e(Gioco._scrivi(P, due) and Gioco._leggi(P + ".bak").brodi == 3, "un file rovinato non sostituisce la copia buona")
	due.versione = 99
	Gioco._scrivi(P, due)
	e(Gioco.salvataggio(P).is_empty() and Gioco.avviso_salva != "", "versione più nuova rifiutata con un avviso")
	_butta(P, "{\"versione\": 1, \"luogo\": \"altrove\"}")
	DirAccess.remove_absolute(P + ".bak")
	e(Gioco.salvataggio(P).is_empty(), "contenuto senza senso rifiutato")
	DirAccess.remove_absolute(P)
	Gioco.avviso_salva = ""
	# ogni storia a parte ha il suo file, il suo eroe e un posto da cui cominciare
	var file := {Gioco.SALVA: true}
	for id: String in Gioco.STORIE:
		var x: Dictionary = Gioco.STORIE[id]
		Gioco.storia = id
		e(not file.has(Gioco.file_salva()) and Gioco.eroe() == x.eroe and x.primo in Gioco.LUOGHI and Gioco.RACCONTI.has(x.racconto), "storia a parte: " + id)
		file[Gioco.file_salva()] = true
	Gioco.storia = ""

## L'app va in secondo piano mentre si guarda il titolo: la partita salvata non si tocca.
func secondo_piano() -> void:
	await get_tree().process_frame
	var prima := [Gioco.luogo, Gioco.segni]
	var buono := {"versione": Gioco.VERSIONE, "luogo": "casa", "punto": [1.5, -2.0], "segni": {"c3": true}, "debiti": [], "brodi": 3, "secondi": 60}
	Gioco._scrivi(Gioco.SALVA, buono)
	Gioco.luogo = "casa"
	var t: Node = load("res://ui/titolo.tscn").instantiate()
	get_tree().root.add_child(t)
	get_tree().current_scene = t
	for i in 2:
		Gioco.notification(NOTIFICATION_APPLICATION_PAUSED)
	var d: Dictionary = Gioco.salvataggio()
	e(d.get("segni", {}).has("c3") and Gioco.avviso_salva == "", "in secondo piano dal titolo: il salvataggio resta intero")
	Gioco.luogo = ""
	e(not Gioco.salva() and Gioco.salvataggio().get("segni", {}).has("c3"), "senza un luogo non si salva")
	get_tree().current_scene = self
	t.queue_free()
	await get_tree().process_frame
	DirAccess.remove_absolute(Gioco.SALVA)
	DirAccess.remove_absolute(Gioco.SALVA + ".bak")
	Gioco.luogo = prima[0]
	Gioco.segni = prima[1]

func mappe() -> void:
	for id: String in Mappe.LUOGHI:
		e(id in Gioco.LUOGHI and ResourceLoader.exists("res://arte/mappe/%s.webp" % id), "mappa di " + id)
		for p: Array in Mappe.LUOGHI[id].punti:
			e(Rect2(-40, -60, 960, 520).has_point(Mappe.sulla_mappa(id, p[1], p[2], p[3], Vector2(880, 400))), "%s fuori dalla mappa di %s" % [p[0], id])
	for r: String in Gioco.RACCONTI:
		for q: String in Gioco.RACCONTI[r].quadri:
			e(load("res://ui/introduzione.gd").TESTI.has(q), "testo del quadro " + q)

func audio() -> void:
	for x: Array in [["Musica", "Sordina"], ["Sordina", "Master"], ["Effetti", "Master"]]:
		var i := AudioServer.get_bus_index(x[0])
		e(i > 0 and AudioServer.get_bus_send(i) == StringName(x[1]), "canale " + x[0])
	for c in Suoni.find_children("*", "AudioStreamPlayer", true, false):
		e(c.bus != &"Master", "un suono salta i cursori del volume")
	for n: String in Suoni.PAREGGIO:
		e(ResourceLoader.exists("res://suoni/%s.ogg" % n), "brano " + n)
	Suoni.volumi(0.0, 0.5)
	e(AudioServer.is_bus_mute(AudioServer.get_bus_index("Musica")), "musica a zero = silenzio")
	e(is_equal_approx(AudioServer.get_bus_volume_linear(AudioServer.get_bus_index("Effetti")), 0.25), "cursore al quadrato")
	Gioco.applica_opzioni()

func shader(dove: String) -> void:
	# gli errori di compilazione escono nel registro come SHADER ERROR
	for f in ResourceLoader.list_directory(dove):
		if f.ends_with(".gdshader"):
			e(not (load(dove.path_join(f)) as Shader).get_shader_uniform_list().is_empty(), "shader " + f)

# personaggi ancora senza ritratto: qui si tolgono quando il file arriva
const SENZA_RITRATTO := ["tessitrice", "nomade", "profugo", "profuga", "provino", "undici", "marinaio", "diciassette", "usciere_la", "lampista", "vespera", "oste", "guardaporta", "zoe", "fabbra", "fosco", "ersilia", "maestro", "amabile", "primo", "secondo", "bimba"]

func arrivi_scontro(nome: String, arrivi: Dictionary) -> void:
	var d: Dictionary = Scontro.carica_dati().scontri[nome]
	arrivi[d.dopo] = true
	arrivi[d.perso] = true

func _regia(id: String, r: Array, codice: String, _t: Dictionary) -> void:
	e(codice.contains('\t\t"%s":' % r[0]), "regia sconosciuta in %s: %s" % [id, r[0]])
	var p: PackedStringArray = r[1].split(" ", false)
	match r[0]:
		"luogo": e(p[0] in Gioco.LUOGHI, "luogo in " + id)
		"scontro": e(Scontro.carica_dati().scontri.has(r[1]), "scontro in " + id)
		"perla": e(Gioco.PERLE.has(r[1]), "perla in " + id)
		"lettera": e(not Diario.lettera(r[1]).is_empty(), "lettera in " + id)
		"suono": e(ResourceLoader.exists("res://suoni/%s.wav" % p[0]), "suono in %s: %s" % [id, p[0]])
		"unisce": e(Scontro.carica_dati().unita.has(r[1]), "compagno in " + id)
		"muovi": e(p.size() == 3, "movimento in " + id)

func dialoghi() -> void:
	var t := Testi.tutti()
	var gia := {}   # due scene con lo stesso nome: la seconda cancellerebbe la prima
	for f: String in Testi.FILE:
		for id: String in Testi.leggi(FileAccess.get_file_as_string(f)):
			e(not gia.has(id), "scena scritta due volte: " + id)
			gia[id] = true
	var regia := FileAccess.get_file_as_string("res://mondo/luogo.gd")
	var codice := ""
	for c in ["res://mondo", "res://battaglia"]:
		for f in DirAccess.get_files_at(c):
			if f.ends_with(".gd"):
				codice += FileAccess.get_file_as_string(c.path_join(f))
	var messi := {}
	var chiesti := {}
	var arrivi := {}
	for x: String in Scontro.carica_dati().scontri:   # alcuni scontri li sceglie il codice
		if Scontro.carica_dati().scontri[x].has("dopo"):
			arrivi_scontro(x, arrivi)
	for id: String in t:
		e(not t[id].is_empty(), "dialogo vuoto: " + id)
		for r: Dictionary in t[id]:
			if r.has("segna"):
				messi[r.segna] = true
			if r.has("vai"):
				arrivi[r.vai] = true
			if r.has("c"):
				e(Dialogo.NOMI.has(r.c), "chi parla in %s: %s" % [id, r.c])
				e(r.c in ["", "usciere", "mercante", "pescivendola", "cittadino", "cittadina", "esattore", "soldato"] or r.c in SENZA_RITRATTO or ResourceLoader.exists(Dialogo.volto(r.c)), "ritratto di " + r.c)
				e(r.get("u", "") in [""] + Dialogo.UMORI, "umore in %s: %s" % [id, r.get("u", "")])
				e(not r.t.contains("?") or not r.t.begins_with("?"), "condizione scritta male in " + id)
			if r.has("regia"):
				_regia(id, r.regia, regia, t)
				if r.regia[0] == "scontro":
					arrivi_scontro(r.regia[1], arrivi)
				if r.regia[0] == "lettera":
					messi["lettera_" + r.regia[1]] = true
			if r.has("fai"):
				e(codice.contains("func %s(" % r.fai.get_slice(" ", 0)), "azione %s in %s" % [r.fai, id])
			if r.has("scelta"):
				# almeno una voce deve valere ogni volta che vale una delle altre
				e(r.scelta.any(func(x: Dictionary) -> bool: return r.scelta.all(func(y: Dictionary) -> bool: return Array(x.get("se", "").split(" ", false)).all(func(k: String) -> bool: return k in y.get("se", "").split(" ", false)))), "scelta sempre possibile in " + id)
			for x: Dictionary in [r] + r.get("scelta", []):
				if x.has("vai"):
					arrivi[x.vai] = true
				for s: String in x.get("se", "").split(" ", false):
					chiesti[s.trim_prefix("!")] = id
	for a: String in arrivi:
		e(t.has(a), "destinazione inesistente: " + a)
	for id: String in t:
		e(arrivi.has(id) or codice.contains('"%s"' % id) or codice.contains("testi.%s" % id) or id in ["ir_bui_ottavio", "ir_bui_nerina", "ir_bui_tazio"] or id.begins_with("festa_") or id.begins_with("gesto_"), "dialogo mai raggiunto: " + id)
	for s: String in chiesti:
		e(messi.has(s) or codice.contains('segna("%s")' % s), "segno mai messo: %s (in %s)" % [s, chiesti[s]])

func tempo() -> void:
	# margini larghi: su una macchina carica un timer può arrivare in ritardo di decine di millisecondi
	Gioco.fermo_colpo(1000)
	await get_tree().create_timer(0.5, true, false, true).timeout
	Gioco.fermo_colpo(1000)
	await get_tree().create_timer(0.75, true, false, true).timeout
	e(Engine.time_scale < 1.0, "il primo colpo non interrompe il fermo del secondo")
	await get_tree().create_timer(0.75, true, false, true).timeout
	e(Engine.time_scale == 1.0, "il tempo torna normale")

func _scorre(x: Node, fino: Node) -> bool:
	while x != fino:
		x = x.get_parent()
		if x is ScrollContainer:
			return true
	return false

func finestre() -> void:
	Gioco.gruppo = ["nora", "lina", "ulisse", "rocco", "sandro"]
	Gioco.squadra = ["nora", "lina", "ulisse", "rocco"]
	Gioco.perle = ["corallo", "ambra", "vento", "scintilla"]
	Gioco.corde = {"nora": ["corallo"]}
	for x: String in ["cap1", "sandro", "rocco", "tecla", "teo", "ada", "oreste", "berto", "secca_vista", "lanterna_vista", "via_vista", "braccia_vista", "c2"]:
		Gioco.segna(x)
	for mis: Vector2i in [Vector2i(1280, 720), Vector2i(1584, 720), Vector2i(1280, 960)]:
		for che: String in ["menu", "diario", "mappe", "mappa", "terre", "rileggi", "squadra", "corde", "opzioni", "conferma", "fine"]:
			var v := SubViewport.new()
			v.size = mis
			add_child(v)
			var c := Control.new()
			c.theme = Tema.tema()
			c.set_anchors_preset(Control.PRESET_FULL_RECT)
			v.add_child(c)
			var sotto := Tema.bottone("sotto", func() -> void: pass, 200)
			c.add_child(sotto)
			sotto.grab_focus()
			var n: Control
			match che:
				"menu", "diario", "mappe", "mappa", "terre", "rileggi", "squadra", "corde": n = MenuGioco.new(true)
				"opzioni": n = MenuGioco.new(false)
				"conferma": n = Conferma.new("Ricominciare da capo?", "Il salvataggio attuale verrà sostituito.", "Ricomincia", func() -> void: pass)
				"fine": n = load("res://ui/fine.tscn").instantiate()
			c.add_child(n)
			if che in ["diario", "squadra", "corde"]:
				n.call(che)
			if che in ["mappe", "mappa", "terre", "rileggi"]:
				n.diario()
				var di: Diario = n.find_children("*", "Diario", true, false)[0]
				di._apri("rileggi" if che == "rileggi" else "mappe")
				if che == "mappa":
					di.find_children("*", "Mappe", true, false)[0].luogo("via")
				elif che == "terre":
					di.find_children("*", "Mappe", true, false)[0].terre()
			for i in 4:
				await get_tree().process_frame
			var schermo := Rect2(Vector2.ZERO, Vector2(mis))
			for x: Control in n.find_children("*", "Control", true, false):
				# quello che sta in un elenco che scorre può uscire in basso, ma non di lato
				if x.has_meta("carta"):
					continue   # ritagliata dal suo riquadro
				if _scorre(x, n):
					var g := x.get_global_rect()
					e(g.position.x >= 0 and g.end.x <= mis.x, "%s troppo largo a %s: %s %s" % [che, mis, x.get_class(), g])
				elif x.is_visible_in_tree():
					e(schermo.encloses(x.get_global_rect()), "%s fuori schermo a %s: %s %s" % [che, mis, x.get_class(), x.get_global_rect()])
				if x is Button:
					e(x.size.y >= 64, "%s: pulsante troppo basso, %s" % [che, x.text])
			var fuoco := v.gui_get_focus_owner()
			e(fuoco != null and n.is_ancestor_of(fuoco), "%s: nessun pulsante scelto" % che)
			if n is MenuGioco:
				for a in ["ui_down", "ui_up", "ui_left", "ui_right", "ui_up", "ui_left"]:
					for giu in [true, false]:
						var ev := InputEventAction.new()
						ev.action = a
						ev.pressed = giu
						v.push_input(ev)
					await get_tree().process_frame
					e(v.gui_get_focus_owner() != sotto, "%s: la scelta scappa sotto la finestra" % che)
				n.chiudi()
				await get_tree().process_frame
				e(v.gui_get_focus_owner() == sotto, "%s: chiudendo si torna al pulsante di prima" % che)
			get_tree().paused = false
			v.queue_free()
			await get_tree().process_frame
