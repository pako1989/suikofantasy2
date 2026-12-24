class_name MenuGioco
extends Control
## Pausa: quaderno, Diario, squadra, corde, salvataggio, opzioni.

var in_gioco := true
var _corpo: VBoxContainer
var _scorri: ScrollContainer
var _nato := 0
var _sotto: Array[Control] = []
var _fuoco: Control
signal chiuso

func _init(gioco := true) -> void:
	in_gioco = gioco
	set_anchors_preset(Control.PRESET_FULL_RECT)
	process_mode = Node.PROCESS_MODE_ALWAYS

func _ready() -> void:
	_nato = Engine.get_process_frames()
	# i pulsanti sotto non devono ricevere tasti finché il menu è aperto
	_fuoco = get_viewport().gui_get_focus_owner()
	for n in get_parent().get_children():
		if n is Control and n != self and n.focus_behavior_recursive == Control.FOCUS_BEHAVIOR_INHERITED:
			n.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_DISABLED
			_sotto.append(n)
	var v := ColorRect.new()
	v.color = Color(0.05, 0.04, 0.1, 0.72)
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(v)
	var c := CenterContainer.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(c)
	var p := PanelContainer.new()
	c.add_child(p)
	contenuto(p)

func contenuto(p: PanelContainer) -> void:
	p.custom_minimum_size = Vector2(1190, 640)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 26)
	p.add_child(h)
	var s := VBoxContainer.new()
	h.add_child(s)
	s.add_theme_constant_override("separation", 7)
	s.add_child(Tema.titolo("Pausa" if in_gioco else "Opzioni", 44, Tema.OTTONE))
	var voci: Array = [["Nodi" if Gioco.storia != "" else "Quaderno", quaderno], ["Diario" + ("  •" if Diario.novita() else ""), diario], ["Squadra", squadra], ["Corde" + ("  •" if not Gioco.perle_libere().is_empty() else ""), corde], ["Salva", salva], ["Opzioni", opzioni], ["Torna al titolo", func() -> void:
		Gioco.salva()
		Gioco.vai("titolo")]] if in_gioco else []
	for x: Array in voci:
		s.add_child(Tema.bottone(x[0], x[1], 250, 66))
	var r := Tema.bottone("Riprendi" if in_gioco else "Chiudi", chiudi, 250, 66)
	s.add_child(r)
	_corpo = VBoxContainer.new()
	_corpo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scorri = ScrollContainer.new()
	_scorri.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scorri.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scorri.follow_focus = true
	h.add_child(_scorri)
	_scorri.add_child(_corpo)
	r.grab_focus.call_deferred()
	if in_gioco:
		get_tree().paused = true
		quaderno()
	else:
		opzioni()

func _input(e: InputEvent) -> void:
	if e.is_action_pressed("menu") or e.is_action_pressed("annulla"):
		get_viewport().set_input_as_handled()
		chiudi()

func _notification(cosa: int) -> void:
	# il gesto "indietro" di Android chiude il menu (ma non nello stesso istante in cui lo ha aperto)
	if cosa == NOTIFICATION_WM_GO_BACK_REQUEST and is_inside_tree() and Engine.get_process_frames() > _nato:
		chiudi()

func chiudi() -> void:
	if is_queued_for_deletion():
		return
	for n in _sotto:
		n.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_INHERITED
	if is_instance_valid(_fuoco) and _fuoco.is_visible_in_tree():
		_fuoco.grab_focus()
	Gioco.salva_opzioni()
	get_tree().paused = false
	chiuso.emit()
	queue_free()

func _pulisci() -> void:
	_scorri.scroll_vertical = 0
	for n in _corpo.get_children():
		_corpo.remove_child(n)
		n.queue_free()

func _paragrafo(t: String, col := Tema.CARTA, corpo := 28) -> void:
	var l := Tema.etichetta(t, corpo, col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter = Control.MOUSE_FILTER_PASS
	_corpo.add_child(l)

func diario() -> void:
	_pulisci()
	_corpo.add_child(Diario.new())

func _scheda(id: String, sotto: String, acceso: bool, fa: Callable) -> Button:
	var b := Tema.bottone("", fa, 0, 100)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size.x = 410
	b.mouse_filter = Control.MOUSE_FILTER_PASS
	b.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if acceso:
		b.add_theme_stylebox_override("normal", Tema.riquadro(Color("5a4a2a"), Tema.OTTONE, 12, 14))
	b.draw.connect(func() -> void:
		var f: Font = load("res://ui/AlegreyaSans-Bold.ttf")
		var v := Striscia.faccia({"tipo": id}, Scontro.carica_dati())
		b.draw_texture_rect_region(v[0], Rect2(8, 8, 84, 84), v[1])
		b.draw_string(f, Vector2(106, 44), Dialogo.NOMI[id], HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Tema.CARTA)
		b.draw_string(f, Vector2(106, 76), sotto, HORIZONTAL_ALIGNMENT_LEFT, b.size.x - 116, 22, Tema.OTTONE if acceso else Color("b9bbd6")))
	return b

func _griglia() -> GridContainer:
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 12)
	g.add_theme_constant_override("v_separation", 12)
	_corpo.add_child(g)
	return g

## Chi scende in campo: al massimo quattro, chi guida la storia sempre.
func squadra() -> void:
	_pulisci()
	_paragrafo("Chi scende in campo   (livello %d)" % Gioco.livello(), Tema.OTTONE, 34)
	var g := _griglia()
	for id: String in Gioco.gruppo:
		var dentro: bool = id in Gioco.squadra
		var u: Dictionary = Scontro.carica_dati().unita[id]
		var d := Gioco.doni(id)
		g.add_child(_scheda(id, ("in campo" if dentro else "di riserva") + "   vita %d  att. %d" % [roundi(u.pv * d.pv), roundi(u.att * d.att)], dentro, func() -> void:
			if id == Gioco.eroe():
				return
			if id in Gioco.squadra:
				Gioco.squadra.erase(id)
			elif Gioco.squadra.size() < 4:
				Gioco.squadra.append(id)
			squadra()))
	_paragrafo("Tocca un compagno per farlo entrare o uscire. In campo si va al massimo in quattro." if Gioco.squadra.size() < 4 else "Squadra al completo: per far entrare qualcuno, fai uscire un altro.", Color("b9bbd6"), 25)

## Le perle legate alla corda di ogni arma: tre posti a testa.
func corde(chi := Gioco.eroe()) -> void:
	_pulisci()
	_paragrafo("Corde e perle", Tema.OTTONE, 34)
	var g := _griglia()
	for id: String in Gioco.gruppo:
		g.add_child(_scheda(id, "%d perle su 3" % Gioco.corde.get(id, []).size(), id == chi, corde.bind(id)))
	var sue: Array = Gioco.corde.get(chi, [])
	_paragrafo("Sulla corda di %s:" % Dialogo.NOMI[chi] if not sue.is_empty() else "La corda di %s è vuota." % Dialogo.NOMI[chi], Tema.MARE, 28)
	for p: String in sue:
		_perla(p, "Slega", func() -> void:
			Gioco.corde[chi].erase(p)
			corde(chi))
	var libere := Gioco.perle_libere()
	_paragrafo("Da legare:" if not libere.is_empty() else ("Nessuna perla libera." if not Gioco.perle.is_empty() else "Non hai ancora perle."), Tema.MARE, 28)
	for p: String in libere:
		_perla(p, "Lega", func() -> void:
			if Gioco.corde.get(chi, []).size() < 3:
				if not Gioco.corde.has(chi):
					Gioco.corde[chi] = []
				Gioco.corde[chi].append(p)
				Suoni.fx("mira")
			corde(chi))

func _perla(p: String, verbo: String, fa: Callable) -> void:
	var b := Tema.bottone("%s:  %s   (%s)" % [verbo, Gioco.PERLE[p].nome, Gioco.PERLE[p].testo], fa, 0, 66)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.mouse_filter = Control.MOUSE_FILTER_PASS
	b.add_theme_font_size_override("font_size", 25)
	_corpo.add_child(b)

func quaderno() -> void:
	_pulisci()
	var nodi := Gioco.storia != ""
	_paragrafo(Gioco.STORIE[Gioco.storia].quaderno if nodi else "Quaderno dei debiti di Nora", Tema.OTTONE, 34)
	if nodi:
		_paragrafo("Un nodo nero per quello che resta da fare, uno bianco per quello che è fatto.", Color("b9bbd6"), 24)
	elif Gioco.debiti.is_empty():
		_paragrafo("Pagina bianca. Strano, ma piacevole.")
	for d: Dictionary in Gioco.debiti:
		if nodi:
			_paragrafo(("○  " if d.get("fatto", false) else "●  ") + d.t, Color("f4ecd8") if d.get("fatto", false) else Color("aab0d0"), 26)
			continue
		_paragrafo(("✓  " if d.get("fatto", false) else "•  ") + d.t, Color("9fb0a0") if d.get("fatto", false) else Tema.CARTA, 26)
	_paragrafo("%s: %d" % [Gioco.cibo(), Gioco.brodi], Tema.MARE)

func salva() -> void:
	_pulisci()
	_paragrafo("Partita salvata." if Gioco.salva() else "Non riesco a salvare: controlla lo spazio sul telefono.", Tema.OTTONE, 34)
	_paragrafo("Il gioco salva da solo anche quando cambi zona.")

func opzioni() -> void:
	_pulisci()
	_paragrafo("Opzioni", Tema.OTTONE, 34)
	_cursore("Musica", "musica")
	_cursore("Effetti", "effetti")
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 12)
	g.add_theme_constant_override("v_separation", 12)
	_corpo.add_child(g)
	_giro(g, "Grafica", "qualita", ["leggera", "media", "alta"])
	_giro(g, "Fluidità", "fluidita", ["60 fps", "massima"])
	_giro(g, "Battaglie", "facile", ["normali", "più facili"])
	_giro(g, "Testo", "testo", ["lento", "normale", "subito"])
	_giro(g, "Scosse", "scossa", ["spente", "leggere", "piene"])
	_giro(g, "Lampi", "lampi", ["ridotti", "pieni"])
	_giro(g, "Mostra gli fps", "fps", ["no", "sì"])
	if int(Gioco.opzioni.fluidita) == 1:
		_paragrafo("Con la fluidità massima il telefono scalda e consuma di più.", Color("b9bbd6"), 24)

func _voce(nome: String) -> HBoxContainer:
	var h := HBoxContainer.new()
	var l := Tema.etichetta(nome)
	l.custom_minimum_size.x = 230
	h.add_child(l)
	_corpo.add_child(h)
	return h

func _cursore(nome: String, k: String) -> void:
	var s := HSlider.new()
	s.max_value = 1.0
	s.step = 0.05
	s.value = Gioco.opzioni[k]
	s.custom_minimum_size = Vector2(380, 64)
	s.add_theme_stylebox_override("slider", Tema.riquadro(Color("4a4f7c"), Color.TRANSPARENT, 7, 7))
	s.add_theme_stylebox_override("grabber_area", Tema.riquadro(Tema.OTTONE, Color.TRANSPARENT, 7, 7))
	s.add_theme_stylebox_override("grabber_area_highlight", Tema.riquadro(Tema.OTTONE, Color.TRANSPARENT, 7, 7))
	var pomo := GradientTexture2D.new()
	pomo.width = 44
	pomo.height = 44
	pomo.fill = GradientTexture2D.FILL_RADIAL
	pomo.fill_from = Vector2(0.5, 0.5)
	pomo.fill_to = Vector2(0.5, 0.0)
	pomo.gradient = Gradient.new()
	pomo.gradient.offsets = PackedFloat32Array([0.0, 0.88, 0.96])
	pomo.gradient.colors = PackedColorArray([Tema.CARTA, Tema.CARTA, Color(Tema.CARTA, 0)])
	for x in ["grabber", "grabber_highlight"]:
		s.add_theme_icon_override(x, pomo)
	s.value_changed.connect(func(v: float) -> void:
		Gioco.opzioni[k] = v
		Gioco.applica_opzioni())
	_voce(nome).add_child(s)

func _giro(dove: Control, nome: String, k: String, voci: Array) -> void:
	var b := Button.new()
	b.custom_minimum_size = Vector2(330, 70)
	b.text = "%s: %s" % [nome, voci[int(Gioco.opzioni[k])]]
	b.pressed.connect(func() -> void:
		Suoni.fx("tocco")
		var i := (int(Gioco.opzioni[k]) + 1) % voci.size()
		Gioco.opzioni[k] = (i == 1) if Gioco.opzioni[k] is bool else i
		b.text = "%s: %s" % [nome, voci[i]]
		Gioco.applica_opzioni())
	dove.add_child(b)
