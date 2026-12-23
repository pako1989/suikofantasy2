extends Node
## Musica con dissolvenza e un piccolo gruppo di canali per gli effetti.

var _musica: AudioStreamPlayer
var _altra: AudioStreamPlayer
var _canali: Array[AudioStreamPlayer] = []
var _ora := ""
var _vol := 0.7
var _fx := 0.8

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_musica = AudioStreamPlayer.new()
	_altra = AudioStreamPlayer.new()
	add_child(_musica)
	add_child(_altra)
	for i in 8:
		var c := AudioStreamPlayer.new()
		add_child(c)
		_canali.append(c)

func volumi(m: float, e: float) -> void:
	_vol = m
	_fx = e
	if _musica:
		_musica.volume_linear = m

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
	w.tween_property(_musica, "volume_linear", _vol, 1.2)

func fx(nome: String, tono := 1.0, vol := 1.0) -> void:
	var p := "res://suoni/%s.wav" % nome
	if not ResourceLoader.exists(p):
		return
	for c in _canali:
		if not c.playing:
			c.stream = load(p)
			c.pitch_scale = tono * randf_range(0.96, 1.04)
			c.volume_linear = _fx * vol
			c.play()
			return
