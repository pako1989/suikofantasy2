extends Luogo
## Schermata del titolo: Santa Chiglia al tramonto, con la camera che scivola piano.

func costruisci() -> void:
	pass

func _ready() -> void:
	salvabile = false   # dal titolo non c'è una partita da salvare
	Gioco.storia = ""
	Gioco.segni = {}
	var v: Node3D = load("res://ui/sfondo_titolo.gd").new()
	add_child(v)
	cam = Camera3D.new()
	cam.fov = 35.0
	cam.far = 400.0
	add_child(cam)
	ui = Tema.radice(5, self)
	var m := Tema.margine(ui)
	var c := Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_child(c)
	var t := VBoxContainer.new()
	t.position = Vector2(34, 26)
	t.add_theme_constant_override("separation", -14)
	c.add_child(t)
	t.add_child(Tema.titolo("Suikofantasy", 44, Tema.OTTONE))
	t.add_child(Tema.titolo("L'Altra Riva", 104))
	var l := Tema.etichetta("Cinque capitoli   ·   versione %s" % ProjectSettings.get_setting("application/config/version"), 26)
	l.add_theme_color_override("font_outline_color", Tema.INCHIOSTRO)
	l.add_theme_constant_override("outline_size", 8)
	t.add_child(l)
	var b := VBoxContainer.new()
	b.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	b.grow_vertical = Control.GROW_DIRECTION_BEGIN
	b.offset_left = 34
	b.offset_bottom = -24
	c.add_child(b)
	var primo: Button
	var c_e := not Gioco.salvataggio().is_empty()
	if Gioco.avviso_salva != "":
		var av := Tema.etichetta(Gioco.avviso_salva, 26, Tema.OTTONE)
		av.add_theme_color_override("font_outline_color", Tema.INCHIOSTRO)
		av.add_theme_constant_override("outline_size", 8)
		b.add_child(av)
	if c_e:
		primo = Tema.bottone("Continua", Gioco.continua, 340, 76)
		b.add_child(primo)
	var n := Tema.bottone("Nuova partita", _nuova, 340, 76)
	b.add_child(n)
	b.add_child(Tema.bottone("Storie a parte", _storie, 340, 76))
	b.add_child(Tema.bottone("La storia fin qui", Gioco.introduzione.bind("titolo"), 340, 76))
	b.add_child(Tema.bottone("Opzioni", func() -> void: ui.add_child(MenuGioco.new(false)), 340, 76))
	(primo if primo else n).grab_focus.call_deferred()
	Suoni.musica("villaggio")
	Gioco.applica_opzioni()

func _nuova() -> void:
	if Gioco.salvataggio().is_empty():
		return Gioco.nuova()
	ui.add_child(Conferma.new("Ricominciare da capo?", "Il salvataggio attuale verrà sostituito.", "Ricomincia", Gioco.nuova))

## Le storie a parte: non servono i capitoli già giocati, e ognuna ha il suo salvataggio.
func _storie() -> void:
	ui.add_child(StorieAParte.new())

func _notification(cosa: int) -> void:
	# "indietro" sul titolo chiude il gioco, se non c'è una finestra aperta
	if cosa == NOTIFICATION_WM_GO_BACK_REQUEST and ui and not ui.get_children().any(func(n: Node) -> bool: return n is MenuGioco or n is StorieAParte):
		get_tree().quit()

func _process(_dt: float) -> void:
	var t := Time.get_ticks_msec() * 0.00006
	cam.position = Vector3(sin(t) * 3.0 - 1.5, 7.0, 21.5)
	cam.rotation = Vector3(deg_to_rad(-9.0), 0, 0)

func _unhandled_input(_e: InputEvent) -> void:
	pass
