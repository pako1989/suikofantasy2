extends Luogo
## Schermata del titolo: Santa Chiglia al tramonto, con la camera che scivola piano.

func costruisci() -> void:
	pass

func _ready() -> void:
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
	var l := Tema.etichetta("Prova giocabile  %s" % ProjectSettings.get_setting("application/config/version"), 26)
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
	if not Gioco.salvataggio().is_empty():
		primo = Tema.bottone("Continua", Gioco.continua, 340, 84)
		b.add_child(primo)
	var n := Tema.bottone("Nuova partita", _nuova, 340, 84)
	b.add_child(n)
	b.add_child(Tema.bottone("Opzioni", func() -> void: ui.add_child(MenuGioco.new(false)), 340, 84))
	(primo if primo else n).grab_focus.call_deferred()
	Suoni.musica("villaggio")
	Gioco.applica_opzioni()

func _nuova() -> void:
	if Gioco.salvataggio().is_empty():
		return Gioco.nuova()
	var d := ConfirmationDialog.new()
	d.dialog_text = "Ricominciare da capo? Il salvataggio attuale verrà sostituito."
	d.ok_button_text = "Ricomincia"
	d.cancel_button_text = "Annulla"
	d.title = "Nuova partita"
	d.theme = Tema.tema()
	d.confirmed.connect(Gioco.nuova)
	add_child(d)
	d.popup_centered(Vector2i(820, 260))

func _process(_dt: float) -> void:
	var t := Time.get_ticks_msec() * 0.00006
	cam.position = Vector3(sin(t) * 3.0 - 1.5, 7.0, 21.5)
	cam.rotation = Vector3(deg_to_rad(-9.0), 0, 0)

func _unhandled_input(_e: InputEvent) -> void:
	pass
