extends Node
## Stato della partita, opzioni, salvataggio, cambi di scena.

const SALVA := "user://salvataggio.json"
const OPZ := "user://opzioni.json"
const VERSIONE := 1

var segni: Dictionary = {}
var debiti: Array = []
var brodi := 1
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
		"conferma": [KEY_E, KEY_SPACE, JOY_BUTTON_A], "annulla": [KEY_X, KEY_BACKSPACE, JOY_BUTTON_B], "menu": [KEY_ESCAPE, KEY_M, JOY_BUTTON_START],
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
func salvataggio(p := SALVA) -> Dictionary:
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
	return d is Dictionary and int(d.get("versione", 0)) >= 1 and d.get("luogo") in ["santa_chiglia", "fondale"] \
		and d.get("segni") is Dictionary and d.get("debiti") is Array and d.get("punto") is Array and d.get("brodi") is float and d.get("secondi") is float

func salva() -> bool:
	return _scrivi(SALVA, {"versione": VERSIONE, "luogo": luogo, "punto": [punto.x, punto.y] if punto.is_finite() else [], "segni": segni, "debiti": debiti, "brodi": brodi, "secondi": int(secondi)})

func _notification(cosa: int) -> void:
	# il telefono può chiudere il gioco in qualsiasi momento dopo averlo messo in secondo piano
	if cosa == NOTIFICATION_APPLICATION_PAUSED and is_inside_tree() and not in_cambio:
		var l := get_tree().current_scene
		if l is Luogo and l.name in ["SantaChiglia", "Fondale"] and not l.occupato:
			punto = l.pos
			salva()

func nuova() -> void:
	segni = {}
	debiti = []
	brodi = 1
	secondi = 0.0
	punto = Vector2.INF
	vai("santa_chiglia")

func continua() -> void:
	var d := salvataggio()
	if d.is_empty():
		return nuova()
	segni = d.segni
	debiti = d.debiti
	brodi = int(d.brodi)
	secondi = d.secondi
	var p := Vector2(d.punto[0], d.punto[1]) if d.punto.size() == 2 else Vector2.INF
	vai(d.luogo, p)

func salva_opzioni() -> void:
	_scrivi(OPZ, opzioni)
	applica_opzioni()

# --- scene ---------------------------------------------------------------------

const SCENE := {"titolo": "res://ui/titolo.tscn", "santa_chiglia": "res://mondo/santa_chiglia.tscn", "fondale": "res://mondo/fondale.tscn", "battaglia": "res://battaglia/battaglia.tscn", "fine": "res://ui/fine.tscn"}

func vai(dove: String, p := Vector2.INF) -> void:
	if in_cambio:
		return
	in_cambio = true
	await velo(1.0, 0.45)
	if dove in ["santa_chiglia", "fondale"]:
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
