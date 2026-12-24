class_name StorieAParte
extends MenuGioco
## Dal titolo: le storie a parte, ognuna con il suo salvataggio. La partita di Nora non si tocca.

const PRESENTA := {
	"iride": "Iride ha quindici anni e parla con le mani. Oggi il mare si è ritirato, e una carovana deve attraversarne il fondo per portare una sposa al suo matrimonio. Prima che torni l'acqua.",
}
const VOLTI := {"iride": "iride15"}

func _init() -> void:
	super(false)

func contenuto(p: PanelContainer) -> void:
	p.custom_minimum_size = Vector2(1060, 0)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 18)
	p.add_child(v)
	v.add_child(Tema.titolo("Storie a parte", 44, Tema.OTTONE))
	var primo: Button
	for id: String in Gioco.STORIE:
		var s: Dictionary = Gioco.STORIE[id]
		var d := Gioco.salvataggio(s.salva)
		var avviso := Gioco.avviso_salva
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 24)
		v.add_child(h)
		var t := TextureRect.new()
		var a := AtlasTexture.new()
		a.atlas = load(Dialogo.volto(VOLTI[id]))
		a.region = Striscia.VOLTO
		t.texture = a
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.custom_minimum_size = Vector2(230, 230)
		t.size_flags_vertical = SIZE_SHRINK_CENTER
		t.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		h.add_child(t)
		var q := VBoxContainer.new()
		q.size_flags_horizontal = SIZE_EXPAND_FILL
		h.add_child(q)
		q.add_child(Tema.titolo(s.nome, 48))
		for r: Array in [[PRESENTA[id], 27, Tema.CARTA], ["Lunga circa un capitolo. Si può giocare anche senza conoscere la storia di Nora.", 24, Tema.MARE], [avviso, 24, Tema.OTTONE]]:
			if r[0] == "":
				continue
			var l := Tema.etichetta(r[0], r[1], r[2])
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			q.add_child(l)
		var b := HBoxContainer.new()
		q.add_child(b)
		if not d.is_empty():
			primo = Tema.bottone("Continua", _apri.bind(id, false), 260, 84)
			b.add_child(primo)
		var n := Tema.bottone("Comincia" if d.is_empty() else "Da capo", _chiedi.bind(id) if not d.is_empty() else _apri.bind(id, true), 260, 84)
		b.add_child(n)
		if primo == null:
			primo = n
	Gioco.avviso_salva = ""
	var c := Tema.bottone("Chiudi", chiudi, 240, 76)
	c.size_flags_horizontal = SIZE_SHRINK_END
	v.add_child(c)
	(primo if primo else c).grab_focus.call_deferred()

func _chiedi(id: String) -> void:
	get_parent().add_child(Conferma.new("Ricominciare da capo?", "Il salvataggio di questa storia verrà sostituito.", "Ricomincia", _apri.bind(id, true)))

func _apri(id: String, nuova: bool) -> void:
	Gioco.storia = id
	if nuova:
		Gioco.nuova()
	else:
		Gioco.continua()
