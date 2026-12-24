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
	"lune": ["Quella notte, sopra Santa Chiglia, sorsero due lune. Rimasero una accanto all'altra, un po' in imbarazzo, come due signore con lo stesso cappello.",
		"Nessuno sapeva dire quale fosse quella giusta. Zita, nel dubbio, mise fuori una sedia per tutte e due."],
	"credenza": ["A Punta Sale un uomo aprì la credenza e ci trovò i piatti di un altro. Erano gli stessi, nello stesso ordine, con una scheggiatura in un punto diverso.",
		"Dalla stanza accanto qualcuno, con la sua voce, chiese chi era. Si guardarono a lungo. Poi, siccome era tardi, misero su l'acqua per due."],
	"imbuto": ["In mezzo al mare, intanto, si era aperto un buco tondo, largo quanto una piazza. Una nave storta ci girava dentro, scendendo piano.",
		"A bordo erano in ventidue. Una di loro non sapeva più quale nome fosse il suo."],
	"capo_riva": ["Il filo fece un rumore piccolo, come un bottone che salta. L'altra riva si allontanò senza rancore, e poi non ci fu più niente da guardare.",
		"Cala non salutò. Fischiò la nota bassa. Nora aspettò tutta la notte quella alta. Verso l'alba la fece da sola."],
	"capo_tavola": ["A Santa Chiglia tornarono le stelle giuste. Elio la sera cucina per tre, si ferma, e rimette un piatto nella credenza.",
		"Nel quaderno di Nora c'è ancora la prima riga. «12 marzo. Mezza mela.» È l'unico debito che non sa più a chi portare."],
	"riva_una": ["Le due rive diventarono una, e nessuno si accorse di aver perso qualcosa. Per qualche giorno ebbero tutti un leggero mal di testa.",
		"C'era una ragazza, con due cicatrici sul mento. Sapeva fischiare due note, una dopo l'altra. Le sembrava sempre che la seconda dovesse farla qualcun altro."],
	"riva_molo": ["Tino passò l'estate sul molo, con un'acciuga in tasca. Aveva fatto una scommessa, ne era sicuro, e l'aveva persa.",
		"Solo che non si ricordava più con chi."],
	"marea_filo": ["Il riparatore si sedette fra i due capi e li prese in mano. Disse che andava bene, davvero, e che ci era abituato.",
		"Le due rive restarono dov'erano, né vicine né lontane. Certe notti il mare tira un poco. Laggiù qualcuno tira dall'altra parte, e tutto sta fermo."],
	"marea_scodella": ["Una volta l'anno, con la marea più lunga, un robot di latta scende i gradini con una scodella coperta. Ci mette tutto il giorno.",
		"«HAI GIÀ CENATO?» «Dopo, dopo.» Latta si siede lo stesso. La minestra si fredda, e lui la guarda finché non è ora di risalire."],
	"minestra": ["Dall'altra parte, quella sera, un uomo si mise a tavola alle sette. Aveva apparecchiato con cura, poi aveva storto una forchetta, apposta.",
		"Un robot di latta gli chiese che cosa c'era di buono. E lui glielo raccontò: le cipolle, il pesce, il sale. Tutto, dal principio. Nessuno dei due aveva fretta."],
	"finestre": ["Il mare tornò con calma. Da una parte e dall'altra dell'acqua ci sono due paesi, e ognuno la notte lascia accesa una finestra.",
		"Una sola per parte. Per dormire basta il buio, e per tornare basta quella."],
	"in_ritardo": ["Molto più a nord era primavera. Su un ponte appena riparato un uomo con la sciarpa rossa aspettava qualcuno dalle sei del mattino. Non sapeva chi.",
		"Verso mezzogiorno arrivò una donna con i capelli azzurri, di corsa. «Non so chi sia, lei» disse lui. «Però è in ritardo.»"],
	"iride_mare": ["Nelle Secche, due volte al mese, il mare va via per un giorno intero. Poi torna. Chi vive da quelle parti ha imparato a chiedersi solo una cosa: quando?",
		"A Bracciamare c'è una ragazza di quindici anni che lo sa prima di tutti. Non lo vede e non lo sente arrivare. Glielo dicono i piedi."],
	"iride_mani": ["Iride è sorda da quando ha memoria. Sua nonna imparò a parlare con le mani in una settimana sola, perché aveva parecchie cose da dirle.",
		"Suo fratello Pepe fa l'interprete. Traduce quasi tutto, e quello che manca lo aggiunge lui."],
	"iride_nodo": ["La gente del mare lega un nodo bianco per ogni cosa buona, e un nodo nero per ogni cosa che non deve succedere più.",
		"Due mesi fa, in piena notte, Iride svegliò tutto il paese: il mare stava tornando. Il mare non tornò. Il nodo nero se lo è legato da sola."],
}
## Quadri girati in un luogo del gioco: quale, con quali segni, chi si vede. Gli altri li costruisce una funzione con il loro nome.
const NEI_LUOGHI := {
	"iride_mare": {"luogo": "ir_borgo", "segni": ["ir_inizio"], "figure": [["iride15", -9.4, 6.2, "dx"]], "senza": ["marosa"]},
	"iride_mani": {"luogo": "ir_borgo", "segni": ["ir_inizio"], "figure": [["marosa", -1.0, 1.5, "sx"], ["iride15", -2.5, 1.6, "dx"], ["pepe", -0.1, 2.5, "sx"]], "senza": ["marosa", "pepe"]},
	"chiglia": {"luogo": "santa_chiglia", "segni": ["arrivo", "cappellino"], "figure": [["nora", 0.0, 7.4, "dx"], ["lina", 1.5, 7.6, "sx"]], "senza": ["lina"]},
	"pentole": {"luogo": "santa_chiglia", "segni": ["arrivo", "cappellino", "reso", "tecla", "cena"], "figure": [["mirta", 6.0, 0.7, "sx"]], "senza": ["mirta"], "carri": true},
	"fari": {"luogo": "lanterna", "segni": ["lanterna_vista"], "figure": [], "senza": []},
	"asciutto": {"luogo": "strada", "segni": [], "figure": [], "senza": ["ufficiale"]},
	"sedie": {"luogo": "santa_chiglia", "segni": ["arrivo", "cappellino", "reso", "campana"], "figure": [["zita", -7.4, 2.2, "sx"], ["tino", -2.0, 6.6, "giu"]], "senza": ["zita", "tino"], "sedie": true},
	"forno": {"luogo": "santa_chiglia", "segni": ["arrivo", "cappellino", "reso", "campana", "dormito"], "figure": [["orso", 3.4, -2.0, "sx"]], "senza": ["orso", "lina", "ulisse", "mirta", "berto", "soldato", "zita"], "forno": true},
	"lune": {"luogo": "santa_chiglia", "segni": ["arrivo", "cappellino", "reso", "tecla", "cena"], "figure": [["zita", -7.4, 1.4, "su"]], "senza": ["zita", "orso", "rocco", "sandro", "mirta", "ulisse", "lina"], "lune": true},
	"capo_riva": {"luogo": "nodo", "segni": ["nd_inizio", "nd_vinto", "nd_scelta", "nd_perla", "lettera_nodo"], "figure": [["nora", 0.4, 3.4, "dx"]], "senza": ["cala", "teo", "latta", "riparatore", "rocco", "iride", "ulisse"], "tagliato": true},
	"riva_una": {"luogo": "incrocio", "segni": ["ic_inizio", "ic_vinto", "ic_punto1", "ic_punto2", "ic_punto3", "ic_perla", "lettera_porta"], "figure": [["nora", 0.6, 2.6, "giu"]], "senza": ["zita_la", "usciere_la", "pia", "tino", "brando", "zita", "orso"]},
	"riva_molo": {"luogo": "santa_chiglia", "segni": ["arrivo", "cappellino", "reso", "cap1"], "figure": [["tino", 0.0, 8.4, "giu"]], "senza": ["tino", "lina", "ulisse", "rocco", "sandro", "mirta"]},
	"marea_filo": {"luogo": "nodo", "segni": ["nd_inizio", "nd_vinto", "nd_scelta", "nd_perla", "lettera_nodo"], "figure": [["riparatore", 0.0, 0.6, "giu"]], "senza": ["cala", "teo", "latta", "riparatore", "rocco", "iride", "ulisse", "lina"]},
	"marea_scodella": {"luogo": "nodo", "segni": ["nd_inizio", "nd_vinto", "nd_scelta", "nd_perla", "lettera_nodo"], "figure": [["riparatore", -0.5, 0.8, "dx"], ["latta", 0.9, 1.2, "sx"]], "senza": ["cala", "teo", "latta", "riparatore", "rocco", "iride", "ulisse", "lina"], "scodella": true},
	"riva": {"luogo": "ponteluce", "segni": ["p_arrivo"], "figure": [], "senza": []},
}
## Per ogni quadro: da dove a dove va la camera e che cosa guarda.
const CAMERA := {
	"iride_mare": [Vector3(-13.0, 6.0, 19.0), Vector3(-10.4, 3.4, 13.0), Vector3(-7.6, 1.6, 0)],
	"iride_mani": [Vector3(-4.0, 2.8, 9.6), Vector3(-1.8, 2.4, 7.8), Vector3(-1.2, 1.5, 0)],
	"iride_nodo": [Vector3(-1.7, 1.6, 5.2), Vector3(0.7, 1.4, 3.6), Vector3(0.5, 1.15, 0)],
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
	"lune": [Vector3(-3.0, 2.6, 14.0), Vector3(-6.0, 2.2, 12.0), Vector3(-5.0, 6.2, -20)],
	"credenza": [Vector3(-2.6, 2.4, 7.6), Vector3(0.8, 2.0, 6.6), Vector3(0, 1.3, 0)],
	"imbuto": [Vector3(-6.0, 15.0, 19.0), Vector3(3.0, 12.0, 16.0), Vector3(0, -1.5, 0)],
	"capo_riva": [Vector3(-4.0, 3.0, 13.0), Vector3(-1.0, 2.4, 10.4), Vector3(1.4, 2.0, -6)],
	"capo_tavola": [Vector3(2.4, 2.4, 7.4), Vector3(-0.4, 2.1, 6.2), Vector3(0, 1.1, 0)],
	"riva_una": [Vector3(-3.0, 3.6, 14.0), Vector3(0.6, 2.2, 9.0), Vector3(0.6, 1.4, 0)],
	"riva_molo": [Vector3(-3.4, 2.8, 17.4), Vector3(-1.2, 2.2, 14.6), Vector3(0.4, 1.2, 0)],
	"marea_filo": [Vector3(5.0, 4.0, 15.0), Vector3(0.0, 2.6, 11.0), Vector3(0, 3.4, -4)],
	"marea_scodella": [Vector3(-3.0, 2.0, 7.6), Vector3(-0.6, 1.6, 6.2), Vector3(0.2, 1.1, 0)],
	"minestra": [Vector3(-2.4, 2.4, 7.4), Vector3(0.4, 2.0, 6.0), Vector3(0, 1.1, 0)],
	"finestre": [Vector3(-7.0, 4.6, 20.0), Vector3(4.0, 4.0, 18.0), Vector3(0, 2.0, -8)],
	"in_ritardo": [Vector3(4.0, 2.2, 12.0), Vector3(-0.6, 2.6, 9.4), Vector3(0, 2.6, -1)],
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
	for f in l.compagni:
		f.visible = false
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
	if q.has("lune"):
		c = Costruttore.new()
		var luna := Vector3(-19.0, 33.0, -92.0)   # l'altra è quella del cielo
		c.sfera(3.4, "lume", Color("f4f6ff"), Costruttore.xf(luna), 20)
		c.alone(luna + Vector3(0, 0, 5), 34.0, Color(0.85, 0.9, 1.0, 0.9))
		c.posa(l)
	if q.has("tagliato"):
		l.filo.visible = false
		l.telaio.visible = false
	if q.has("scodella"):
		l.telaio.visible = false
		c = Costruttore.new()
		c.cilindro(0.2, 0.14, 0.13, "intonaco", Color("f6f2e8"), Costruttore.xf(Vector3(0.36, 0.16, 1.5)), 14)
		c.cilindro(0.21, 0.21, 0.03, "intonaco", Color("5a90b0"), Costruttore.xf(Vector3(0.36, 0.24, 1.5)), 14)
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

## La corda di Bracciamare, di notte: nodi bianchi, e l'ultimo nero.
func _iride_nodo() -> void:
	Costruttore.ambiente(quadro, {"alto": Color("0a0e30"), "mezzo": Color("2a2c66"), "basso": Color("7a5a8a"), "sole_col": Color("d8d0f4"), "sole": Vector3(-0.4, 0.26, -1), "stelle": 1.8, "ambiente": Color("9a98d8"), "forza_ambiente": 0.7, "nebbia": Color("2a2c60"), "luce": Color("b8c0f4"), "forza": 0.9, "angolo": Vector3(-34, 30, 0), "da": 14.0, "a": 60.0})
	for i in 14:   # le assi della zattera
		c.scatola(Vector3(0.62, 0.16, 5.0), "assi", Arredi.LEGNO.darkened(0.22 + 0.06 * (i % 3)), Costruttore.xf(Vector3(-4.2 + i * 0.65, -0.1, 0.4)))
	c.zona = 2
	c.cilindro(0.26, 0.3, 4.4, "legno", Arredi.TRAVE, Costruttore.xf(Vector3(-1.7, 2.1, -0.3)), 12)
	c.cilindro(0.16, 0.2, 2.6, "legno", Arredi.TRAVE, Costruttore.xf(Vector3(2.7, 1.2, -0.3)), 10)
	for i in 5:   # le spire intorno all'albero
		c.anello(0.27, 0.41, "tela", Arredi.CORDA.darkened(0.06 * (i % 2)), Costruttore.xf(Vector3(-1.7, 1.15 + i * 0.13, -0.3), Vector3(0.06, i, 0)))
	var f := func(t: float) -> Vector3: return Vector3(-1.42 + t * 4.1, 1.62 - sin(PI * t) * 0.62 + t * 0.2, 0.0)
	for i in 36:
		c.tratto(f.call(i / 36.0), f.call((i + 1) / 36.0), 0.065, 0.065, "tela", Arredi.CORDA.darkened(0.08 * (i % 2)), 8)
	for i in 9:
		var p: Vector3 = f.call(0.07 + i * 0.07)
		var nero := i == 8
		var col := Color("241a2e") if nero else Color("fff4dc")
		if nero:
			p = f.call(0.68)
		for k in 3:
			c.sfera(0.12, "tela", col.darkened(0.06 * k), Costruttore.xf(p + Vector3((k - 1) * 0.07, 0.03 * (k % 2), 0.04), Vector3(0, 0, k * 1.1)), 10)
		for s: float in [-1.0, 1.0]:
			c.tratto(p, p + Vector3(s * 0.09, -0.34 - 0.05 * (i % 3), 0.05), 0.04, 0.025, "tela", col, 6)
	Arredi.lanterna(c, Vector3(2.35, 1.9, 0.1))
	c.luce(Vector3(1.7, 1.8, 1.0), Color("ffc070"), 2.6, 6.0)
	c.zona = 3
	for i in 6:   # le altre zattere, che dormono
		Arredi.tenda(c, Vector3(-11.0 + i * 4.6, -0.3, -13.0 - (i % 2) * 4.0), 2.0, 3.2, Color("4a5a8a").lerp(Color("7a4a7a"), i / 6.0))
	Arredi.polvere(quadro, Vector3(6, 2, 3), Vector3(0, 1.8, 0), Color(0.8, 0.85, 1.0, 0.6), 30, 0.03)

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

## Una cucina: due metà di parete, una finestra, la credenza, la tavola. La usano tre quadri.
func _stanza(sx: Color, dx: Color, fuori: Color, piatti: int) -> void:
	Costruttore.ambiente(quadro, {"alto": Color("0c1030"), "mezzo": Color("1a2450"), "basso": Color("38487c"), "sole_col": Color("8a90c0"), "sole": Vector3(0, 0.4, -1), "stelle": 0.6, "ambiente": Color("c8a890"), "forza_ambiente": 0.55, "nebbia": Color("1a2450"), "luce": Color("8a9ad8"), "forza": 0.4, "angolo": Vector3(-46, 30, 0)})
	for i in 24:
		for k in 9:
			c.scatola(Vector3(0.98, 0.2, 0.96), "assi", Arredi.LEGNO.darkened(0.12 + fposmod(i * 0.41 + k * 0.29, 0.18)), Costruttore.xf(Vector3(-11.5 + i, -0.1, -1.8 + k)))
	c.zona = 1
	for s: float in [-1.0, 1.0]:
		var col := sx if s < 0 else dx
		c.scatola(Vector3(11.6, 4.6, 0.3), "intonaco", col, Costruttore.xf(Vector3(s * 7.0, 2.3, -2.4)))
		c.scatola(Vector3(1.2, 1.3, 0.3), "intonaco", col, Costruttore.xf(Vector3(s * 0.6, 0.65, -2.4)))
		c.scatola(Vector3(1.2, 1.5, 0.3), "intonaco", col, Costruttore.xf(Vector3(s * 0.6, 3.85, -2.4)))
		c.scatola(Vector3(12.6, 0.24, 0.4), "legno", Arredi.TRAVE, Costruttore.xf(Vector3(s * 6.4, 4.5, -2.3)))
	c.scatola(Vector3(2.4, 1.8, 0.1), "vetro", fuori, Costruttore.xf(Vector3(0, 2.2, -2.6)))
	for x: float in [-1.2, 0.0, 1.2]:
		c.scatola(Vector3(0.1, 1.9, 0.2), "legno", Arredi.TRAVE, Costruttore.xf(Vector3(x, 2.2, -2.3)))
	for y: float in [1.3, 2.2, 3.1]:
		c.scatola(Vector3(2.5, 0.1, 0.2), "legno", Arredi.TRAVE, Costruttore.xf(Vector3(0, y, -2.3)))
	c.zona = 2
	c.scatola(Vector3(2.0, 1.0, 0.7), "assi", Color("7a5038"), Costruttore.xf(Vector3(3.4, 0.5, -1.9)))   # la credenza
	for k in 3:
		c.scatola(Vector3(2.0, 0.07, 0.42), "assi", Color("8a5a3c"), Costruttore.xf(Vector3(3.4, 1.7 + k * 0.62, -2.05)))
		for i in 5:
			c.cilindro(0.17, 0.17, 0.03, "intonaco", [Color("f6f2e8"), Color("bfe0e4"), Color("e8c8a8")][(i + k) % 3], Costruttore.xf(Vector3(2.66 + i * 0.37, 1.92 + k * 0.62, -2.08), Vector3(PI / 2 - 0.2, 0, 0)), 14)
	c.scatola(Vector3(2.6, 0.12, 1.3), "assi", Color("a8744a"), Costruttore.xf(Vector3(0, 0.92, 0.3)))
	for s: float in [-1.1, 1.1]:
		c.scatola(Vector3(0.12, 0.9, 1.0), "legno", Arredi.TRAVE, Costruttore.xf(Vector3(s, 0.45, 0.3)))
	for i in piatti:
		var x := (i - (piatti - 1) * 0.5) * 0.8
		c.cilindro(0.22, 0.15, 0.09, "intonaco", Color("f6f2e8"), Costruttore.xf(Vector3(x, 1.03, 0.4)), 16)
		c.cilindro(0.18, 0.18, 0.02, "tela", Color("d8944a"), Costruttore.xf(Vector3(x, 1.075, 0.4)), 16)
		c.scatola(Vector3(0.03, 0.01, 0.24), "metallo", Color("c8c8d0"), Costruttore.xf(Vector3(x + 0.3, 0.99, 0.42), Vector3(0, 0.3 if i == 0 else 0.0, 0)))
	Arredi.lanterna(c, Vector3(0.05, 1.24, 0.0))
	c.alone(Vector3(0.05, 1.3, 0.2), 3.4, Color(1.0, 0.78, 0.45, 0.6))
	c.luce(Vector3(0.0, 2.0, 1.2), Color("ffc47a"), 3.2, 8.0)

func _credenza() -> void:
	_stanza(Color("e8dcc4"), Color("9aa4b4"), Color("2a3a78"), 2)
	_figura("abitante", Vector3(-1.9, 0, 0.7), "dx")
	_figura("abitante", Vector3(1.9, 0, 0.7), "sx").mat.set_shader_parameter("tinta", Color(0.7, 0.78, 1.0, 0.16))

func _capo_tavola() -> void:
	_stanza(Color("e8dcc4"), Color("e0d2b8"), Color("2a3a78"), 2)
	c.sfera(0.09, "tela", Color("c8483a"), Costruttore.xf(Vector3(0.75, 1.06, 0.1)) * Transform3D(Basis.from_scale(Vector3(1, 1, 0.55)), Vector3.ZERO), 10)
	_figura("nora", Vector3(-1.9, 0, 0.7), "dx")
	_figura("elio", Vector3(2.3, 0, -0.4), "dx")

func _minestra() -> void:
	_stanza(Color("a8b0b8"), Color("b4aeb4"), Color("1c2a5c"), 1)
	_figura("riparatore", Vector3(-1.8, 0, 0.7), "dx")
	_figura("latta", Vector3(1.8, 0, 0.8), "sx", 0.95)

func _imbuto() -> void:
	Costruttore.ambiente(quadro, {"alto": Color("0a0a2c"), "mezzo": Color("1c2458"), "basso": Color("3a4a8c"), "sole_col": Color("d0dcff"), "sole": Vector3(0.0, 0.4, -1), "stelle": 2.0, "ambiente": Color("90a0dc"), "forza_ambiente": 0.7, "nebbia": Color("18305c"), "luce": Color("c8d8ff"), "forza": 1.1, "angolo": Vector3(-60, 20, 0), "da": 30.0, "a": 90.0})
	for k in 9:   # gli anelli dell'imbuto, sempre più stretti
		c.zona = k / 3
		var r := 5.0 + pow(k, 1.45) * 0.95
		for i in 30:
			var a := i * TAU / 30 + k * 0.13
			var col := Color("0e3a5c").lerp(Color("5ab0c4"), k / 9.0).lightened(0.06 * sin(i * 1.7 + k))
			c.scatola(Vector3(r * TAU / 30 + 0.1, 0.4, 2.0 + k * 0.24), "vetro", col.darkened(0.25), Costruttore.xf(Vector3(cos(a) * r, -5.2 + k * 0.95, sin(a) * r), Vector3(0.0, -a + PI / 2, 0.0)))
			if (i + k) % 4 == 0:
				c.scatola(Vector3(r * TAU / 30, 0.06, 0.16), "biolume", Color("c8f0f4"), Costruttore.xf(Vector3(cos(a) * (r - 0.9), -4.95 + k * 0.95, sin(a) * (r - 0.9)), Vector3(0, -a + PI / 2, 0)))
	c.zona = 4
	c.cilindro(5.4, 5.4, 0.2, "tela", Color("061426"), Costruttore.xf(Vector3(0, -5.6, 0)), 30)
	var o := Costruttore.xf(Vector3(0, -3.6, 0), Vector3(0.12, 0.6, -0.2))
	c.scafo(6.6, 2.4, 1.7, -1.0, Color("a85a40"), o * Costruttore.xf(Vector3(0, 0.6, 0)))
	c.scatola(Vector3(5.2, 0.14, 1.7), "assi", Arredi.LEGNO, o * Costruttore.xf(Vector3(0, 0.62, 0)))
	c.scatola(Vector3(1.5, 0.9, 1.0), "assi", Color("e8d8b4"), o * Costruttore.xf(Vector3(-1.3, 1.1, 0)))
	c.scatola(Vector3(1.7, 0.12, 1.2), "legno", Arredi.VERDE, o * Costruttore.xf(Vector3(-1.3, 1.6, 0)))
	c.cilindro(0.16, 0.2, 1.3, "metallo", Color("c25a44"), o * Costruttore.xf(Vector3(-2.2, 1.8, 0)), 10)
	c.cilindro(0.06, 0.1, 3.8, "legno", Arredi.TRAVE, o * Costruttore.xf(Vector3(1.0, 2.5, 0)), 8)
	c.scatola(Vector3(1.6, 1.3, 0.05), "tela", Color("d8b890"), o * Costruttore.xf(Vector3(1.0, 2.6, 0.1)))
	c.sfera(0.16, "lume", Color("ffd98a"), o * Costruttore.xf(Vector3(2.6, 1.1, 0.0)), 8)
	c.alone(o * Vector3(2.6, 1.2, 0.3), 3.0, Color(1.0, 0.82, 0.5, 0.8))
	c.luce(o * Vector3(1.0, 2.6, 1.6), Color("ffcf8a"), 3.0, 7.0)
	Arredi.polvere(quadro, Vector3(8, 4, 8), Vector3(0, 0, 0), Color(0.8, 0.95, 1, 0.7), 50, 0.07)

## Due paesi, ognuno con una finestra sola accesa, e il mare in mezzo.
func _finestre() -> void:
	Costruttore.ambiente(quadro, {"alto": Color("070b28"), "mezzo": Color("16224e"), "basso": Color("3a5088"), "sole_col": Color("d8e0ff"), "sole": Vector3(0.05, 0.36, -1), "stelle": 2.0, "ambiente": Color("7a8cd4"), "forza_ambiente": 0.6, "nebbia": Color("1c2a5c"), "luce": Color("a4b8ff"), "forza": 0.8, "angolo": Vector3(-44, 20, 0), "da": 30.0, "a": 120.0})
	var quota := func(x: float, z: float) -> float: return smoothstep(3.4, 7.0, absf(x) - z * 0.1) * 1.3 - 0.9
	Costruttore.distesa(quadro, Costruttore.assi(-26, 26, 0.7, 90), Costruttore.assi(-24, 16, 0.7, 60), quota, func(x: float, z: float, _y: float) -> Color:
		return (Color("d8c49c") if x < 0 else Color("8a8898")).darkened(fposmod(x * 0.37 + z * 0.71, 0.08)), "sabbia", 4)
	var a := Costruttore.acqua(quadro, Costruttore.assi(-26, 26, 0.8, 200), Costruttore.assi(-40, 18, 0.8, 200), quota, 3)
	(quadro.get_node("Acqua") as Node3D).position.y = -0.3
	a.set_shader_parameter("quota", -0.3)
	a.set_shader_parameter("cielo", Color("5a74c4"))
	a.set_shader_parameter("basso", Color("1d3e6c"))
	a.set_shader_parameter("fondo", Color("0b1840"))
	a.set_shader_parameter("schiuma", Color("a8bcec"))
	c.spento = true
	var tetti := [Arredi.BLU, Arredi.ROSSO, Arredi.OCRA, Arredi.VERDE]
	for i in 4:
		c.zona = 1 + i
		Arredi.casa(c, -9.4 - (i % 2) * 5.6 - i * 0.5, 2.0 - i * 4.0, 0.3, tetti[i], 6.4, 4.4, 2.4, 1.9, 0.3, true, false)
		Arredi.torre(c, Vector3(8.6 + (i % 2) * 4.6 + i * 0.4, 0.3, 2.0 - i * 3.6), 3.0, 3.4 + (i * 5 % 3) * 0.9, Color("a8a4b8"), -0.3, i, true, false)
	c.spento = false
	for q: Array in [[-7.5, 1.7, 4.1], [8.05, 2.1, 3.4]]:
		c.scatola(Vector3(0.62, 0.7, 0.14), "vetro", Color("ffd98a"), Costruttore.xf(Vector3(q[0], q[1], q[2]), Vector3(0, 0.3 if q[0] < 0 else -0.3, 0)))
		c.alone(Vector3(q[0], q[1], q[2] + 0.5), 3.8, Color(1.0, 0.8, 0.45, 0.8))
		c.luce(Vector3(q[0], q[1], q[2] + 1.0), Color("ffc878"), 3.0, 6.0)

## Un ponte di pietra, a primavera.
func _in_ritardo() -> void:
	Costruttore.ambiente(quadro, {"alto": Color("4f94d0"), "mezzo": Color("a4d0e8"), "basso": Color("f4f0dc"), "sole_col": Color("fffbe8"), "sole": Vector3(0.4, 0.5, -1), "stelle": 0.0, "ambiente": Color("d8e8ec"), "forza_ambiente": 0.8, "nebbia": Color("c8e0e4"), "luce": Color("fff2d4"), "forza": 1.8, "angolo": Vector3(-44, 36, 0), "da": 24.0, "a": 110.0})
	var n := FastNoiseLite.new()
	n.seed = 9
	n.frequency = 0.05
	var quota := func(x: float, z: float) -> float:
		return smoothstep(3.0, 6.4, absf(x) - 0.4 * sin(z * 0.3)) * 1.9 - 1.6 + n.get_noise_2d(x * 3.0, z * 3.0) * 0.25 + smoothstep(-16.0, -40.0, z) * 9.0 * (0.6 + n.get_noise_2d(x, z))
	Costruttore.distesa(quadro, Costruttore.assi(-24, 24, 0.7, 90), Costruttore.assi(-40, 14, 0.8, 40), quota, func(x: float, z: float, y: float) -> Color:
		return Color("c8b48c").lerp(Color("7fae5e"), smoothstep(-0.7, 0.1, y)).darkened(0.16 * absf(n.get_noise_2d(x * 9.0, z * 9.0))), "sabbia", 4)
	var a := Costruttore.acqua(quadro, Costruttore.assi(-24, 24, 0.8, 90), Costruttore.assi(-40, 14, 0.8, 40), quota, 3)
	(quadro.get_node("Acqua") as Node3D).position.y = -0.8
	a.set_shader_parameter("quota", -0.8)
	a.set_shader_parameter("cielo", Color("b4e0f0"))
	a.set_shader_parameter("basso", Color("5ab4b4"))
	for i in 17:   # la schiena del ponte
		var t := i / 16.0 * 2.0 - 1.0
		var y := 0.5 + (1.0 - t * t) * 0.9
		c.zona = 1 + i / 6
		c.scatola(Vector3(0.96, 0.5, 2.6), "pietra", Color("cfc4b0").darkened(0.06 * (i % 3)), Costruttore.xf(Vector3(t * 7.2, y - 0.25, 0.0), Vector3(0, 0, -t * 0.22)))
		for z: float in [-1.35, 1.35]:
			if z < 0 or absf(t) > 0.62:
				c.scatola(Vector3(0.96, 0.6, 0.24), "pietra", Color("bfb4a0").darkened(0.08 * (i % 2)), Costruttore.xf(Vector3(t * 7.2, y + 0.25, z), Vector3(0, 0, -t * 0.22)))
	for i in 11:   # l'arco
		var g := PI * i / 10
		c.scatola(Vector3(0.8, 0.5, 2.4), "pietra", Color("a89c8a"), Costruttore.xf(Vector3(cos(g) * 3.4, -1.0 + sin(g) * 1.75, 0), Vector3(0, 0, g - PI / 2)))
	for q: Array in [[-9.0, -3.0, 1.0], [9.6, -4.0, 1.2], [-13.0, 1.0, 1.1], [13.6, 0.6, 0.9], [-6.6, -9.0, 1.3], [6.0, -11.0, 1.2]]:   # meli in fiore
		c.zona = 5
		var p := Vector3(q[0], quota.call(q[0], q[1]), q[1])
		c.tratto(p, p + Vector3(0.2, 2.2 * q[2], 0), 0.24, 0.14, "legno", Color("6a4a38"), 7)
		for k in 7:
			c.sfera((0.95 - 0.06 * k) * q[2], "tela", Color("f8b8cc") if k % 2 else Color("ffdce6"), Costruttore.xf(p + Vector3(cos(k * 1.1) * 0.9, 2.5 + (k % 3) * 0.5, sin(k * 1.1) * 0.7) * q[2]), 9)
	_figura("aren", Vector3(-0.9, 1.4, 0.2), "dx")
	_figura("azzurra", Vector3(1.2, 1.38, 0.2), "sx")
	Arredi.polvere(quadro, Vector3(10, 3, 5), Vector3(0, 2.6, 0), Color(1, 0.86, 0.9, 0.9), 60, 0.09)
