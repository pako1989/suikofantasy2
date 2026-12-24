extends Node
## Musica con dissolvenza e un piccolo gruppo di canali per gli effetti.
## Canali: Musica -> Sordina -> Master, Effetti -> Master. La sordina abbassa la musica nei dialoghi
## senza toccare il volume scelto dal giocatore. In fondo un limitatore evita che i suoni sommati gracchino.

# correzione in dB per portare ogni brano a -18 LUFS (misurati con ffmpeg ebur128)
const PAREGGIO := {"battaglia": -3.6, "capo": -4.2, "fondale": -6.0, "lanterna": -4.2, "notte": -7.0, "silenzio": -4.0, "villaggio": -5.4,
	"bracciamare": -2.8, "bracciamare_sera": -5.9, "schiena": -6.1, "buonanotte": -5.0, "leggenda": -2.2,
	"ponteluce": -6.4, "ponteluce_giorno": -5.9, "casa": -3.7, "locanda": -4.4, "officina": -2.3, "ponte_notte": -4.9,
	"magazzino": -6.5, "archivio": -4.1, "citta_buia": -5.9, "mezzomare": -4.6,
	"incrocio": -6.3, "faro_rovescio": -2.4, "nodo": -3.1, "nodo_finale": -2.4, "telaio": -3.1, "primavera": -5.0, "guscio": -3.9, "portoalto": -5.3}

var _musica: AudioStreamPlayer
var _altra: AudioStreamPlayer
var _canali: Array[AudioStreamPlayer] = []
var _ora := ""
var _sordina: Tween

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_canale(&"Sordina", &"Master")
	_canale(&"Musica", &"Sordina")
	_canale(&"Effetti", &"Master")
	var lim := AudioEffectHardLimiter.new()
	lim.ceiling_db = -1.0
	AudioServer.add_bus_effect(0, lim)
	_musica = AudioStreamPlayer.new()
	_altra = AudioStreamPlayer.new()
	_musica.bus = &"Musica"
	_altra.bus = &"Musica"
	add_child(_musica)
	add_child(_altra)
	for i in 8:
		var c := AudioStreamPlayer.new()
		c.bus = &"Effetti"
		add_child(c)
		_canali.append(c)

func _canale(nome: StringName, verso: StringName) -> void:
	var i := AudioServer.bus_count
	AudioServer.add_bus(i)
	AudioServer.set_bus_name(i, nome)
	AudioServer.set_bus_send(i, verso)

func volumi(m: float, e: float) -> void:
	for x: Array in [[&"Musica", m], [&"Effetti", e]]:
		var i := AudioServer.get_bus_index(x[0])
		AudioServer.set_bus_mute(i, x[1] <= 0.0)
		# al quadrato: il cursore si sente su tutta la corsa, non solo in fondo
		if x[1] > 0.0:
			AudioServer.set_bus_volume_linear(i, x[1] * x[1])

## Abbassa la musica mentre si legge un dialogo.
func sordina(si: bool) -> void:
	if _sordina:
		_sordina.kill()
	var i := AudioServer.get_bus_index(&"Sordina")
	_sordina = create_tween()
	_sordina.tween_method(func(db: float) -> void: AudioServer.set_bus_volume_db(i, db), AudioServer.get_bus_volume_db(i), -5.0 if si else 0.0, 0.4)

func musica(nome: String) -> void:
	if nome == _ora:
		return
	_ora = nome
	var vecchia := _musica
	_musica = _altra
	_altra = vecchia
	var w := create_tween().set_parallel()
	w.tween_property(vecchia, "volume_linear", 0.0, 1.2)
	w.chain().tween_callback(func() -> void:
		if _altra == vecchia: vecchia.stop())
	var p := "res://suoni/%s.ogg" % nome
	if nome == "" or not ResourceLoader.exists(p):
		return
	var s: AudioStreamOggVorbis = load(p)
	s.loop = true
	_musica.stream = s
	_musica.volume_linear = 0.0
	_musica.play()
	w.tween_property(_musica, "volume_linear", db_to_linear(PAREGGIO.get(nome, 0.0)), 1.2)

func fx(nome: String, tono := 1.0, vol := 1.0) -> void:
	var p := "res://suoni/%s.wav" % nome
	if not ResourceLoader.exists(p):
		return
	for c in _canali:
		if not c.playing:
			c.stream = load(p)
			c.pitch_scale = tono * randf_range(0.96, 1.04)
			c.volume_linear = vol
			c.play()
			return
