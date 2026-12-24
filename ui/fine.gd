extends Control
## Saluto alla fine di un capitolo e, dopo l'ultimo, di tutta la storia.

const TITOLI := ["Navi senza luci", "Chi cammina sul fondo", "Il posto in più", "Il conto delle vedove", "Il Nodo"]
const FINALI := {"capo": "Il taglio", "riva": "Una riva sola", "marea": "Dopo, dopo", "nodo": "Il nodo"}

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
	var n := 0
	for i in 5:
		if Gioco.vale("cap%d" % (i + 1)):
			n = i + 1
	n = maxi(n, 1)
	var finito := n == 5
	var righe := [["Capitolo %d" % n, 34, Tema.OTTONE], [TITOLI[n - 1], 76, Tema.CARTA], ["Fine del capitolo. La partita è salvata.", 30, Tema.CARTA]]
	if finito:
		var quale: String = "nodo"
		for x: String in FINALI:
			if Gioco.vale("esito_" + x):
				quale = x
		var visti := FINALI.keys().filter(func(x: String) -> bool: return Gioco.vale("visto_" + x)).size()
		righe = [["Fine" if quale == "nodo" else "Un finale", 34, Tema.OTTONE], [FINALI[quale], 76, Tema.CARTA],
			["Suikofantasy: L'Altra Riva. Grazie di aver aspettato la cena." if quale == "nodo" else "Il filo si può ancora riprendere in mano.", 30, Tema.CARTA], ["Finali visti: %d su %d. Si rileggono nel Diario." % [visti, FINALI.size()], 26, Tema.MARE]]
	righe.append_array([["Tempo di gioco: %d minuti.  In viaggio con Nora: %d.  Lettere: %d." % [m, Gioco.gruppo.size() - 1, Gioco.lettere.size()], 26, Tema.MARE],
		["Debiti ancora aperti nel quaderno: %d." % aperti, 26, Tema.MARE]])
	if Gioco.storia != "":
		var tavole := range(1, 5).filter(func(i: int) -> bool: return Gioco.vale("ir_tavola%d" % i)).size()
		righe = [["Fine", 34, Tema.OTTONE], [Gioco.STORIE[Gioco.storia].nome, 76, Tema.CARTA], ["Grazie di aver camminato sul fondo.", 30, Tema.CARTA],
			["Tempo di gioco: %d minuti.  Perle trovate: %d.  Tavole con le mani: %d su 4." % [m, Gioco.perle.size(), tavole], 26, Tema.MARE]]
	for r: Array in righe:
		var l := Tema.titolo(r[0], r[1], r[2]) if r[1] > 30 else Tema.etichetta(r[0], r[1], r[2])
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(l)
	if Gioco.storia == "":
		var avanti := Tema.bottone("Torna al nodo", Gioco.torna_al_nodo, 420, 90) if finito \
			else Tema.bottone("Continua: capitolo %d" % (n + 1), [Gioco.capitolo_due, Gioco.capitolo_tre, Gioco.capitolo_quattro, Gioco.capitolo_cinque][n - 1], 420, 90)
		avanti.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		v.add_child(avanti)
		avanti.grab_focus.call_deferred()
	var b := Tema.bottone("Torna al titolo", func() -> void: Gioco.vai("titolo"), 360, 90)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(b)
	if Gioco.storia != "":
		b.grab_focus.call_deferred()
	Suoni.musica("guscio" if Gioco.storia != "" else "nodo_finale" if finito else "notte")
