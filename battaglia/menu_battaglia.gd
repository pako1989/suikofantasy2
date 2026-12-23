class_name MenuBattaglia
extends MenuGioco
## In battaglia non si salva: si può ricominciare o cambiare opzioni.

var b: Node

func _init() -> void:
	super(true)

func _ready() -> void:
	super()
	var colonna: VBoxContainer = _corpo.get_parent().get_child(0)
	for n in colonna.get_children():
		if n is Button and n.text == "Salva":
			n.text = "Ricomincia"
			for q in n.pressed.get_connections():
				n.pressed.disconnect(q.callable)
			n.pressed.connect(func() -> void: Gioco.vai("battaglia"))
