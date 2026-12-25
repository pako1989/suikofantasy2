extends Luogo
## Il ponte della Buonanotte, in mare di notte. Affollato, storto, con poche luci e molte voci.
## Tre notti diverse: la prima traversata, il varco fra le due rive e il ritorno.

enum {BORDO, VARCO, RITORNO, VOTO, DISCESA}
var notte := BORDO
var _fili: Node3D

var _giostra: Node3D

func quota(_x: float, _z: float) -> float:
	return 0.0

func costruisci() -> void:
	notte = DISCESA if Gioco.vale("c5") else VOTO if Gioco.vale("c4_voto") else RITORNO if Gioco.vale("c3_ritorno") else VARCO if Gioco.vale("c3_varco") else BORDO
	limiti = Rect2(-10.6, -2.2, 22.0, 5.6)
	limiti_cam = Rect2(-6.0, 0.2, 12.4, 1.8)
	cam_dist = 14.2
	if pos == Vector2.ZERO:
		pos = Vector2(1.2, 0.6)
	ambiente({"alto": Color("070b28"), "mezzo": Color("1a2656"), "basso": Color("43588e"), "sole_col": Color("d0dcff"), "sole": Vector3(-0.4, 0.32, -1), "stelle": 1.8, "ambiente": Color("8090d8"), "forza_ambiente": 0.6, "nebbia": Color("1e2c5c"), "luce": Color("a4b8ff"), "forza": 0.7, "angolo": Vector3(-44, -34, 0), "da": 30.0, "a": 160.0})
	var a := Costruttore.acqua(self, Costruttore.assi(-30, 34, 1.2, 260), Costruttore.assi(-20, 10, 1.2, 260), func(_x: float, _z: float) -> float: return -4.0, 3)
	(get_node("Acqua") as Node3D).position.y = -1.9
	a.set_shader_parameter("quota", -1.9)
	a.set_shader_parameter("cielo", Color("5a74c4"))
	a.set_shader_parameter("basso", Color("1a3a68"))
	a.set_shader_parameter("fondo", Color("0b1a40"))
	a.set_shader_parameter("schiuma", Color("a8bcec"))
	c.zona = 1
	c.scafo(30.0, 10.4, 3.6, -1.0, Color("a85a40"), Arredi.T(Vector3(0.4, -0.1, 0.5)))
	for i in 11:
		c.scatola(Vector3(23.4 - absf(i - 5) * 0.7, 0.16, 0.62), "assi", Arredi.LEGNO.darkened(fposmod(i * 0.37, 0.18)), Arredi.T(Vector3(0.4, -0.08, -2.7 + i * 0.64)))
	for s: float in [-3.0, 3.9]:
		c.scatola(Vector3(22.6, 0.12, 0.14), "legno", Arredi.TRAVE, Arredi.T(Vector3(0.4, 1.0 if s < 0 else 0.45, s)))
		for i in 16:
			c.scatola(Vector3(0.1, 1.0 if s < 0 else 0.45, 0.1), "legno", Arredi.TRAVE, Arredi.T(Vector3(-10.6 + i * 1.47, 0.5 if s < 0 else 0.22, s)))
	c.zona = 2
	# la cabina, dietro
	c.scatola(Vector3(5.6, 2.5, 1.8), "assi", Color("e8d8b4"), Arredi.T(Vector3(-4.6, 1.25, -4.0)))
	c.scatola(Vector3(6.2, 0.2, 2.4), "legno", Arredi.VERDE, Arredi.T(Vector3(-4.6, 2.6, -3.9)))
	for x: float in [-6.6, -5.3, -2.5]:
		Citta.finestra(c, Arredi.T(Vector3(x, 1.5, -3.1)), 0.7, 0.8, true, false, Arredi.VERDE, int(x * 10.0))
	Citta.porta(c, Arredi.T(Vector3(-3.9, 0.0, -3.1)), Color("3f6a78"), false)
	c.alone(Vector3(-4.6, 1.5, -2.7), 3.4, Color(1.0, 0.7, 0.36, 0.22))
	c.luce(Vector3(-4.6, 1.9, -1.9), Color("ffb868"), 1.5, 6.0)
	for x: float in [-7.5, -1.7]:   # gli spigoli di legno e la grondaia
		c.scatola(Vector3(0.16, 2.5, 0.16), "legno", Arredi.TRAVE, Arredi.T(Vector3(x + (0.1 if x < -5 else -0.1), 1.25, -3.08)))
	c.scatola(Vector3(5.7, 0.3, 0.1), "legno", Arredi.TRAVE, Arredi.T(Vector3(-4.6, 0.15, -3.08)))
	_attrezzi()
	insegna("La Buonanotte", Vector3(-4.6, 3.0, -2.75), 40)
	c.scatola(Vector3(2.6, 0.5, 0.06), "assi", Color("f1e6cc"), Arredi.T(Vector3(-4.6, 3.0, -2.8)))
	c.cilindro(0.5, 0.6, 3.6, "metallo", Color("c25a44"), Arredi.T(Vector3(-8.6, 2.6, -3.6), Vector3(0, 0, 0.08)), 14)
	c.cilindro(0.53, 0.53, 0.5, "metallo", Color("f1e6cc"), Arredi.T(Vector3(-8.7, 3.8, -3.6), Vector3(0, 0, 0.08)), 14)
	c.cilindro(0.17, 0.28, 11.0, "legno", Arredi.TRAVE, Arredi.T(Vector3(4.6, 5.4, -2.5), Vector3(0, 0, -0.05)), 10)
	c.scatola(Vector3(5.6, 0.16, 0.16), "legno", Arredi.TRAVE, Arredi.T(Vector3(4.8, 6.4, -2.4)))
	c.scatola(Vector3(5.0, 3.2, 0.06), "tela", Color("d8b890"), Arredi.T(Vector3(4.8, 4.7, -2.36)))
	c.scatola(Vector3(1.2, 1.0, 0.08), "tela", Color("7f90c8"), Arredi.T(Vector3(5.8, 4.4, -2.3), Vector3(0, 0, 0.1)))
	c.zona = 3
	for q: Array in [[7.6, -2.2, 0.7], [8.3, -2.4, 0.5]]:
		Arredi.cassa(c, q[0], q[1], 0.0, q[2], 0.2)
	Arredi.barile(c, -2.2, -2.3, 0.0)
	var p := Vector3(1.0, 0, -2.4)   # l'armadietto delle emergenze
	c.scatola(Vector3(1.0, 1.3, 0.5), "assi", Color("b0483c"), Arredi.T(p + Vector3(0, 0.65, 0)))
	c.scatola(Vector3(0.7, 0.16, 0.04), "tela", Color("f4ead2"), Arredi.T(p + Vector3(0, 1.0, 0.27)))
	c.blocca(Vector2(p.x, p.z), Vector2(0.5, 0.3))
	# la pentola: l'unico fuoco a bordo
	p = Vector3(-1.0, 0, 1.4)
	c.cilindro(0.4, 0.46, 0.4, "metallo", Color("4a4650"), Arredi.T(p + Vector3(0, 0.2, 0)), 12)
	c.scatola(Vector3(0.4, 0.2, 0.06), "brace", Color("ff8a3c"), Arredi.T(p + Vector3(0, 0.22, 0.44)))
	c.cilindro(0.46, 0.38, 0.5, "metallo", Color("8a8690"), Arredi.T(p + Vector3(0, 0.66, 0)), 12)
	c.alone(p + Vector3(0, 0.4, 0.6), 2.8, Color(1, 0.55, 0.25, 0.5))
	c.luce(p + Vector3(0, 1.2, 1.0), Color("ff9a50"), 2.4, 8.0)
	c.blocca_tondo(Vector2(p.x, p.z), 0.55)
	c.zona = 4
	if notte < RITORNO:
		_riva_lontana()
	if notte == VARCO:
		return _varco()
	if notte == RITORNO:
		return _ritorno()
	if notte == VOTO:
		return _voto()
	if notte == DISCESA:
		return _discesa()
	_gente()
	Suoni.musica("buonanotte")
	if not Gioco.vale("bordo_visto"):
		cartello("La Buonanotte", "In mare, più o meno")
		Gioco.dopo = "bordo_inizio"

## Quello che una nave vissuta si porta addosso: sartie, salvagenti, panni, cime.
func _attrezzi() -> void:
	var testa := Vector3(4.86, 9.4, -2.5)
	for s: float in [-1.0, 1.0]:   # le sartie, con le griselle per salire
		var piede: Array = []
		for i in 3:
			var q := Vector3(4.6 + s * (2.5 + i * 0.7), 1.0, -3.05)
			c.tratto(q, testa, 0.035, 0.03, "tela", Color("7a6a5c"), 4)
			piede.append(q)
		for j in 9:
			var k := 0.08 + j * 0.085
			c.tratto((piede[0] as Vector3).lerp(testa, k), (piede[2] as Vector3).lerp(testa, k), 0.022, 0.022, "tela", Color("8a7a68"), 4)
	for x: float in [-9.6, 2.6, 9.4]:   # i salvagenti appesi alla murata
		for i in 8:
			var a := i * TAU / 8.0
			var b := a + TAU / 8.0
			var m := Vector3(x, 0.62, -2.88)
			c.tratto(m + Vector3(cos(a), sin(a), 0) * 0.3, m + Vector3(cos(b), sin(b), 0) * 0.3, 0.085, 0.085, "tela", Color("f1e6cc") if i % 2 else Color("c8503c"), 6)
	Arredi.festone(c, Vector3(-1.6, 3.1, -2.9), Vector3(4.4, 4.2, -2.6), 7, 0.7, false)
	Arredi.festone(c, Vector3(5.0, 4.2, -2.6), Vector3(11.0, 2.3, -2.9), 7, 0.6, false)
	c.tratto(Vector3(11.0, 0.6, -2.95), Vector3(11.0, 2.4, -2.95), 0.06, 0.05, "legno", Arredi.TRAVE, 6)
	if Gioco.vale("ip_campana"):   # la campana del traghetto è tornata a casa
		for s: float in [-0.42, 0.42]:
			c.scatola(Vector3(0.1, 1.5, 0.1), "legno", Arredi.TRAVE, Arredi.T(Vector3(9.4 + s, 0.75, -2.5)))
		c.scatola(Vector3(1.1, 0.12, 0.14), "legno", Arredi.TRAVE, Arredi.T(Vector3(9.4, 1.55, -2.5)))
		c.cilindro(0.12, 0.27, 0.4, "metallo", Color("e6a83c"), Arredi.T(Vector3(9.4, 1.24, -2.5)), 14)
		c.anello(0.24, 0.31, "metallo", Color("f4c860"), Arredi.T(Vector3(9.4, 1.05, -2.5)))
		c.sfera(0.07, "metallo", Color("6a4a30"), Arredi.T(Vector3(9.4, 1.0, -2.5)), 8)
		preload("res://mondo/isola.gd").drappo(c, Vector3(10.4, 0.6, -2.95), 3.4, 0.62)
		punto(Vector2(9.4, -1.7), 1.4, "Guarda", recita.bind("ip_bordo"), "", 1.8)
	Arredi.lanterna(c, Vector3(4.6, 2.6, -2.1))
	c.luce(Vector3(4.6, 2.6, -1.2), Color("ffc070"), 1.3, 6.0)
	for q: Array in [[6.9, -2.45, 0.34], [-8.9, -2.3, 0.4]]:   # cime arrotolate
		for i in 3:
			c.cilindro(q[2] - i * 0.04, q[2] - i * 0.04, 0.09, "tela", Color("b89a70").darkened(i * 0.06), Arredi.T(Vector3(q[0], 0.05 + i * 0.09, q[1])), 12)

## Dalla parte della prua, una riva con le case spente.
func _riva_lontana() -> void:
	var g := RandomNumberGenerator.new()
	g.seed = 4
	var scuro := Color("0f1838")
	for i in 22:
		var x := 6.0 + i * 3.4
		var h := g.randf_range(1.6, 4.4)
		c.scatola(Vector3(g.randf_range(2.0, 3.6), h, 1.0), "tela", scuro, Arredi.T(Vector3(x, -1.8 + h * 0.5, -56.0 - g.randf() * 4.0)))
		c.cilindro(0.0, 1.9, 1.5, "tela", scuro, Arredi.T(Vector3(x, -1.8 + h + 0.7, -56.0)), 4)
	c.scatola(Vector3(84.0, 1.0, 5.0), "tela", scuro, Arredi.T(Vector3(42.0, -1.6, -56.0)))

func _gente() -> void:
	persona("oreste", Vector2(-9.6, -0.9), recita.bind("bordo_oreste"), "su")
	persona("gemma", Vector2(-6.6, -1.7), recita.bind("bordo_gemma"), "giu")
	persona("ada", Vector2(-7.2, 1.6), recita.bind("bordo_ada"), "dx")
	persona("nico", Vector2(-3.6, 0.2), recita.bind("bordo_nico"), "dx")
	persona("dragan", Vector2(-4.2, 2.8), recita.bind("bordo_dragan"), "dx")
	persona("sandro", Vector2(3.2, -1.7), recita.bind("bordo_sandro"), "giu")
	persona("lina", Vector2(2.2, 1.9), recita.bind("bordo_lina"), "sx")
	persona("ulisse", Vector2(6.0, -1.3), recita.bind("bordo_ulisse"), "giu")
	persona("iride", Vector2(5.6, 2.2), recita.bind("bordo_iride"), "sx")
	persona("rocco", Vector2(9.8, -0.6), recita.bind("bordo_rocco"), "dx")
	punto(Vector2(1.0, -2.0), 1.5, "Apri", recita.bind("bordo_scrigno"), "!bordo_scrigno", 1.7)
	for q: Array in [["pepe", -2.4, 0.4, "sx"], ["profugo", -1.9, 2.2, "sx"], ["profuga", 0.2, 1.0, "sx"], ["profuga", -9.4, 2.8, "dx"]]:
		var f := metti(q[0], Vector2(q[1], q[2]), q[3])
		c.blocca_tondo(Vector2(q[1], q[2]), 0.35)
		f.name = q[0]
	var b := metti("baccala", Vector2(8.6, 2.7), "sx", 0.8)
	b.suona("cappello" if Gioco.vale("reso") else "fermo")
	c.blocca_tondo(Vector2(8.6, 2.7), 0.35)
	punto(Vector2(8.6, 2.7), 1.7, "Saluta", func() -> void: await recita("bordo_baccala" if mancano() else "bordo_baccala_2"), "", 1.3)

## Fra una riva e l'altra: l'aria si sfilaccia e la lanterna si abbassa.
func _varco() -> void:
	persona("oreste", Vector2(-9.6, -0.9), recita.bind("varco_oreste"), "su")
	persona("gemma", Vector2(4.6, -1.5), recita.bind("varco_gemma"), "sx")
	persona("ada", Vector2(-7.2, 1.6), recita.bind("varco_ada"), "dx")
	persona("nico", Vector2(8.4, 1.6), recita.bind("varco_nico"), "dx")
	persona("dragan", Vector2(-4.2, 2.8), recita.bind("varco_dragan"), "dx")
	persona("sandro", Vector2(-3.0, -1.6), recita.bind("varco_sandro"), "giu")
	persona("lina", Vector2(2.2, 1.9), func() -> void: await recita("varco_ancora" if Gioco.vale("varco_provato") else "varco_lina"), "sx")
	persona("ulisse", Vector2(6.4, -1.4), recita.bind("varco_ulisse"), "giu")
	persona("iride", Vector2(5.4, 2.4), recita.bind("varco_iride"), "sx")
	persona("rocco", Vector2(9.8, -0.6), recita.bind("varco_rocco"), "dx")
	for q: Array in [["profugo", -1.9, 2.4, "dx"], ["profuga", -9.4, 2.8, "dx"]]:
		metti(q[0], Vector2(q[1], q[2]), q[3])
		c.blocca_tondo(Vector2(q[1], q[2]), 0.35)
	_fili = Node3D.new()
	add_child(_fili)
	if not Gioco.vale("varco"):
		var k := Costruttore.new()
		var g := RandomNumberGenerator.new()
		g.seed = 9
		for i in 26:   # capi di filo che scendono dal cielo e non toccano niente
			var a := Vector3(g.randf_range(-16, 18), g.randf_range(9, 15), g.randf_range(-16, -5))
			for j in 5:
				var b := a + Vector3(g.randf_range(-0.7, 0.7), -g.randf_range(1.0, 1.9), g.randf_range(-0.3, 0.3))
				k.tratto(a, b, 0.03, 0.03, "lume", Color("d8dcff") if i % 4 else Color("ffd97a"), 4)
				a = b
		k.posa(_fili)
	Suoni.musica("silenzio")
	if not Gioco.vale("varco_inizio"):
		cartello("Il varco", "Fra una riva e l'altra")
		Gioco.dopo = "varco_inizio"

func sfuma_fili() -> void:
	for n in _fili.get_children():
		n.queue_free()
	Suoni.fx("luce", 0.8)

## Il ritorno, con il paese a bordo.
func _ritorno() -> void:
	persona("delia", Vector2(-5.6, -1.6), recita.bind("rit_delia"), "giu")
	persona("elio", Vector2(9.8, 2.6), recita.bind("rit_elio"), "dx")
	persona("riparatore", Vector2(-9.4, 1.8), recita.bind("rit_teo"), "dx")
	persona("nives", Vector2(-7.6, -1.5), recita.bind("rit_nives"), "giu", "Parla", "", "dottoressa")
	persona("brando", Vector2(-1.0, -0.2), recita.bind("rit_brando"), "giu")
	persona("lina_la", Vector2(3.4, 2.6), recita.bind("rit_lina_la"), "dx")
	persona("lina", Vector2(5.0, 2.6), recita.bind("rit_lina"), "sx")
	persona("rocco", Vector2(-3.4, 2.6), recita.bind("rit_rocco"), "dx")
	persona("iride", Vector2(6.8, 1.0), recita.bind("rit_iride"), "dx")
	persona("ulisse", Vector2(3.0, -1.6), recita.bind("rit_ulisse"), "giu")
	persona("sandro", Vector2(10.4, -0.7), recita.bind("rit_sandro"), "dx")
	persona("cala", Vector2(7.6, -0.9), func() -> void: pass, "sx", "", "mai")
	for q: Array in [["pia", -2.6, 2.7, "sx"], ["nico", -4.6, 1.2, "dx"], ["abitante", -10.4, 0.2, "dx"], ["abitante_f", -6.4, 2.8, "dx"], ["abitante", 0.4, 2.9, "sx"], ["abitante_f", 1.4, 3.0, "sx"], ["profuga", -8.6, 0.4, "sx"]]:
		var f := metti(q[0], Vector2(q[1], q[2]), q[3])
		f.name = "%s%d" % [q[0], int(q[1] * 10)]
		c.blocca_tondo(Vector2(q[1], q[2]), 0.35)
	c.zona = 5
	for i in 9:   # le nove navi nere, in scia
		Arredi.nave_muta(c, Vector3(-64.0 + i * 5.6, -2.2, -26.0 - (i % 3) * 7.0), 8.0, 0.15)
	Suoni.musica("buonanotte")
	if not Gioco.vale("rit_inizio"):
		cartello("La Buonanotte", "Verso casa")
		Gioco.dopo = "rit_inizio"

## Il consiglio di bordo: quarantuno persone intorno a un barile.
func _voto() -> void:
	Arredi.barile(c, 2.6, 0.6, 0.0)
	Arredi.lanterna(c, Vector3(2.6, 1.3, 0.6))
	c.luce(Vector3(2.6, 2.2, 1.2), Color("ffc878"), 2.6, 9.0)
	var fila := [["lina", 1.4, -0.4, "dx"], ["cala", 1.0, 1.4, "dx"], ["mirta", 4.4, -1.2, "sx"], ["marosa", 5.6, -0.4, "sx"], ["iride", 6.4, 0.4, "sx"], ["nives", 4.6, 2.0, "sx"], ["rocco", 6.6, 2.2, "sx"], ["zita", 0.0, 2.4, "dx"], ["ulisse", -0.2, -1.4, "dx"], ["gemma", -2.4, -1.2, "dx"], ["tino", 3.4, -1.5, "giu"]]
	if Gioco.vale("sandro_dentro"):
		fila.append(["sandro", 3.2, 2.7, "su"])
	for q: Array in fila:
		persona(q[0], Vector2(q[1], q[2]), func() -> void: pass, q[3], "", "mai", "dottoressa" if q[0] == "nives" else "")
	for q: Array in [["dragan", -3.0, 0.2, "dx"], ["dragan_la", -3.6, 1.2, "dx"], ["oreste", -8.8, -0.9, "dx"], ["elio", -4.6, 2.6, "dx"], ["delia", -3.6, 2.8, "dx"], ["orso", 7.8, -1.2, "sx"], ["brando", 8.4, 0.6, "sx"], ["berto", 8.2, 2.6, "sx"], ["teo", -5.6, 0.2, "dx"], ["salaia", 9.6, 1.6, "sx"], ["abitante", -6.4, 2.0, "dx"], ["abitante_f", -7.2, 0.8, "dx"]]:
		var f := metti(q[0], Vector2(q[1], q[2]), q[3])
		f.name = "Voto_" + q[0]
	var b := metti("baccala", Vector2(2.6, 0.55), "dx", 0.7)
	b.position.y = 0.9
	b.suona("cappello")
	pos = Vector2(1.9, 1.5)
	cam_fissa = Vector2(2.6, 0.8)
	c.zona = 5
	for i in 6:   # le luci al largo
		c.sfera(0.3, "lume", Color("fff4d0"), Arredi.T(Vector3(-34.0 + i * 5.0, 1.0, -50.0)), 6)
		c.alone(Vector3(-34.0 + i * 5.0, 1.0, -49.0), 6.0, Color(1.0, 0.95, 0.8, 0.8))
		c.sfera(0.22, "lume", Color("ffb070"), Arredi.T(Vector3(6.0 + i * 5.0, 0.6, -50.0)), 6)
		c.alone(Vector3(6.0 + i * 5.0, 0.6, -49.0), 4.0, Color(1.0, 0.7, 0.4, 0.8))
	Suoni.musica("buonanotte")
	if not Gioco.vale("cv_fatto"):
		cartello("La Buonanotte", "Consiglio di bordo")
		Gioco.dopo = "cv_inizio"

## L'ultima notte: la nave gira in fondo a un imbuto d'acqua, e a bordo ognuno ha qualcosa di Nora.
func _discesa() -> void:
	(get_node("Acqua") as Node3D).position.y = -2.6
	Arredi.pareti_acqua(c, 26.0, 26.0, -19.0)
	Arredi.barile(c, 3.4, 0.4, 0.0)
	c.scatola(Vector3(0.5, 0.05, 0.36), "tela", Color("4f6f9a"), Arredi.T(Vector3(3.4, 1.0, 0.4), Vector3(0, 0.2, 0)))
	c.scatola(Vector3(0.44, 0.06, 0.32), "tela", Color("fbf4e2"), Arredi.T(Vector3(3.4, 1.03, 0.4), Vector3(0, 0.2, 0)))
	Arredi.lanterna(c, Vector3(3.7, 1.3, 0.1))
	c.luce(Vector3(3.6, 2.0, 1.0), Color("ffc878"), 2.4, 8.0)
	for q: Array in [["lina", 2.2, -0.7, "dx", "ds_lina"], ["ulisse", -9.4, -0.9, "su", "ds_ulisse"], ["iride", 8.4, 2.4, "sx", "ds_iride"], ["rocco", 9.8, -0.6, "sx", "ds_rocco"], ["cala", 6.0, -1.4, "giu", "ds_cala"], ["elio", -4.2, 2.7, "dx", "ds_elio"], ["delia", -2.4, 1.6, "dx", "ds_delia"], ["gemma", -6.0, -1.5, "giu", "ds_gemma"], ["dragan", 0.4, 2.7, "dx", "ds_dragan"], ["sandro", -3.4, -1.5, "giu", "ds_sandro"], ["teo", -8.2, 1.8, "dx", "ds_teo"], ["latta", -6.1, 2.7, "dx", "ds_latta"], ["diciassette", 5.6, 2.7, "sx", "ds_vecchio"]]:
		persona(q[0], Vector2(q[1], q[2]), recita.bind(q[4]), q[3])
	metti("dragan_la", Vector2(1.3, 2.9), "sx")
	c.blocca_tondo(Vector2(1.3, 2.9), 0.36)
	punto(Vector2(3.4, 1.1), 1.7, "Quaderno", recita.bind("ds_quaderno"), "ds_inizio", 1.7)
	_giostra = Node3D.new()
	add_child(_giostra)
	var k := Costruttore.new()
	for i in 34:   # la schiuma che gira intorno alla nave
		var a := i * 2.4
		var r := 15.0 + (i % 5) * 1.6
		var y := -1.6 + (i % 9) * 1.9
		k.tratto(Vector3(cos(a) * r, y, sin(a) * r), Vector3(cos(a + 0.3) * r, y + 0.5, sin(a + 0.3) * r), 0.04, 0.11, "biolume", Color("9ad8e4"), 5)
	k.posa(_giostra)
	Suoni.musica("silenzio")
	if not Gioco.vale("ds_inizio"):
		cartello("La Buonanotte", "Verso il fondo")
		Gioco.dopo = "ds_inizio"

func conta_voti() -> void:
	dialogo.nascondi()
	Gioco.segni.erase("voto_pieno")
	var n := ["mirta", "marosa", "nives", "rocco"].filter(func(x: String) -> bool: return Gioco.vale("voto_" + x)).size()
	if n >= 3:
		Gioco.segna("voto_pieno")
	for i in 5:
		Suoni.fx("gesso", 0.9 + i * 0.1)
		await get_tree().create_timer(0.22).timeout

## Dodici navi bianche davanti al varco, un faro acceso su ognuna.
func dodici_navi() -> void:
	dialogo.nascondi()
	Suoni.musica("silenzio")
	Suoni.fx("luce", 0.6)
	var k := Costruttore.new()
	var bianco := Color("f4f0e4")
	for i in 12:
		k.zona = i / 4
		var p := Vector3(0.6 + i * 2.75, -2.0, -21.0 - absf(i - 5.5) * 0.5)
		k.scafo(2.6, 1.5, 1.7, -1.0, bianco, Arredi.T(p + Vector3(0, 0.9, 0)))
		k.scatola(Vector3(2.4, 0.14, 1.52), "legno", Color("c8a050"), Arredi.T(p + Vector3(0, 1.5, 0)))
		k.cilindro(0.26, 0.42, 3.6, "intonaco", bianco, Arredi.T(p + Vector3(0, 3.0, 0)), 10)
		k.cilindro(0.34, 0.34, 0.6, "lume", Color("fff4d0"), Arredi.T(p + Vector3(0, 5.0, 0)), 10)
		k.cilindro(0.0, 0.46, 0.5, "metallo", Color("c25a44"), Arredi.T(p + Vector3(0, 5.55, 0)), 10)
		k.alone(p + Vector3(0, 5.0, 0.8), 4.4, Color(1.0, 0.95, 0.8, 0.9))
		k.alone(p + Vector3(0, 4.0, 2.0), 13.0, Color(1.0, 0.93, 0.75, 0.22))
	k.luce(Vector3(6.0, 4.0, 4.0), Color("fff4d8"), 5.0, 22.0)
	var navi := Node3D.new()
	add_child(navi)
	k.posa(navi)
	limiti_cam = Rect2(-6.0, 0.2, 22.0, 1.8)
	cam_fissa = Vector2(14.6, 0.8)
	cam_pitch = 9.0
	var w := get_tree().get_first_node_in_group("ambiente") as WorldEnvironment
	w.camera_attributes = null   # tutto a fuoco: si devono poter contare
	var e := w.environment
	create_tween().tween_property(e, "ambient_light_energy", 1.5, 1.6)
	for id: String in gente:
		gente[id].fig.verso = "su"
	nora.verso = "su"
	await get_tree().create_timer(1.8).timeout

func _process(dt: float) -> void:
	super(dt)
	cam.rotation.z = sin(Time.get_ticks_msec() * 0.0007) * 0.012   # la nave dondola
	if _giostra:
		_giostra.rotation.y += dt * 0.22
		cam.rotation.z += 0.035

## Da sola, più tardi, in cima alla nave.
func prua() -> void:
	dialogo.nascondi()
	await Gioco.velo(1.0, 0.8)
	for n in get_children():
		if n is Figura and n != nora:
			n.visible = false
	pos = Vector2(10.2, 0.6)
	nora.position = Vector3(pos.x, 0, pos.y)
	nora.verso = "su"
	limiti_cam = Rect2(-6.0, 0.2, 18.0, 1.8)
	cam_fissa = Vector2(11.0, 0.6)
	cam_pitch = 7.0
	for i in 40:
		_camera(1.0)
	Suoni.musica("silenzio")
	await Gioco.velo(0.0, 1.2)
	await _righe("prua")

func fine_capitolo() -> void:
	dialogo.chiudi()
	Gioco.dopo = ""
	Gioco.punto = Vector2.INF
	Gioco.salva()   # senza, "Continua" ripartiva da prima dell'ultima notte
	Gioco.vai("fine")
	await mai
