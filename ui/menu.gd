class_name MenuGioco
extends Control
## Pausa: quaderno dei debiti, salvataggio, opzioni.

var in_gioco := true
var _corpo: VBoxContainer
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
	p.custom_minimum_size = Vector2(1020, 640)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 26)
	p.add_child(h)
	var s := VBoxContainer.new()
	h.add_child(s)
	s.add_child(Tema.titolo("Pausa" if in_gioco else "Opzioni", 44, Tema.OTTONE))
	var voci: Array = [["Quaderno", quaderno], ["Salva", salva], ["Opzioni", opzioni], ["Torna al titolo", func() -> void:
		Gioco.salva()
		Gioco.vai("titolo")]] if in_gioco else []
	for x: Array in voci:
		s.add_child(Tema.bottone(x[0], x[1], 270, 78))
	var r := Tema.bottone("Riprendi" if in_gioco else "Chiudi", chiudi, 270, 78)
	s.add_child(r)
	_corpo = VBoxContainer.new()
	_corpo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(_corpo)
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
	for n in _corpo.get_children():
		_corpo.remove_child(n)
		n.queue_free()

func _paragrafo(t: String, col := Tema.CARTA, corpo := 28) -> void:
	var l := Tema.etichetta(t, corpo, col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_corpo.add_child(l)

func quaderno() -> void:
	_pulisci()
	_paragrafo("Quaderno dei debiti di Nora", Tema.OTTONE, 34)
	if Gioco.debiti.is_empty():
		_paragrafo("Pagina bianca. Strano, ma piacevole.")
	for d: Dictionary in Gioco.debiti:
		_paragrafo(("✓  " if d.get("fatto", false) else "•  ") + d.t, Color("9fb0a0") if d.get("fatto", false) else Tema.CARTA, 26)
	_paragrafo("Brodo di Orso: %d" % Gioco.brodi, Tema.MARE)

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
