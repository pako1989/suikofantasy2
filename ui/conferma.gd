class_name Conferma
extends MenuGioco
## Domanda con due pulsanti grandi. Parte dal pulsante che non fa danni.

var _t: Array

func _init(domanda: String, spiega: String, si: String, fa: Callable) -> void:
	super(false)
	_t = [domanda, spiega, si, fa]

func contenuto(p: PanelContainer) -> void:
	p.custom_minimum_size = Vector2(760, 0)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 20)
	p.add_child(v)
	v.add_child(Tema.titolo(_t[0], 40, Tema.OTTONE))
	v.add_child(Tema.etichetta(_t[1]))
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_END
	v.add_child(h)
	var no := Tema.bottone("Annulla", chiudi, 240, 84)
	h.add_child(no)
	h.add_child(Tema.bottone(_t[2], func() -> void:
		chiudi()
		_t[3].call(), 240, 84))
	no.grab_focus.call_deferred()
