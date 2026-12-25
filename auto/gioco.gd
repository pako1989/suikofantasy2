extends Node
## Stato della partita, opzioni, salvataggio, cambi di scena.

const SALVA := "user://salvataggio.json"
const OPZ := "user://opzioni.json"
const VERSIONE := 2
const LUOGHI := ["santa_chiglia", "fondale", "secca", "lanterna", "sala", "nave", "strada", "via", "bracciamare", "relitto", "buonanotte", "casa", "ponteluce", "locanda", "salita", "chiocciola", "isola", "laboratorio", "magazzino", "archivio", "mezzomare", "incrocio", "faro_rovescio", "nodo",
	"ir_borgo", "ir_ancore", "ir_canne", "ir_citta", "ir_costole", "ir_corsa", "ir_dorso", "ir_lumaca"]
const PERLE := {
	"corallo": {"nome": "Perla di corallo", "testo": "+15% vita", "pv": 0.15},
	"ambra": {"nome": "Perla d'ambra", "testo": "+12% attacco", "att": 0.12},
	"madreperla": {"nome": "Madreperla", "testo": "+20% difesa", "dif": 0.2},
	"vento": {"nome": "Perla di vento", "testo": "+1 passo, turni un po' più rapidi", "mov": 1, "vel": 0.8},
	"scintilla": {"nome": "Perla di scintilla", "testo": "Il primo colpo diventa fulmine", "tipo": "fulmine"},
	"respiro": {"nome": "Perla di respiro", "testo": "Comincia con 2 fiati in più", "fiato": 2},
	"pioggia": {"nome": "Perla di pioggia", "testo": "+10% vita, +10% difesa", "pv": 0.1, "dif": 0.1},
	"sonno": {"nome": "Perla di sonno", "testo": "+25% vita, turni un po' più lenti", "pv": 0.25, "vel": -0.5},
	"ago": {"nome": "Perla d'ago", "testo": "+10% attacco, comincia con 1 fiato in più", "att": 0.1, "fiato": 1},
	"riflesso": {"nome": "Perla di riflesso", "testo": "+10% vita, +1 passo", "pv": 0.1, "mov": 1},
	"sera": {"nome": "Perla della sera", "testo": "+10% vita, comincia con 1 fiato in più", "pv": 0.1, "fiato": 1},
	"scoglio": {"nome": "Perla di scoglio", "testo": "+10% vita, +12% difesa", "pv": 0.1, "dif": 0.12},
	"brace": {"nome": "Perla di brace", "testo": "+18% attacco", "att": 0.18},
	"due_rive": {"nome": "Perla delle due rive", "testo": "+10% attacco, +15% difesa", "att": 0.1, "dif": 0.15},
	"lume": {"nome": "Perla di lume", "testo": "+15% vita, comincia con 1 fiato in più", "pv": 0.15, "fiato": 1},
	"doppia": {"nome": "Perla doppia", "testo": "+12% attacco, +12% vita, +12% difesa", "att": 0.12, "pv": 0.12, "dif": 0.12},
}

## Le storie a parte, da giocare dal titolo quando si vuole: ognuna con il suo salvataggio. "" è la storia di Nora.
const STORIE := {
	"iride": {"nome": "La strada di Iride", "sotto": "Una storia a parte, da giocare quando vuoi", "salva": "user://iride.json", "eroe": "iride15", "gruppo": ["iride15", "tazio", "nerina"],
		"prove": 3, "brodi": 0, "cibo": "Focaccia salata", "quaderno": "I nodi di Iride", "primo": "ir_borgo", "racconto": "iride", "fine": "ir_fine"},
}

## I racconti a quadri, prima del gioco e fra un capitolo e l'altro. se: quando compaiono nel Diario.
const RACCONTI := {
	"inizio": {"nome": "La storia fin qui", "se": "", "musica": "leggenda", "quadri": ["marca", "torre", "muro", "carta", "chiglia"]},
	"cap2": {"nome": "Quella notte", "se": "c2", "musica": "notte", "quadri": ["pentole", "fari", "asciutto"]},
	"cap3": {"nome": "Il bordo del foglio", "se": "c3", "musica": "notte", "quadri": ["sedie", "foglio", "riva"]},
	"cap4": {"nome": "Trecentodue", "se": "c4", "musica": "notte", "quadri": ["timbro", "forno", "flotte"]},
	"cap5": {"nome": "Due lune", "se": "c5", "musica": "notte", "quadri": ["lune", "credenza", "imbuto"]},
	"fine_capo": {"nome": "Il taglio", "se": "visto_capo", "musica": "silenzio", "quadri": ["capo_riva", "capo_tavola"]},
	"fine_riva": {"nome": "Una riva sola", "se": "visto_riva", "musica": "silenzio", "quadri": ["riva_una", "riva_molo"]},
	"fine_marea": {"nome": "Dopo, dopo", "se": "visto_marea", "musica": "silenzio", "quadri": ["marea_filo", "marea_scodella"]},
	"iride": {"nome": "Dove dorme il mare", "se": "", "storia": "iride", "musica": "guscio", "quadri": ["iride_mare", "iride_mani", "iride_nodo"]},
	"fine_nodo": {"nome": "Il nodo", "se": "visto_nodo", "musica": "nodo_finale", "quadri": ["minestra", "finestre", "in_ritardo"]},
}

var storia := ""                                   # quale storia a parte si sta giocando ("" = quella di Nora)
var segni: Dictionary = {}
var racconto := "inizio"
var dopo_intro := "santa_chiglia"                    # dove si va finito il racconto, e in che punto
var punto_intro := Vector2.INF
var debiti: Array = []
var brodi := 1
var gruppo: Array = ["nora", "lina", "ulisse"]     # chi è con Nora
var squadra: Array = ["nora", "lina", "ulisse"]    # chi scende in campo, al massimo quattro
var prove := 0                                     # scontri vinti: fanno salire il livello
var perle: Array = []                              # perle trovate
var corde: Dictionary = {}                         # chi -> perle legate alla sua arma
var lettere: Array = []
var letti: Dictionary = {}                         # voci del Diario già guardate -> righe viste
var scontro := "campana"
var dopo := ""                                     # scena da recitare appena si arriva nel prossimo luogo
var luogo := ""
var punto := Vector2.INF
var secondi := 0.0
var opzioni := {"musica": 0.85, "effetti": 0.85, "qualita": 2, "facile": false, "fps": false, "testo": 1, "fluidita": 0, "scossa": 2, "lampi": true}
var avviso_salva := ""   # perché l'ultimo caricamento non è riuscito, da mostrare nel titolo
var _fermo_fino := 0
var _velo: ColorRect
var _fps: Label
var in_cambio := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_tasti()
	var o: Variant = _leggi(OPZ)
	if o is Dictionary:
		opzioni.merge(o, true)
	var strato := CanvasLayer.new()
	strato.layer = 100
	add_child(strato)
	_velo = ColorRect.new()
	_velo.color = Color(0.05, 0.04, 0.1, 0)
	_velo.set_anchors_preset(Control.PRESET_FULL_RECT)
	_velo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	strato.add_child(_velo)
	_fps = Label.new()
	_fps.add_theme_font_size_override("font_size", 22)
	_fps.set_anchors_preset(Control.PRESET_CENTER_TOP)
	strato.add_child(_fps)
	applica_opzioni()

func _process(dt: float) -> void:
	secondi += dt
	if _fermo_fino > 0 and Time.get_ticks_msec() >= _fermo_fino:
		libera_tempo()
	if opzioni.fps:
		_fps.text = "%d fps" % Engine.get_frames_per_second()

func _tasti() -> void:
	var t := {
		"sinistra": [KEY_A, KEY_LEFT, JOY_BUTTON_DPAD_LEFT, [JOY_AXIS_LEFT_X, -1.0]], "destra": [KEY_D, KEY_RIGHT, JOY_BUTTON_DPAD_RIGHT, [JOY_AXIS_LEFT_X, 1.0]],
		"alto": [KEY_W, KEY_UP, JOY_BUTTON_DPAD_UP, [JOY_AXIS_LEFT_Y, -1.0]], "basso": [KEY_S, KEY_DOWN, JOY_BUTTON_DPAD_DOWN, [JOY_AXIS_LEFT_Y, 1.0]],
		"conferma": [KEY_E, KEY_SPACE, JOY_BUTTON_A], "annulla": [KEY_X, KEY_BACKSPACE, JOY_BUTTON_B], "ascolta": [KEY_Q, KEY_F, JOY_BUTTON_X], "menu": [KEY_ESCAPE, KEY_M, JOY_BUTTON_START],
	}
	for a: String in t:
		InputMap.add_action(a, 0.3)
		for i in t[a].size():
			var k: Variant = t[a][i]
			var e: InputEvent
			if k is Array:
				e = InputEventJoypadMotion.new()
				e.axis = k[0]
				e.axis_value = k[1]
			elif i == 2:
				e = InputEventJoypadButton.new()
				e.button_index = k
			else:
				e = InputEventKey.new()
				e.physical_keycode = k
			InputMap.action_add_event(a, e)

# --- segni della storia --------------------------------------------------------

func segna(s: String) -> void:
	segni[s] = true

func vale(cond: String) -> bool:
	for c in cond.split(" ", false):
		if c.begins_with("!"):
			if segni.has(c.substr(1)):
				return false
		elif not segni.has(c):
			return false
	return true

func unisci(id: String) -> void:
	if id not in gruppo:
		gruppo.append(id)
	if id not in squadra and squadra.size() < 4:
		squadra.append(id)

## Chi se ne va lascia le perle che portava.
func lascia(id: String) -> void:
	gruppo.erase(id)
	squadra.erase(id)
	corde.erase(id)
	for x: String in gruppo:   # il posto libero lo prende chi c'è
		if squadra.size() < 4 and x not in squadra:
			squadra.append(x)

func livello() -> int:
	return 1 + mini(prove, 30)

## Quello che le perle e il livello cambiano a un eroe.
func doni(id: String) -> Dictionary:
	var d := {"pv": 1.0 + 0.08 * (livello() - 1), "att": 1.0 + 0.06 * (livello() - 1), "dif": 1.0 + 0.05 * (livello() - 1), "vel": 0.0, "mov": 0, "fiato": 0, "tipo": ""}
	for p: String in corde.get(id, []):
		for k: String in PERLE[p]:
			if k == "tipo":
				d.tipo = PERLE[p].tipo
			elif d.has(k):
				d[k] += PERLE[p][k]
	return d

func perle_libere() -> Array:
	var r := perle.duplicate()
	for id: String in corde:
		for p: String in corde[id]:
			r.erase(p)
	return r

## Chi guida la storia in corso, e che cosa si mangia.
func eroe() -> String:
	return STORIE[storia].eroe if storia != "" else "nora"

func cibo() -> String:
	return STORIE[storia].cibo if storia != "" else "Brodo di Orso"

func file_salva() -> String:
	return STORIE[storia].salva if storia != "" else SALVA

# --- file ----------------------------------------------------------------------

func _leggi(p: String) -> Variant:
	if not FileAccess.file_exists(p):
		return null
	var j := JSON.new()
	return j.data if j.parse(FileAccess.get_file_as_string(p)) == OK else null

func _scrivi(p: String, d: Dictionary) -> bool:
	# prima un file provvisorio, poi lo scambio: un arresto a metà non rovina il salvataggio
	var f := FileAccess.open(p + ".tmp", FileAccess.WRITE)
	if f == null:
		return false
	if not f.store_string(JSON.stringify(d)):
		return false
	f.close()
	# il salvataggio precedente resta come copia, ma solo se è ancora buono
	if _leggi(p) is Dictionary:
		DirAccess.rename_absolute(p, p + ".bak")
	return DirAccess.rename_absolute(p + ".tmp", p) == OK

## L'ultimo salvataggio buono: se il file è rovinato si usa la copia precedente. Vuoto = niente da caricare.
func salvataggio(p := file_salva()) -> Dictionary:
	avviso_salva = ""
	for q: String in [p, p + ".bak"]:
		var d: Variant = _leggi(q)
		if d is Dictionary and int(d.get("versione", 0)) > VERSIONE:
			avviso_salva = "Il salvataggio viene da una versione più nuova del gioco: aggiorna l'app per continuare."
			return {}
		if _valido(d):
			if q != p:
				avviso_salva = "L'ultimo salvataggio era rovinato: ho recuperato quello precedente."
			return d
		if FileAccess.file_exists(q):
			avviso_salva = "Non riesco a leggere il salvataggio."
	return {}

func _valido(d: Variant) -> bool:
	return d is Dictionary and int(d.get("versione", 0)) >= 1 and d.get("luogo") in LUOGHI \
		and d.get("segni") is Dictionary and d.get("debiti") is Array and d.get("punto") is Array and d.get("brodi") is float and d.get("secondi") is float

## Il nome che Nora ha dato alla barca di Beppe. Vuoto finché non ne ha uno.
func nome_barca() -> String:
	return "Quasi" if vale("bp_quasi") else "Domani" if vale("bp_domani") else "Pina" if vale("bp_col_nome") else ""

func salva() -> bool:
	if luogo not in LUOGHI:
		return false
	return _scrivi(file_salva(), {"versione": VERSIONE, "luogo": luogo, "punto": [punto.x, punto.y] if punto.is_finite() else [], "segni": segni, "debiti": debiti, "brodi": brodi, "secondi": int(secondi),
		"gruppo": gruppo, "squadra": squadra, "prove": prove, "perle": perle, "corde": corde, "lettere": lettere, "letti": letti, "dopo": dopo, "storia": storia})

func _notification(cosa: int) -> void:
	# il telefono può chiudere il gioco in qualsiasi momento dopo averlo messo in secondo piano
	if cosa == NOTIFICATION_APPLICATION_PAUSED and is_inside_tree() and not in_cambio:
		var l := get_tree().current_scene
		if l is Luogo and l.salvabile and not l.occupato:
			punto = l.pos
			salva()

func nuova() -> void:
	segni = {}
	debiti = []
	secondi = 0.0
	_aggiunte({})
	punto = Vector2.INF
	Dialogo.storia.clear()
	if storia == "":
		brodi = 1
		introduzione("santa_chiglia")
		return
	var s: Dictionary = STORIE[storia]
	brodi = s.brodi
	prove = s.prove
	introduzione(s.primo, s.racconto)

## Un racconto a quadri, poi si va nel luogo indicato. Si può rivedere senza toccare la partita.
func introduzione(poi: String, quale := "inizio", p := Vector2.INF) -> void:
	racconto = quale
	dopo_intro = poi
	punto_intro = p
	vai("introduzione")

## Il capitolo a cui si è arrivati.
func capitolo() -> int:
	return 5 if segni.has("c5") else 4 if segni.has("c4") else 3 if segni.has("c3") else 2 if segni.has("c2") else 1

## Dal saluto di fine capitolo 1 si riparte la mattina dopo.
func capitolo_due() -> void:
	dopo = "c2_inizio"
	introduzione("santa_chiglia", "cap2", Vector2(11.4, 3.2))

## Dal saluto di fine capitolo 2: prima una cucina che Nora non ha ancora visto.
func capitolo_tre() -> void:
	segna("c3")
	dopo = ""
	introduzione("casa", "cap3")

## Dal saluto di fine capitolo 3: gli altri sono in città, chi è stato contato no.
func capitolo_quattro() -> void:
	segna("c4")
	dopo = ""
	lascia("sandro")
	lascia("cala")
	introduzione("magazzino", "cap4")

## Dal saluto di fine capitolo 4: la nave scende, e Nora non sa più come si chiama.
func capitolo_cinque() -> void:
	segna("c5")
	dopo = ""
	introduzione("buonanotte", "cap5", Vector2(1.6, 0.9))

## La scelta al nodo. Tre finali si raccontano subito; con il quarto la storia va avanti, sei mesi dopo.
func finale(quale: String) -> void:
	segna("esito_" + quale)
	dopo = ""
	if quale == "nodo":
		segna("ep")
		vai("santa_chiglia", Vector2(-0.6, 1.9) if vale("nora_qua") else Vector2(12.6, 3.4))
		return
	chiudi_storia(quale)

func chiudi_storia(quale: String) -> void:
	segna("visto_" + quale)
	segna("cap5")
	dopo = ""
	salva()
	introduzione("fine", "fine_" + quale)

## I finali già visti restano nel Diario; tutto il resto torna a com'era prima della scelta.
func torna_al_nodo() -> void:
	for x: String in segni.keys():
		if x.begins_with("esito_") or x.begins_with("ep_") or x in ["ep", "cap5", "nora_qua", "nora_la"]:
			segni.erase(x)
	for d: Dictionary in debiti:
		if d.id in ["nodo", "cena", "mela"]:
			d.fatto = false
	dopo = ""
	vai("nodo", Vector2(-1.2, 3.0))

func continua() -> void:
	var d := salvataggio()
	if d.is_empty():
		nuova()
		return
	segni = d.segni
	debiti = d.debiti
	brodi = int(d.brodi)
	secondi = d.secondi
	_aggiunte(d)
	if storia != "":
		if segni.has(STORIE[storia].fine):
			luogo = d.luogo
			vai("fine")
			return
	# fra un capitolo e l'altro si riparte dal saluto di fine capitolo
	elif segni.has("cap5") or segni.has("cap4") and not segni.has("c5") or segni.has("cap3") and not segni.has("c4") or segni.has("cap2") and not segni.has("c3") or segni.has("cap1") and d.luogo == "strada":
		luogo = d.luogo
		vai("fine")
		return
	var p := Vector2(d.punto[0], d.punto[1]) if d.punto.size() == 2 else Vector2.INF
	vai(d.luogo, p)

## I campi nati con la versione 2. Un salvataggio della prova li riceve con i valori di partenza.
func _aggiunte(d: Dictionary) -> void:
	var inizio: Array = STORIE[storia].gruppo if storia != "" else ["nora", "lina", "ulisse"]
	gruppo = _elenco(d, "gruppo", inizio.duplicate())
	squadra = _elenco(d, "squadra", inizio.duplicate())
	perle = _elenco(d, "perle", []).filter(func(x: Variant) -> bool: return PERLE.has(x))
	lettere = _elenco(d, "lettere", [])
	corde = d.corde if d.get("corde") is Dictionary else {}
	letti = d.letti if d.get("letti") is Dictionary else {}
	dopo = d.dopo if d.get("dopo") is String else ""
	prove = int(d.prove) if d.get("prove") is float else (1 if segni.has("campana") else 0)

func _elenco(d: Dictionary, k: String, base: Array) -> Array:
	return d[k] if d.get(k) is Array else base

func salva_opzioni() -> void:
	_scrivi(OPZ, opzioni)
	applica_opzioni()

# --- scene ---------------------------------------------------------------------

const SCENE := {"titolo": "res://ui/titolo.tscn", "santa_chiglia": "res://mondo/santa_chiglia.tscn", "fondale": "res://mondo/fondale.tscn", "secca": "res://mondo/secca.tscn", "lanterna": "res://mondo/lanterna.tscn", "sala": "res://mondo/sala.tscn", "nave": "res://mondo/nave.tscn", "strada": "res://mondo/strada.tscn",
	"via": "res://mondo/via.tscn", "bracciamare": "res://mondo/bracciamare.tscn", "relitto": "res://mondo/relitto.tscn", "buonanotte": "res://mondo/buonanotte.tscn", "casa": "res://mondo/casa.tscn", "ponteluce": "res://mondo/ponteluce.tscn", "locanda": "res://mondo/locanda.tscn", "laboratorio": "res://mondo/laboratorio.tscn", "salita": "res://mondo/salita.tscn", "chiocciola": "res://mondo/chiocciola.tscn", "isola": "res://mondo/isola.tscn",
	"magazzino": "res://mondo/magazzino.tscn", "archivio": "res://mondo/archivio.tscn", "mezzomare": "res://mondo/mezzomare.tscn", "incrocio": "res://mondo/incrocio.tscn", "faro_rovescio": "res://mondo/faro_rovescio.tscn", "nodo": "res://mondo/nodo.tscn",
	"ir_borgo": "res://mondo/ir_borgo.tscn", "ir_ancore": "res://mondo/ir_ancore.tscn", "ir_canne": "res://mondo/ir_canne.tscn", "ir_citta": "res://mondo/ir_citta.tscn", "ir_costole": "res://mondo/ir_costole.tscn", "ir_corsa": "res://mondo/ir_corsa.tscn", "ir_dorso": "res://mondo/ir_dorso.tscn", "ir_lumaca": "res://mondo/ir_lumaca.tscn",
	"battaglia": "res://battaglia/battaglia.tscn", "fine": "res://ui/fine.tscn", "introduzione": "res://ui/introduzione.tscn"}

func vai(dove: String, p := Vector2.INF) -> void:
	if in_cambio:
		return
	in_cambio = true
	await velo(1.0, 0.45)
	if dove in LUOGHI:
		luogo = dove
		punto = p
	get_tree().paused = false
	get_tree().change_scene_to_file(SCENE[dove])
	await get_tree().scene_changed
	for i in 3:
		await get_tree().process_frame
	in_cambio = false
	velo(0.0, 0.7)

func velo(a: float, t: float) -> void:
	var w := create_tween()
	w.tween_property(_velo, "color:a", a, t)
	await w.finished

# --- grafica -------------------------------------------------------------------

## Fermo breve sul colpo. Un solo proprietario del tempo: due colpi vicini non si disturbano.
func fermo_colpo(ms := 55) -> void:
	_fermo_fino = maxi(_fermo_fino, Time.get_ticks_msec() + ms)
	Engine.time_scale = 0.08

func libera_tempo() -> void:
	_fermo_fino = 0
	Engine.time_scale = 1.0

func applica_opzioni() -> void:
	_fps.visible = opzioni.fps
	Engine.max_fps = 60 if int(opzioni.fluidita) == 0 else 0
	var v := get_viewport()
	var q := int(opzioni.qualita)
	v.scaling_3d_scale = [0.6, 0.8, 1.0][q]
	v.msaa_3d = [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_2X][q]
	for n: Light3D in get_tree().get_nodes_in_group("lumi"):
		n.visible = q > 0 or n.get_index() % 2 == 0
	for n: WorldEnvironment in get_tree().get_nodes_in_group("ambiente"):
		n.environment.glow_enabled = q > 0
		if n.camera_attributes is CameraAttributesPractical:
			n.camera_attributes.dof_blur_far_enabled = q == 2
	for n: DirectionalLight3D in get_tree().get_nodes_in_group("sole"):
		n.shadow_enabled = q > 0
	Suoni.volumi(float(opzioni.musica), float(opzioni.effetti))
