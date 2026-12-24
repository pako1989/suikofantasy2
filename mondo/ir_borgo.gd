extends "res://mondo/bracciamare.gd"
## Bracciamare due anni prima: la mattina della partenza. Al posto del traghetto c'è il carro della sposa.

func _init() -> void:
	super()
	eroe = "iride15"

func costruisci() -> void:
	if pos == Vector2.ZERO:
		pos = Vector2(-12.0, 2.4)
	super()

func _buonanotte() -> void:
	c.zona = 44
	Arredi.tenda(c, Vector3(14.6, PONTE, -4.0), 2.1, 3.5, Color("4a7fb0"))
	c.blocca_tondo(Vector2(14.6, -4.0), 2.0)
	Arredi.tenda(c, Vector3(18.8, PONTE, -4.6), 1.9, 3.1, Color("d8604c"))
	c.blocca_tondo(Vector2(18.8, -4.6), 1.8)
	# la scala che scende sul fondo, e la strada che comincia
	for i in 5:
		c.scatola(Vector3(1.7, 0.1, 0.36), "assi", Arredi.LEGNO, Arredi.T(Vector3(20.0 + i * 0.3, PONTE - 0.05 - i * 0.13, 2.4), Vector3(0, PI / 2, 0)))
	Arredi.festone(c, Vector3(4.0, 3.9, -2.3), Vector3(16.0, 3.9, -2.3), 20, 0.7, false)

func _gente_giorno() -> void:
	persona("marosa", Vector2(-3.4, -0.6), recita.bind("ir_marosa"), "dx")
	persona("tazio", Vector2(11.5, 1.4), recita.bind("ir_tazio"), "giu")
	persona("nerina", Vector2(7.6, 3.6), recita.bind("ir_nerina"), "sx")
	persona("ottavio", Vector2(3.6, -1.0), recita.bind("ir_ottavio"), "giu")
	persona("costanzo", Vector2(15.6, -0.9), recita.bind("ir_costanzo"), "sx")
	persona("tessitrice", Vector2(-8.0, -0.8), recita.bind("ir_tessitrice"), "giu")
	persona("nomade", Vector2(-13.8, 5.4), recita.bind("ir_nomade"), "dx")
	persona("pepe", Vector2(1.6, 4.6), recita.bind("ir_pepe"), "sx")
	punto(Vector2(-0.6, -1.5), 1.6, "Guarda", recita.bind("ir_corda"), "", 2.4)
	for q: Array in [["nomade", 9.6, 5.6, "sx"], ["tessitrice", -5.6, 5.6, "dx"]]:
		metti(q[0], Vector2(q[1], q[2]), q[3])
		c.blocca_tondo(Vector2(q[1], q[2]), 0.4)
	# il baule dell'ambasciatore
	c.zona = 50
	c.scatola(Vector3(0.95, 0.55, 0.6), "assi", Color("7a4a34"), Arredi.T(Vector3(4.8, PONTE + 0.28, -1.5), Vector3(0, 0.2, 0)))
	for s: float in [-0.3, 0.3]:
		c.scatola(Vector3(0.08, 0.6, 0.64), "metallo", Color("e0b44c"), Arredi.T(Vector3(4.8, PONTE + 0.28, -1.5), Vector3(0, 0.2, 0)) * Arredi.T(Vector3(s, 0.01, 0)))
	c.blocca(Vector2(4.8, -1.5), Vector2(0.5, 0.34))
	# il carretto dei regali di nozze
	Arredi.carro(c, 6.6, 6.2, PONTE, 0.15)
	c.blocca(Vector2(6.6, 6.2), Vector2(1.3, 0.7))
	Arredi.festone(c, Vector3(5.2, 2.0, 6.0), Vector3(8.0, 2.0, 6.0), 8, 0.4, false)
	pentola(c, Vector3(0.2, PONTE, 5.0))
	c.blocca_tondo(Vector2(0.2, 5.0), 0.5)
	punto(Vector2(0.2, 5.0), 1.3, "Guarda", recita.bind("ir_pentola"), "", 1.2)
	# le lanterne bucate
	for i in 4:
		Arredi.lanterna(c, Vector3(16.6 + (i % 2) * 0.55, PONTE + 0.2, -0.6 + (i / 2) * 0.6))
	c.blocca(Vector2(16.9, -0.3), Vector2(0.6, 0.55))

static func pentola(k: Costruttore, p: Vector3, coperchio := true) -> void:
	k.cilindro(0.48, 0.38, 0.56, "metallo", Color("6a5a5c"), Arredi.T(p + Vector3(0, 0.3, 0)), 16)
	k.anello(0.44, 0.52, "metallo", Color("9a8478"), Arredi.T(p + Vector3(0, 0.58, 0)))
	for s: float in [-0.52, 0.52]:
		k.anello(0.06, 0.11, "metallo", Color("9a8478"), Arredi.T(p + Vector3(s, 0.42, 0), Vector3(PI / 2, 0, 0)))
	if coperchio:
		k.cilindro(0.1, 0.46, 0.12, "metallo", Color("84706c"), Arredi.T(p + Vector3(0, 0.65, 0)), 16)
		k.sfera(0.07, "metallo", Color("c8a060"), Arredi.T(p + Vector3(0, 0.75, 0)), 8)

func _arrivo() -> void:
	if sfondo:
		return
	Suoni.musica("bracciamare")
	if not Gioco.vale("ir_borgo_visto"):
		Gioco.segna("ir_borgo_visto")
		cartello("Bracciamare", "Due anni prima, la mattina della marea lunga")
		Gioco.dopo = "ir_inizio"

## Quando tutti e quattro hanno parlato con lei, la carovana può partire.
func segnala() -> void:
	if not Gioco.vale("ir_pronti") and Gioco.vale("ir_tazio ir_nerina ir_ottavio ir_costanzo"):
		Gioco.segna("ir_pronti")
		avviso("Ci siete tutti. Torna da Marosa")
