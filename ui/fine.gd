extends Control
## Saluto alla fine della prova.

func _ready() -> void:
	theme = Tema.tema()
	set_anchors_preset(PRESET_FULL_RECT)
	var f := ColorRect.new()
	f.color = Color("11122a")
	f.set_anchors_preset(PRESET_FULL_RECT)
	add_child(f)
	var c := CenterContainer.new()
	c.set_anchors_preset(PRESET_FULL_RECT)
	add_child(c)
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 18)
	c.add_child(v)
	var m := int(Gioco.secondi / 60.0)
	for r: Array in [["Fine della prova", 72, Tema.OTTONE], ["Undici minuti. Il mare non ha mai avuto fretta, prima.", 32, Tema.CARTA], ["Tempo di gioco: %d minuti.  Debiti ancora aperti: %d." % [m, Gioco.debiti.filter(func(d: Dictionary) -> bool: return not d.get("fatto", false)).size()], 28, Tema.MARE]]:
		var l := Tema.titolo(r[0], r[1], r[2]) if r[1] > 60 else Tema.etichetta(r[0], r[1], r[2])
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(l)
	var b := Tema.bottone("Torna al titolo", func() -> void: Gioco.vai("titolo"), 360, 90)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(b)
	b.grab_focus.call_deferred()
	Suoni.musica("notte")
