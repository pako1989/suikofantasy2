class_name MenuGioco
extends Control
## Pausa: quaderno dei debiti, salvataggio, opzioni.

var in_gioco := true
var _corpo: VBoxContainer
signal chiuso

func _init(gioco := true) -> void:
	in_gioco = gioco
	set_anchors_preset(Control.PRESET_FULL_RECT)
	process_mode = Node.PROCESS_MODE_ALWAYS

func _ready() -> void:
	var v := ColorRect.new()
	v.color = Color(0.05, 0.04, 0.1, 0.72)
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(v)
	var c := CenterContainer.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(c)
	var p := PanelContainer.new()
	p.custom_minimum_size = Vector2(1020, 640)
	c.add_child(p)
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

func chiudi() -> void:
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
	_giro("Grafica", "qualita", ["Leggera", "Media", "Alta"])
	_giro("Testo", "testo", ["Lento", "Normale", "Subito"])
	_giro("Battaglie", "facile", ["Normali", "Più facili"])
	_giro("Mostra gli fps", "fps", ["No", "Sì"])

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

func _giro(nome: String, k: String, voci: Array) -> void:
	var b := Button.new()
	b.custom_minimum_size = Vector2(380, 64)
	b.text = voci[int(Gioco.opzioni[k])]
	b.pressed.connect(func() -> void:
		Suoni.fx("tocco")
		var i := (int(Gioco.opzioni[k]) + 1) % voci.size()
		Gioco.opzioni[k] = (i == 1) if Gioco.opzioni[k] is bool else i
		b.text = voci[i]
		Gioco.applica_opzioni())
	_voce(nome).add_child(b)
