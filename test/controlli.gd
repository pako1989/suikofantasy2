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

func dialoghi() -> void:
	var t: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://dati/dialoghi.json"))
	var codice := ""
	for c in ["res://mondo", "res://battaglia"]:
		for f in DirAccess.get_files_at(c):
			if f.ends_with(".gd"):
				codice += FileAccess.get_file_as_string(c.path_join(f))
	var messi := {}
	var chiesti := {}
	var arrivi := {}
	for id: String in t:
		e(not t[id].is_empty(), "dialogo vuoto: " + id)
		for r: Dictionary in t[id]:
			if r.has("segna"):
				messi[r.segna] = true
			if r.has("vai"):
				arrivi[r.vai] = true
			if r.has("c"):
				e(Dialogo.NOMI.has(r.c) and (r.c == "" or ResourceLoader.exists("res://arte/ritratti/%s.png" % r.c)), "chi parla in %s: %s" % [id, r.c])
			if r.has("fai"):
				e(codice.contains("func %s(" % r.fai), "azione %s in %s" % [r.fai, id])
			if r.has("scelta"):
				e(r.scelta.any(func(x: Dictionary) -> bool: return not x.has("se")), "scelta sempre possibile in " + id)
			for x: Dictionary in [r] + r.get("scelta", []):
				if x.has("vai"):
					arrivi[x.vai] = true
				for s: String in x.get("se", "").split(" ", false):
					chiesti[s.trim_prefix("!")] = id
	for a: String in arrivi:
		e(t.has(a), "destinazione inesistente: " + a)
	for id: String in t:
		e(arrivi.has(id) or codice.contains('"%s"' % id) or codice.contains("testi.%s" % id) or id.begins_with("festa_"), "dialogo mai raggiunto: " + id)
	for s: String in chiesti:
		e(messi.has(s) or codice.contains('segna("%s")' % s), "segno mai messo: %s (in %s)" % [s, chiesti[s]])

func tempo() -> void:
	Gioco.fermo_colpo(60)
	await get_tree().create_timer(0.03, true, false, true).timeout
	Gioco.fermo_colpo(60)
	await get_tree().create_timer(0.045, true, false, true).timeout
	e(Engine.time_scale < 1.0, "il primo colpo non interrompe il fermo del secondo")
	await get_tree().create_timer(0.1, true, false, true).timeout
	e(Engine.time_scale == 1.0, "il tempo torna normale")

func finestre() -> void:
	for mis: Vector2i in [Vector2i(1280, 720), Vector2i(1584, 720), Vector2i(1280, 960)]:
		for che: String in ["menu", "opzioni", "conferma", "fine"]:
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
				"menu": n = MenuGioco.new(true)
				"opzioni": n = MenuGioco.new(false)
				"conferma": n = Conferma.new("Ricominciare da capo?", "Il salvataggio attuale verrà sostituito.", "Ricomincia", func() -> void: pass)
				"fine": n = load("res://ui/fine.tscn").instantiate()
			c.add_child(n)
			for i in 4:
				await get_tree().process_frame
			var schermo := Rect2(Vector2.ZERO, Vector2(mis))
			for x: Control in n.find_children("*", "Control", true, false):
				if x.is_visible_in_tree():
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
