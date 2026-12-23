extends "res://mondo/santa_chiglia.gd"
## Il villaggio come sfondo: stessi muri e abitanti, niente comandi.

func _ready() -> void:
	testi = {}
	pos = Vector2(0, 7.4)
	Gioco.segni = {"arrivo": true, "cappellino": true}
	costruisci()
	c.posa(self)
	Gioco.segni = {}
	nora = metti("nora", pos, "su")
	set_process(false)

func _unhandled_input(_e: InputEvent) -> void:
	pass
