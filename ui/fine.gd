extends Control
## Saluto alla fine di quello che c'è da giocare.

func _ready() -> void:
	theme = Tema.tema()
	set_anchors_preset(PRESET_FULL_RECT)
	var f := ColorRect.new()
	f.color = Color("0c1028")
	f.set_anchors_preset(PRESET_FULL_RECT)
	add_child(f)
	var c := CenterContainer.new()
	c.set_anchors_preset(PRESET_FULL_RECT)
	add_child(c)
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 14)
	c.add_child(v)
	var m := int(Gioco.secondi / 60.0)
	var aperti := Gioco.debiti.filter(func(d: Dictionary) -> bool: return not d.get("fatto", false)).size()
	var due := Gioco.vale("cap2")
	for r: Array in [["Capitolo %d" % (2 if due else 1), 34, Tema.OTTONE], ["Chi cammina sul fondo" if due else "Navi senza luci", 76, Tema.CARTA],
			["Fine del capitolo. La partita è salvata: continuerà da qui." if due else "Fine del capitolo. La partita è salvata.", 30, Tema.CARTA],
			["Tempo di gioco: %d minuti.  In viaggio con Nora: %d.  Lettere: %d." % [m, Gioco.gruppo.size() - 1, Gioco.lettere.size()], 26, Tema.MARE],
			["Debiti ancora aperti nel quaderno: %d." % aperti, 26, Tema.MARE]]:
		var l := Tema.titolo(r[0], r[1], r[2]) if r[1] > 30 else Tema.etichetta(r[0], r[1], r[2])
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(l)
	if not due:
		var avanti := Tema.bottone("Continua: capitolo 2", Gioco.capitolo_due, 420, 90)
		avanti.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		v.add_child(avanti)
		avanti.grab_focus.call_deferred()
	var b := Tema.bottone("Torna al titolo", func() -> void: Gioco.vai("titolo"), 360, 90)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(b)
	if due:
		b.grab_focus.call_deferred()
	Suoni.musica("notte")
