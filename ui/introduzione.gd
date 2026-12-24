extends Node3D
## I racconti a quadri (Gioco.RACCONTI), da toccare o da saltare: "inizio" è il legame con il primo Suikofantasy,
## gli altri stanno fra un capitolo e l'altro. Si rivedono dal titolo e dal Diario. Alla fine si va in Gioco.dopo_intro.

const TESTI := {
	"marca": ["Molto più a nord, stretta fra due grandi potenze, c'è una terra chiamata Marca. Diciotto anni fa, di notte, la illuminavano gli ecoliti: cristalli che fanno luce e muovono le macchine."],
	"torre": ["In quei giorni un ragazzo con la sciarpa rossa, Aren Solvane, sognava ogni notte una torre bianca e una campana.",
		"Partì per cercarla. Con lui c'erano una guaritrice, un gigante che cucinava, un bambino di latta e molti altri. Che cosa trovarono lassù, ognuno lo racconta a modo suo."],
	"muro": ["Intanto una bambina disegnava quadratini gialli su un muro, col gesso. Aveva sei anni e tre quarti, e ci teneva ai tre quarti.", "Si chiamava Lina."],
	"carta": ["Sono passati diciotto anni. Siamo molto più a sud, dove la terra finisce e cominciano le Secche.",
		"Fin quaggiù, di Aren e della torre è arrivata solo una storia da raccontare ai bambini. Qui comanda il mare."],
	"chiglia": ["Due volte al mese l'acqua si ritira per un giorno intero e il fondale diventa terra. C'è chi scende a cercare quello che il mare ha preso, per ridarlo a chi l'ha perso.",
		"Nora lo fa di mestiere. Con lei c'è una cartografa venuta dalla Marca, che riempie i margini delle mappe di quadratini gialli. Non sa più perché."],
	"pentole": ["Quella sera, a Santa Chiglia, si rimisero a posto trentuno cucine.",
		"Nella confusione tre famiglie si scambiarono la pentola. Quando se ne accorsero, decisero di tenersi quella sbagliata: il sugo veniva più buono."],
	"fari": ["Più a levante, a Lanterna Prima, non dormì nessuno. Con tutta quella luce non era una novità.",
		"Ma in cima al faro l'olio fu cambiato tre volte. Di solito, per una notte, ne basta una."],
	"asciutto": ["Il mare doveva tornare prima dell'alba. Mirta lo aspettò sul molo con il remo sulle ginocchia, perché ai ritardatari bisogna dire qualcosa.",
		"Non tornò. La strada sul fondo rimase asciutta, e andava avanti."],
	"sedie": ["Quella notte, a Santa Chiglia, Zita mise fuori due sedie. Lo faceva da trentun anni. Stavolta però ne andò a prendere altre sei.",
		"Tino restò sul molo a rifare il nodo doppio, finché non gli venne. Gli venne al contrario, ma teneva."],
	"foglio": ["Ogni carta finisce dove finisce il foglio. Quella di Lina finiva a due dita da una riva che nessuno aveva mai disegnato.",
		"Lei ci incollò un foglio bianco, aspettò che asciugasse, e in alto scrisse: «Seguito»."],
	"riva": ["La Buonanotte andava avanti piano, con una lanterna sola. Davanti c'era un paese con tutte le finestre spente.",
		"Dietro una di quelle finestre, a quell'ora, qualcuno stava apparecchiando."],
	"timbro": ["A Lanterna Prima, quella notte, un impiegato timbrò quattrocento fogli. A metà finì l'inchiostro rosso, e andò avanti con il sugo.",
		"Su ogni foglio c'era posto per un numero. Per il nome c'era una riga sola, piccola, in fondo."],
	"forno": ["A Santa Chiglia Orso accese il forno alle tre. Nessuno sapeva dirgli quanti sarebbero tornati, e lui non lo aveva chiesto.",
		"Impastò per quaranta. Poi ci pensò un momento, e andò a svegliare i vicini per farsi prestare altre sei madie."],
	"flotte": ["Al largo, intanto, tre flotte si erano accorte della stessa cosa: il mare aveva uno strappo.",
		"Ognuna mandò un messaggio alle altre due, per dire di andarsene. I tre messaggi si incrociarono a metà strada, e per la fretta si scontrarono."],
}
## Quadri girati in un luogo del gioco: quale, con quali segni, chi si vede. Gli altri li costruisce una funzione con il loro nome.
const NEI_LUOGHI := {
	"chiglia": {"luogo": "santa_chiglia", "segni": ["arrivo", "cappellino"], "figure": [["nora", 0.0, 7.4, "dx"], ["lina", 1.5, 7.6, "sx"]], "senza": ["lina"]},
	"pentole": {"luogo": "santa_chiglia", "segni": ["arrivo", "cappellino", "reso", "tecla", "cena"], "figure": [["mirta", 6.0, 0.7, "sx"]], "senza": ["mirta"], "carri": true},
	"fari": {"luogo": "lanterna", "segni": ["lanterna_vista"], "figure": [], "senza": []},
	"asciutto": {"luogo": "strada", "segni": [], "figure": [], "senza": ["ufficiale"]},
	"sedie": {"luogo": "santa_chiglia", "segni": ["arrivo", "cappellino", "reso", "campana"], "figure": [["zita", -7.4, 2.2, "sx"], ["tino", -2.0, 6.6, "giu"]], "senza": ["zita", "tino"], "sedie": true},
	"forno": {"luogo": "santa_chiglia", "segni": ["arrivo", "cappellino", "reso", "campana", "dormito"], "figure": [["orso", 3.4, -2.0, "sx"]], "senza": ["orso", "lina", "ulisse", "mirta", "berto", "soldato", "zita"], "forno": true},
	"riva": {"luogo": "ponteluce", "segni": ["p_arrivo"], "figure": [], "senza": []},
}
## Per ogni quadro: da dove a dove va la camera e che cosa guarda.
const CAMERA := {
	"marca": [Vector3(-3.0, 9.4, 19.0), Vector3(1.2, 7.4, 15.5), Vector3(0, 0.6, -9)],
	"torre": [Vector3(1.4, 1.5, 11.6), Vector3(-0.4, 1.4, 9.4), Vector3(0, 4.4, -30)],
	"muro": [Vector3(2.0, 1.9, 8.2), Vector3(0.6, 1.7, 6.6), Vector3(0.1, 0.72, 0)],
	"pentole": [Vector3(7.5, 4.6, 17.0), Vector3(2.0, 4.0, 14.6), Vector3(0.6, 1.4, 0)],
	"fari": [Vector3(-6.0, 3.0, 17.0), Vector3(-1.0, 4.0, 14.0), Vector3(0, 21.0, -34)],
	"asciutto": [Vector3(-9.0, 2.2, 8.0), Vector3(-5.0, 1.6, 6.4), Vector3(6.0, 1.4, -8)],
	"sedie": [Vector3(-3.0, 4.4, 15.0), Vector3(-6.0, 3.4, 12.6), Vector3(-7.0, 1.0, 0)],
	"timbro": [Vector3(-2.4, 2.6, 3.4), Vector3(1.2, 2.2, 2.9), Vector3(0.2, 0.2, -0.3)],
	"forno": [Vector3(-3.0, 3.4, 12.6), Vector3(1.0, 2.8, 9.0), Vector3(2.6, 1.2, -4)],
	"flotte": [Vector3(-9.0, 5.0, 15.0), Vector3(6.0, 3.6, 12.0), Vector3(0, 3.4, -20)],
	"foglio": [Vector3(-1.5, 3.6, 3.0), Vector3(1.1, 3.0, 2.5), Vector3(0.5, 0, -0.1)],
	"riva": [Vector3(-12.0, 6.0, 26.0), Vector3(0.0, 4.6, 20.0), Vector3(5.0, 2.6, -6)],
	"chiglia": [Vector3(-3.0, 6.6, 20.5), Vector3(4.0, 5.2, 18.0), Vector3(3.0, 0.2, 0)],
}
const T := 16.0
var cam: Camera3D
var ui: Control
var quadro: Node3D
var c: Costruttore
var _nero: ColorRect
var _testo: Label
var _avanti: Label
var _carta: Control
var _scrive: Tween
var _corsa: Tween
var _finita := false
signal toccato

func _ready() -> void:
	cam = Camera3D.new()
	cam.fov = 42.0
	cam.far = 500.0
	add_child(cam)
	ui = Tema.radice(5, self)
	ui.mouse_filter = Control.MOUSE_FILTER_STOP
	ui.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			avanti())
	_carta = load("res://ui/carta_secche.gd").new()
	_carta.visible = false
	ui.add_child(_carta)
	_nero = ColorRect.new()
	_nero.color = Color("07081a")
	_nero.set_anchors_preset(Control.PRESET_FULL_RECT)
	_nero.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(_nero)
	_fascia()
	var m := Tema.margine(ui)
	var salta := Tema.bottone("Salta", salta_tutto, 170, 72)
	salta.size_flags_horizontal = Control.SIZE_SHRINK_END
	salta.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	salta.focus_mode = Control.FOCUS_NONE
	m.add_child(salta)
	_racconta()

func _fascia() -> void:
	var f := PanelContainer.new()
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.03, 0.03, 0.09, 0.82)
	s.border_color = Tema.OTTONE
	s.border_width_top = 2
	f.add_theme_stylebox_override("panel", s)
	f.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	f.offset_top = -186
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(f)
	_testo = Tema.etichetta("", 34)
	_testo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_testo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_testo.set_anchors_preset(Control.PRESET_FULL_RECT)
	_testo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var dentro := MarginContainer.new()
	dentro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for q in ["left", "right"]:
		dentro.add_theme_constant_override("margin_" + q, 120)
	dentro.add_child(_testo)
	f.add_child(dentro)
	_avanti = Tema.etichetta("▼", 28, Tema.OTTONE)
	_avanti.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	_avanti.position += Vector2(-90, -30)
	_avanti.visible = false
	ui.add_child(_avanti)

# --- racconto ------------------------------------------------------------------

func _racconta() -> void:
	Suoni.musica(Gioco.RACCONTI[Gioco.racconto].musica)
	for q: String in Gioco.RACCONTI[Gioco.racconto].quadri:
		await mostra(q)
		for t: String in TESTI[q]:
			await _riga(t)
		if _finita:
			return
	salta_tutto()

## Cambia quadro al buio: si costruisce un ambiente alla volta, così il telefono non ne tiene cinque in memoria.
func mostra(q: String) -> void:
	_testo.text = ""
	if quadro or _carta.visible:
		await _buio(1.0, 0.5)
	if quadro:
		quadro.queue_free()
		quadro = null
		await get_tree().process_frame
	_carta.visible = q == "carta"
	if _carta.visible:
		_carta.viaggia()
	else:
		if NEI_LUOGHI.has(q):
			_nel_luogo(NEI_LUOGHI[q])
		else:
			quadro = Node3D.new()
			add_child(quadro)
			c = Costruttore.new()
			call("_" + q)
			c.posa(quadro)
		_carrello(CAMERA[q])
		await get_tree().process_frame
	await _buio(0.0, 0.9)

## Un luogo del gioco come fondale: stessi muri e abitanti, niente comandi. La partita in corso non si tocca.
func _nel_luogo(q: Dictionary) -> void:
	var prima := [Gioco.segni, Gioco.dopo]
	Gioco.segni = {}
	for x: String in q.segni:
		Gioco.segna(x)
	var l: Luogo = load(Gioco.SCENE[q.luogo]).instantiate()
	l.sfondo = true
	quadro = l
	add_child(l)
	for id: String in q.senza:
		l.gente[id].fig.visible = false
	for f: Array in q.figure:
		l.metti(f[0], Vector2(f[1], f[2]), f[3])
	Gioco.segni = prima[0]
	Gioco.dopo = prima[1]
	Suoni.musica(Gioco.RACCONTI[Gioco.racconto].musica)
	if q.has("carri"):
		c = Costruttore.new()
		Arredi.carro(c, 8.6, 1.6, 0.15, 0.3)
		for p: Array in [[4.0, 3.6, 0.3], [4.9, 3.9, 1.4], [-2.6, 4.4, -0.6]]:
			Arredi.sedia(c, Arredi.T(Vector3(p[0], 0.15, p[1]), Vector3(0, p[2], 0)))
		Arredi.cassa(c, 5.9, 4.0, 0.15, 0.7, 0.4)
		c.posa(l)

	if q.has("forno"):
		c = Costruttore.new()
		c.scatola(Vector3(1.3, 0.9, 0.1), "brace", Color("ff9a40"), Arredi.T(Vector3(4.6, 1.0, -2.5)))
		c.alone(Vector3(4.6, 1.2, -1.6), 5.0, Color(1.0, 0.6, 0.3, 0.7))
		c.luce(Vector3(4.2, 1.6, -0.6), Color("ffa050"), 4.0, 9.0)
		for i in 12:
			c.forma(Arredi._uovo(), "sabbia", Color("cf8f46"), Arredi.T(Vector3(0.6 + (i % 6) * 0.42, 0.75 + 0.2 * (i / 6), -0.6)))
		c.scatola(Vector3(3.0, 0.1, 0.8), "assi", Arredi.LEGNO, Arredi.T(Vector3(1.6, 0.6, -0.6)))
		c.posa(l)
	if q.has("sedie"):
		c = Costruttore.new()
		for i in 8:
			Arredi.sedia(c, Arredi.T(Vector3(-10.4 + i * 0.95, 0.15, 3.4 + 0.12 * (i % 3)), Vector3(0, 0.12 * (i % 3 - 1), 0)))
		c.posa(l)

func _carrello(k: Array) -> void:
	if _corsa:
		_corsa.kill()
	var passo := func(x: float) -> void: cam.look_at_from_position(k[0].lerp(k[1], x), k[2])
	passo.call(0.0)
	_corsa = create_tween()
	_corsa.tween_method(passo, 0.0, 1.0, T).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _buio(a: float, t: float) -> void:
	var w := create_tween()
	w.tween_property(_nero, "color:a", a, t)
	await w.finished

func _riga(t: String) -> void:
	_testo.text = t
	_testo.visible_ratio = 0.0
	_scrive = create_tween()
	_scrive.tween_property(_testo, "visible_ratio", 1.0, t.length() / [40.0, 70.0, 9999.0][int(Gioco.opzioni.testo)])
	await _scrive.finished
	_avanti.visible = true
	await toccato
	_avanti.visible = false

## Un tocco completa la riga, il successivo va avanti.
func avanti() -> void:
	if _finita:
		return
	if _scrive and _scrive.is_running():
		_scrive.custom_step(99.0)
	elif _avanti.visible:
		Suoni.fx("pagina", 1.0, 0.5)
		toccato.emit()

func salta_tutto() -> void:
	if _finita or Gioco.in_cambio:
		return
	_finita = true
	Gioco.vai(Gioco.dopo_intro, Gioco.punto_intro)

func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("conferma"):
		avanti()
	elif e.is_action_pressed("ui_cancel"):
		salta_tutto()

func _notification(cosa: int) -> void:
	if cosa == NOTIFICATION_WM_GO_BACK_REQUEST:
		salta_tutto()

func _process(_dt: float) -> void:
	_avanti.modulate.a = 0.6 + 0.4 * sin(Time.get_ticks_msec() * 0.006)

# --- quadri --------------------------------------------------------------------

func _figura(id: String, p: Vector3, verso: String, scala := 1.0) -> Figura:
	var f := Figura.crea(id, scala)
	f.verso = verso
	f.position = p
	quadro.add_child(f)
	return f

## Ecolite: un cristallo a punta che fa luce.
func _cristallo(p: Vector3, h: float, col: Color, seme: int) -> void:
	for i in 4:
		var a := seme * 1.3 + i * 1.7
		var k := h * (1.0 if i == 0 else 0.35 + 0.12 * i)
		var o := Costruttore.xf(p + Vector3(cos(a), 0, sin(a)) * (0.0 if i == 0 else h * 0.2), Vector3(cos(a) * 0.3, 0, -sin(a) * 0.3) if i else Vector3.ZERO)
		c.cilindro(h * 0.11, h * 0.09, k * 0.72, "biolume", col, o * Costruttore.xf(Vector3(0, k * 0.36, 0)), 6)
		c.cilindro(0.0, h * 0.11, k * 0.28, "biolume", col.lightened(0.35), o * Costruttore.xf(Vector3(0, k * 0.86, 0)), 6)
	c.alone(p + Vector3(0, h * 0.5, 0.3), h * 3.4, Color(col, 0.55))

func _marca() -> void:
	Costruttore.ambiente(quadro, {"alto": Color("0a0f30"), "mezzo": Color("1c2c60"), "basso": Color("4a5c9c"), "sole_col": Color("c8d4ff"), "sole": Vector3(0.42, 0.42, -1), "stelle": 1.2, "ambiente": Color("7888d0"), "forza_ambiente": 0.6, "nebbia": Color("2a3a74"), "luce": Color("9db4ff"), "forza": 0.7, "angolo": Vector3(-40, -30, 0), "da": 20.0, "a": 95.0})
	var n := FastNoiseLite.new()
	n.seed = 21
	n.frequency = 0.05
	var quota := func(x: float, z: float) -> float:
		var valle := smoothstep(5.0, 24.0, absf(x) - z * 0.15)
		return valle * (6.0 + n.get_noise_2d(x, z) * 7.0) + smoothstep(-12.0, -46.0, z) * (12.0 + n.get_noise_2d(x * 1.4, z) * 16.0) + n.get_noise_2d(x * 3.0, z * 3.0) * 0.3
	Costruttore.distesa(quadro, Costruttore.assi(-26, 26, 0.9, 90), Costruttore.assi(-50, 16, 0.9, 40), quota, func(x: float, z: float, y: float) -> Color:
		return Color("4f6a58").lerp(Color("7a7c92"), smoothstep(3.0, 9.0, y)).darkened(0.12 * absf(n.get_noise_2d(x * 5.0, z * 5.0))), "sabbia", 4)
	var muri := [Color("e8dcc8"), Color("d8c8b4"), Color("f0e2cc")]
	for i in 13:
		c.zona = 1 + i / 5
		var s := -1.0 if i % 2 else 1.0
		var p := Vector3(s * (3.4 + (i * 5 % 4) * 1.5), 0, 4.0 - i * 1.9)
		p.y = quota.call(p.x, p.z) - 0.2
		Arredi.torre(c, p, 2.4 + (i % 3) * 0.4, 2.2 + (i * 7 % 4) * 0.7, muri[i % 3], -s * 0.25, i, false)
	# la strada in mezzo al paese, segnata dai lampioni di ecolite
	c.zona = 5
	for i in 9:
		var z := 8.0 - i * 3.0
		for s: float in [-1.0, 1.0]:
			var p := Vector3(s * 1.7, quota.call(s * 1.7, z), z)
			c.cilindro(0.05, 0.08, 1.7, "metallo", Arredi.FERRO, Costruttore.xf(p + Vector3(0, 0.85, 0)), 6)
			_cristallo(p + Vector3(0, 1.7, 0), 0.42, Color("ffd27a") if i % 3 else Color("3ab4e0"), i)
	# l'ingresso della miniera, in fondo, con i cristalli che spuntano dalla montagna
	var b := Vector3(0, quota.call(0.0, -21.0), -21.0)
	c.zona = 6
	for i in 9:
		var a := PI * i / 8.0
		c.roccia(b + Vector3(cos(a) * 3.4, sin(a) * 3.8, 0), 1.5, Color("5c6078"), i)
	c.scatola(Vector3(5.4, 3.6, 0.3), "legno", Color("0c0e20"), Costruttore.xf(b + Vector3(0, 1.4, -0.6)))
	for s: float in [-1.0, 1.0]:
		c.scatola(Vector3(0.36, 3.6, 0.4), "legno", Arredi.TRAVE, Costruttore.xf(b + Vector3(s * 2.0, 1.6, 0.6)))
	c.scatola(Vector3(4.8, 0.4, 0.5), "legno", Arredi.TRAVE, Costruttore.xf(b + Vector3(0, 3.4, 0.6)))
	for q: Array in [[-6.0, -20.0, 3.4], [5.4, -19.0, 2.6], [8.6, -23.0, 4.4], [-10.0, -25.0, 4.0], [0.6, -21.4, 1.8], [-1.2, -21.2, 1.3], [13.0, -14.0, 2.4], [-12.6, -12.0, 2.2]]:
		_cristallo(Vector3(q[0], quota.call(q[0], q[1]) - 0.3, q[1]), q[2], Color("2ea4d8") if int(q[0]) % 2 else Color("5a78e8"), int(q[0]))
	c.luce(Vector3(0, 3.0, -17.5), Color("7adcff"), 4.0, 12.0)
	c.luce(Vector3(0, 2.4, 3.0), Color("ffcf8a"), 2.6, 9.0)
	c.luce(Vector3(0, 2.4, -6.0), Color("ffcf8a"), 2.6, 9.0)
	Arredi.polvere(quadro, Vector3(12, 4, 14), Vector3(0, 3, 0), Color(0.6, 0.9, 1, 0.7), 60)

func _torre() -> void:
	Costruttore.ambiente(quadro, {"alto": Color("070a26"), "mezzo": Color("2a2a68"), "basso": Color("a06a94"), "sole_col": Color("8a7cc0"), "sole": Vector3(-0.62, 0.36, -1), "stelle": 1.8, "ambiente": Color("8a86d0"), "forza_ambiente": 0.62, "nebbia": Color("7a5a90"), "luce": Color("fff4f0"), "forza": 2.4, "angolo": Vector3(-24, 28, 0), "da": 24.0, "a": 210.0, "densita": 0.55})
	var n := FastNoiseLite.new()
	n.seed = 4
	n.frequency = 0.045
	var quota := func(x: float, z: float) -> float:
		return -16.0 * smoothstep(-2.0, -7.0, z) - 2.4 * smoothstep(5.0, 10.0, absf(x)) + n.get_noise_2d(x * 2.0, z * 2.0) * (0.12 + 5.0 * smoothstep(-5.0, -30.0, z))
	Costruttore.distesa(quadro, Costruttore.assi(-20, 20, 0.7, 160), Costruttore.assi(-26, 14, 0.7, 160), quota, func(x: float, z: float, _y: float) -> Color:
		return Color("54608a").lerp(Color("6a5a8c"), 0.5 + n.get_noise_2d(x * 4.0, z * 4.0)), "sabbia", 4)
	# la torre bianca: tre fusti che si stringono, un anello di colonne e la campana
	var b := Vector3(0, -12, -80)
	var bianco := Color("f6f2ff")
	c.zona = 1
	c.cilindro(9.0, 16.0, 12.0, "roccia", Color("6a6490"), Costruttore.xf(b), 14)
	for q: Array in [[4.4, 5.6, 17.0, 13.0], [3.5, 4.2, 14.0, 28.0], [2.8, 3.3, 8.0, 38.6]]:
		c.cilindro(q[0], q[1], q[2], "pietra", bianco, Costruttore.xf(b + Vector3(0, q[3], 0)), 20)
		c.cilindro(q[0] + 0.7, q[0] + 0.4, 0.9, "pietra", Color("ffe9b8"), Costruttore.xf(b + Vector3(0, q[3] + q[2] * 0.5, 0)), 20)
	for i in 8:
		var a := i * TAU / 8 + 0.39
		c.cilindro(0.28, 0.32, 5.2, "pietra", bianco, Costruttore.xf(b + Vector3(cos(a) * 2.5, 45.4, sin(a) * 2.5)), 8)
	c.cilindro(0.15, 3.6, 4.6, "scafo", Color("e8dcff"), Costruttore.xf(b + Vector3(0, 50.3, 0)), 16)
	c.cilindro(0.5, 1.5, 2.6, "lume", Color("ffd27a"), Costruttore.xf(b + Vector3(0, 45.4, 0)), 12)
	c.sfera(0.36, "lume", Color("fff0c8"), Costruttore.xf(b + Vector3(0, 43.9, 0)))
	c.alone(b + Vector3(0, 45.4, 3), 30.0, Color(1.0, 0.82, 0.5, 0.75))
	c.alone(b + Vector3(0, 24, -4), 62.0, Color(0.62, 0.6, 1.0, 0.28))
	for i in 34:   # finestre lungo la scala a chiocciola
		var a := i * 0.7
		var y := 6.0 + i * 1.05
		if sin(a) > 0.2:
			var r := lerpf(5.4, 3.0, i / 34.0)
			c.scatola(Vector3(0.34, 0.7, 0.34), "vetro", Color("ffd98a"), Costruttore.xf(b + Vector3(cos(a) * r, y, sin(a) * r), Vector3(0, -a, 0)))
	c.zona = 2
	for q: Array in [[-5.4, 0.6, 1.0], [5.8, 1.4, 1.2], [6.8, -0.6, 0.8], [-6.8, 2.0, 1.4], [3.9, -2.0, 0.5], [-3.7, -2.2, 0.45]]:
		c.roccia(Vector3(q[0], quota.call(q[0], q[1]), q[1]), q[2], Color("545a80"), int(q[0] * 7))
	# Aren davanti a tutti, gli altri di spalle, in controluce
	_figura("aren_allora", Vector3(0.0, quota.call(0.0, -1.2), -1.2), "su")
	for q: Array in [["nives_allora", -1.6, 0.2, "su", 1.0], ["brando_allora", 1.8, 0.3, "su", 1.0], ["latta", -2.8, 0.5, "dx", 0.6]]:
		var f := _figura(q[0], Vector3(q[1], quota.call(q[1], q[2]), q[2]), q[3], q[4])
		f.mat.set_shader_parameter("lampo", Color(0.09, 0.09, 0.22, 0.72))
	c.luce(Vector3(0, 1.6, 0.6), Color("ffd9b0"), 1.5, 3.2)
	Arredi.polvere(quadro, Vector3(9, 3, 6), Vector3(0, 2.4, 0), Color(1, 0.9, 0.7, 0.7), 50)

func _muro() -> void:
	Costruttore.ambiente(quadro, {"alto": Color("6a86c0"), "mezzo": Color("e8b48c"), "basso": Color("ffdca0"), "sole_col": Color("fff0c8"), "sole": Vector3(-0.5, 0.2, -1), "stelle": 0.0, "ambiente": Color("d8c4c4"), "forza_ambiente": 0.8, "nebbia": Color("f0cba0"), "luce": Color("ffdca8"), "forza": 1.7, "angolo": Vector3(-38, -42, 0)})
	Costruttore.distesa(quadro, Costruttore.assi(-12, 12, 0.6, 60), Costruttore.assi(-8, 12, 0.6, 40), func(_x: float, _z: float) -> float: return 0.0, func(x: float, z: float, _y: float) -> Color:
		return Color("b89a78").darkened(fposmod(x * 0.37 + z * 0.71, 0.1)), "ciottoli", 2)
	c.zona = 1
	for r in 7:   # corsi di pietre sfalsati
		for i in 15:
			var x := -9.8 + i * 1.4 + (0.7 if r % 2 else 0.0)
			c.scatola(Vector3(1.36, 0.46, 0.5), "pietra", Color("cbb9a4").darkened(fposmod(i * 0.31 + r * 0.47, 0.17)), Costruttore.xf(Vector3(x, 0.24 + r * 0.5, 0)))
	c.scatola(Vector3(22, 3.6, 0.3), "pietra", Color("7a6a5c"), Costruttore.xf(Vector3(0, 1.8, -0.05)))
	c.scatola(Vector3(22, 0.24, 0.8), "pietra", Color("a8957f"), Costruttore.xf(Vector3(0, 3.66, 0)))
	# i quadratini: due file finite, l'ultimo solo cominciato
	c.zona = 2
	for i in 13:
		var p := Vector3(-2.5 + (i % 7) * 0.62, 1.95 - (i / 7) * 0.62 + 0.03 * (i % 3), 0.28)
		var o := Costruttore.xf(p, Vector3(0, 0, 0.09 * (i % 3 - 1)))
		if i < 12:
			c.scatola(Vector3(0.34, 0.34, 0.02), "vetro", Color("f7cf4e"), o)
		for s: float in [-1.0, 1.0]:
			c.scatola(Vector3(0.44, 0.045, 0.03), "intonaco", Color("fffaf0"), o * Costruttore.xf(Vector3(0, s * 0.2, 0.01)))
			if i < 12 or s < 0:
				c.scatola(Vector3(0.045, 0.44, 0.03), "intonaco", Color("fffaf0"), o * Costruttore.xf(Vector3(s * 0.2, 0, 0.01)))
	for q: Array in [[-6.0, 0.9], [-6.9, 1.3], [5.2, 0.8]]:
		Arredi.cassa(c, q[0], q[1], 0.0, 0.9, q[0])
	Arredi.barile(c, 4.1, 0.8, 0.0)
	_cristallo(Vector3(4.1, 0.95, 0.8), 0.5, Color("3ab4e0"), 2)
	_figura("lina_bimba", Vector3(0.95, 0, 0.75), "su")
	_figura("aren_allora", Vector3(2.35, 0, 1.0), "sx")
	Arredi.polvere(quadro, Vector3(5, 2, 2), Vector3(0, 1.6, 2), Color(1, 0.92, 0.7, 0.7), 30)

## Il tavolo di Lina visto dall'alto: la carta finisce, e lei ci ha attaccato un foglio nuovo.
func _foglio() -> void:
	Costruttore.ambiente(quadro, {"alto": Color("0a0c24"), "mezzo": Color("141834"), "basso": Color("20244a"), "sole_col": Color("8a8ac0"), "sole": Vector3(0, 0.4, -1), "stelle": 0.0, "ambiente": Color("8a86b8"), "forza_ambiente": 0.6, "nebbia": Color("141834"), "luce": Color("b0a8e0"), "forza": 0.5, "angolo": Vector3(-60, 24, 0)})
	for i in 9:
		c.scatola(Vector3(9.0, 0.2, 0.68), "assi", Arredi.LEGNO.darkened(0.18 + 0.05 * (i % 3)), Costruttore.xf(Vector3(0, -0.14, -2.8 + i * 0.7)))
	c.zona = 2
	c.scatola(Vector3(2.7, 0.02, 1.9), "tela", Color("ead6a8"), Costruttore.xf(Vector3(-0.8, 0.0, 0), Vector3(0, 0.05, 0)))
	c.scatola(Vector3(1.7, 0.02, 1.86), "intonaco", Color("fffaf0"), Costruttore.xf(Vector3(1.24, 0.012, -0.12), Vector3(0, 0.03, 0)))
	var blu := Color("3f6a94")
	var g := RandomNumberGenerator.new()
	g.seed = 6
	for i in 5:   # le rive già disegnate
		var a := Vector3(-2.0 + i * 0.1, 0.02, -0.8 + i * 0.36)
		for j in 7:
			var b := a + Vector3(0.14, 0, g.randf_range(-0.08, 0.08))
			c.tratto(a, b, 0.012, 0.012, "tela", blu, 4)
			a = b
	for i in 11:   # la rotta a trattini, fino al bordo e un poco oltre
		var p := Vector3(-1.8 + i * 0.24, 0.024, 0.5 - i * 0.05 + 0.06 * sin(i * 1.1))
		c.scatola(Vector3(0.13, 0.008, 0.028), "tela", Color("b0483c"), Costruttore.xf(p, Vector3(0, 0.2, 0)))
	for i in 5:   # i quadratini gialli sul margine
		c.scatola(Vector3(0.1, 0.01, 0.1), "tela", Color("f2c840"), Costruttore.xf(Vector3(-1.9 + i * 0.17, 0.02, 0.84), Vector3(0, 0.05 * (i % 3), 0)))
	c.zona = 3
	c.tratto(Vector3(1.0, 0.06, 0.5), Vector3(1.75, 0.09, 0.1), 0.03, 0.03, "legno", Color("d8a030"), 6)
	c.cilindro(0.2, 0.2, 0.06, "metallo", Color("c8a050"), Costruttore.xf(Vector3(-2.7, 0.0, 0.9)), 18)
	c.cilindro(0.17, 0.17, 0.07, "intonaco", Color("f4ecd8"), Costruttore.xf(Vector3(-2.7, 0.0, 0.9)), 18)
	c.scatola(Vector3(0.28, 0.02, 0.03), "metallo", Color("b0483c"), Costruttore.xf(Vector3(-2.7, 0.045, 0.9), Vector3(0, 0.7, 0)))
	c.cilindro(0.16, 0.2, 0.3, "vetro", Color("e8f0e0"), Costruttore.xf(Vector3(2.5, 0.1, 0.5)), 12)   # la colla
	c.tratto(Vector3(2.5, 0.2, 0.5), Vector3(2.75, 0.8, 0.3), 0.03, 0.03, "legno", Arredi.LEGNO, 6)
	Arredi.lanterna(c, Vector3(0.1, 0.6, -1.5))
	c.alone(Vector3(0.1, 0.5, -1.4), 2.6, Color(1.0, 0.8, 0.45, 0.6))
	c.luce(Vector3(0.1, 1.4, -0.7), Color("ffd08a"), 2.6, 6.0)

## La scrivania di chi timbra: quattrocento fogli, un numero per ognuno.
func _timbro() -> void:
	Costruttore.ambiente(quadro, {"alto": Color("3a2e20"), "mezzo": Color("4a3a28"), "basso": Color("5a4630"), "sole_col": Color("8a7a50"), "sole": Vector3(0, 0.4, -1), "stelle": 0.0, "ambiente": Color("f0dcb8"), "forza_ambiente": 0.75, "nebbia": Color("4a3a28"), "luce": Color("ffe8c0"), "forza": 0.9, "angolo": Vector3(-56, 24, 0)})
	for i in 9:
		c.scatola(Vector3(9.0, 0.2, 0.68), "assi", Color("7a4a34").darkened(0.05 * (i % 3)), Costruttore.xf(Vector3(0, -0.14, -3.2 + i * 0.7)))
	var g := RandomNumberGenerator.new()
	g.seed = 3
	c.zona = 2
	for i in 5:   # le pile di fogli
		var n := [26, 18, 31, 12, 22][i] as int
		for j in n:
			c.scatola(Vector3(0.8, 0.018, 1.05), "tela", Color("fbf4e2").darkened(g.randf() * 0.07), Costruttore.xf(Vector3(-2.6 + i * 1.1 + (1.0 if i > 2 else 0.0), 0.01 + j * 0.02, -1.5), Vector3(0, g.randf_range(-0.06, 0.06), 0)))
	c.scatola(Vector3(1.0, 0.02, 1.3), "tela", Color("fffaf0"), Costruttore.xf(Vector3(0.1, 0.0, 0.3), Vector3(0, 0.08, 0)))
	for i in 5:
		c.scatola(Vector3(0.6 if i < 4 else 0.24, 0.006, 0.03), "tela", Color("8a7a70"), Costruttore.xf(Vector3(0.02 if i < 4 else -0.16, 0.014, 0.0 + i * 0.15), Vector3(0, 0.08, 0)))
	c.anello(0.12, 0.16, "tela", Color("b0303c"), Costruttore.xf(Vector3(0.36, 0.016, 0.72)))
	c.zona = 3
	c.scatola(Vector3(0.42, 0.14, 0.3), "legno", Color("8a2f3a"), Costruttore.xf(Vector3(1.0, 0.07, 0.6), Vector3(0, 0.4, 0)))
	c.cilindro(0.06, 0.08, 0.3, "legno", Arredi.TRAVE, Costruttore.xf(Vector3(1.0, 0.28, 0.6)), 10)
	c.sfera(0.1, "legno", Color("b8784a"), Costruttore.xf(Vector3(1.0, 0.46, 0.6)), 10)
	c.cilindro(0.24, 0.17, 0.12, "intonaco", Color("f6f2e8"), Costruttore.xf(Vector3(1.8, 0.05, 0.2)), 16)   # la scodella del sugo
	c.cilindro(0.21, 0.21, 0.02, "tela", Color("c0402c"), Costruttore.xf(Vector3(1.8, 0.11, 0.2)), 16)
	c.cilindro(0.1, 0.12, 0.2, "vetro", Color("6a2430"), Costruttore.xf(Vector3(-0.9, 0.1, 0.1)), 12)
	Arredi.lanterna(c, Vector3(-1.4, 0.7, -0.5))
	Arredi.lanterna(c, Vector3(2.6, 0.7, -0.5))
	c.alone(Vector3(-1.4, 0.6, -0.4), 2.4, Color(1.0, 0.82, 0.5, 0.6))
	c.alone(Vector3(2.6, 0.6, -0.4), 2.4, Color(1.0, 0.82, 0.5, 0.6))
	c.luce(Vector3(0.6, 1.6, 0.4), Color("ffdca0"), 2.0, 6.0)

## Le tre flotte intorno allo strappo, da lontano.
func _flotte() -> void:
	Costruttore.ambiente(quadro, {"alto": Color("0c0a30"), "mezzo": Color("38306e"), "basso": Color("9a80a8"), "sole_col": Color("ffe9b0"), "sole": Vector3(0.0, 0.2, -1), "stelle": 2.0, "ambiente": Color("a49cdc"), "forza_ambiente": 0.7, "nebbia": Color("40386e"), "luce": Color("ffe8c0"), "forza": 1.0, "angolo": Vector3(-36, 30, 0), "da": 34.0, "a": 130.0})
	var a := Costruttore.acqua(quadro, Costruttore.assi(-30, 30, 1.2, 260), Costruttore.assi(-40, 20, 1.2, 260), func(_x: float, _z: float) -> float: return -4.0, 3)
	(quadro.get_node("Acqua") as Node3D).position.y = -0.7
	a.set_shader_parameter("quota", -0.7)
	a.set_shader_parameter("cielo", Color("8a80c8"))
	a.set_shader_parameter("basso", Color("2c4488"))
	a.set_shader_parameter("fondo", Color("0c1444"))
	a.set_shader_parameter("schiuma", Color("d8c8f0"))
	Arredi.tre_flotte(c, -0.9)
	Arredi.cucitura(c, Vector3(0, -0.8, -34.0), 34.0)
