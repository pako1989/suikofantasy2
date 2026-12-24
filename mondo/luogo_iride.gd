class_name LuogoIride
extends Luogo
## Un posto visto da Iride: il palmo a terra dice quello che gli occhi non vedono.
## Echi: segni sul terreno che compaiono solo quando si ascolta, e poi si spengono.

const CAROVANA := ["tazio", "nerina", "ottavio", "costanzo"]
const DURA := 6.5                     # quanto restano gli echi
const PORTATA := 13.0                 # fin dove sente
var echi: Array[Dictionary] = []      # {p, r, col, se, segna, passi, nodo}
var ultimo_ascolto := -99.0           # secondi, per le prove e per chi reagisce
var _orologio := 0.0
var _pausa := 0.0
var _basso: Tween
var _anelli: Array[MeshInstance3D] = []

func _init() -> void:
	eroe = "iride15"

func _ready() -> void:
	super()
	if sfondo:
		return
	comandi.ascolta.connect(ascolta)
	for i in 3:
		var m := MeshInstance3D.new()
		var t := TorusMesh.new()
		t.inner_radius = 0.94
		t.outer_radius = 1.0
		t.rings = 48
		t.ring_segments = 4
		m.mesh = t
		m.material_override = _luminoso(Color("8ff0e4"))
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.visible = false
		add_child(m)
		_anelli.append(m)

static func _luminoso(col: Color) -> StandardMaterial3D:
	var s := StandardMaterial3D.new()
	s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	s.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	s.albedo_color = col
	s.disable_fog = true
	s.no_depth_test = true
	return s

## Qualcosa sotto la sabbia. segna = segno della storia che si accende quando lo si sente.
func eco(p: Vector2, r := 0.45, col := Color("8ff0e4"), se := "", segna := "", passi := false) -> Dictionary:
	var d := {"p": p, "r": r, "col": col, "se": se, "segna": segna, "passi": passi, "nodo": null, "da": -99.0}
	echi.append(d)
	return d

func _disegna_eco(d: Dictionary) -> void:
	var n := Node3D.new()
	var mat := _luminoso(d.col)
	d.mat = mat
	for i in 3 if d.passi else 2:
		var m := MeshInstance3D.new()
		if d.passi:
			var q := SphereMesh.new()
			q.radius = 0.13
			q.height = 0.26
			q.radial_segments = 10
			q.rings = 4
			m.mesh = q
			m.scale = Vector3(0.8, 0.12, 1.3)
			m.position = Vector3(-0.3 + i * 0.3, 0.06, 0.14 * (1 if i % 2 else -1))
		else:
			var t := TorusMesh.new()
			t.outer_radius = d.r * (1.0 - i * 0.45)
			t.inner_radius = t.outer_radius * 0.8
			t.rings = 24
			t.ring_segments = 4
			m.mesh = t
		m.material_override = mat
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.add_child(m)
	d.nodo = n
	add_child(n)

func puo_ascoltare() -> bool:
	return Gioco.vale("ir_ascolta") and not Gioco.vale("ir_dor_vinto")

func ascolta() -> void:
	if occupato or Gioco.in_cambio or not puo_ascoltare() or _pausa > 0.0:
		return
	_ascolta_ora()

func _ascolta_ora() -> void:
	_pausa = 1.1
	ultimo_ascolto = _orologio
	meta = null
	nora.suona("magia", true)
	Suoni.fx("tamburo", 0.55, 0.9)
	_silenzio()
	var c0 := Vector3(pos.x, suolo(pos) + 0.08, pos.y)
	for i in _anelli.size():
		var m := _anelli[i]
		m.visible = true
		m.position = c0
		m.scale = Vector3(0.1, 1.0, 0.1)
		var w := m.create_tween()
		w.tween_interval(i * 0.22)
		w.tween_method(func(t: float) -> void:
			var r := 0.3 + t * PORTATA
			m.scale = Vector3(r, 1.0, r)
			m.material_override.albedo_color.a = (1.0 - t) * (0.85 - i * 0.2), 0.0, 1.0, 1.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		w.tween_callback(m.hide)
	for d in echi:
		var q: float = d.p.distance_to(pos)
		if q > PORTATA or d.se != "" and not Gioco.vale(d.se):
			continue
		if d.nodo == null:
			_disegna_eco(d)
		d.da = _orologio + q / PORTATA * 0.9
		if d.segna != "":
			Gioco.segna(d.segna)
	_sentito()

## Per i luoghi che reagiscono all'ascolto.
func _sentito() -> void:
	pass

## Il mondo degli altri si allontana per un momento, come lo sente lei.
func _silenzio() -> void:
	if _basso:
		_basso.kill()
	var i := AudioServer.get_bus_index(&"Sordina")
	_basso = create_tween()
	_basso.tween_method(func(db: float) -> void: AudioServer.set_bus_volume_db(i, db), AudioServer.get_bus_volume_db(i), -22.0, 0.15)
	_basso.tween_interval(1.0)
	_basso.tween_method(func(db: float) -> void: AudioServer.set_bus_volume_db(i, db), -22.0, 0.0, 0.8)

func _exit_tree() -> void:
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index(&"Sordina"), 0.0)

func _process(dt: float) -> void:
	super(dt)
	dt = minf(dt, 0.05)
	_orologio += dt
	_pausa = maxf(0.0, _pausa - dt)
	comandi.ascolto.visible = puo_ascoltare()
	for d in echi:
		if d.nodo == null:
			continue
		var t: float = _orologio - d.da
		d.nodo.visible = t > 0.0 and t < DURA
		if d.nodo.visible:
			d.nodo.position = Vector3(d.p.x, suolo(d.p) + 0.07, d.p.y)
			d.mat.albedo_color = Color(d.col, minf(1.0, t * 5.0) * smoothstep(DURA, DURA - 1.5, t) * (0.7 + 0.3 * sin(_orologio * 5.0 + d.p.x)))
			var k := 1.0 if d.passi else 0.9 + 0.12 * sin(_orologio * 4.0 + d.p.x * 2.0)
			d.nodo.scale = Vector3(k, 1.0, k)

func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("ascolta"):
		ascolta()
	else:
		super(e)

## La prima volta la prova succede dentro la scena.
func mostra_ascolta() -> void:
	dialogo.nascondi()
	_ascolta_ora()
	await get_tree().create_timer(2.0).timeout

## Chi cammina con lei: tutta la carovana, e Pepe da quando è uscito dalla pentola.
func carovana() -> void:
	seguaci(CAROVANA + (["pepe"] if Gioco.vale("ir_can_visto") else []))

## Prima volta in un posto: il cartello, e la scena d'arrivo.
func arrivo(segno: String, nome: String, sotto: String, scena: String) -> void:
	if not Gioco.vale(segno):
		Gioco.segna(segno)
		cartello(nome, sotto)
		Gioco.dopo = scena

## Riporta tutti in un punto, asciutti o quasi.
func riporta(p: Vector2) -> void:
	await Gioco.velo(1.0, 0.25)
	pos = p
	nora.position = Vector3(p.x, suolo(p), p.y)
	for i in scia.size():
		scia[i] = p
	for i in compagni.size():
		var q := p + Vector2(-0.8 * (i + 1), 0.25 - 0.4 * i)
		if not libero(q):
			q = p + Vector2(-0.3 * i, 0.0)
		compagni[i].position = Vector3(q.x, suolo(q), q.y)
	_camera(1.0)
	await Gioco.velo(0.0, 0.35)

# --- pezzi di fondale -----------------------------------------------------------

func perla(p: Vector2, y: float, scena: String, segno: String, col := Color("ffd0b0"), sentita := "") -> void:
	if not Gioco.vale(segno):
		if sentita == "":
			c.sfera(0.13, "lume", col, Arredi.T(Vector3(p.x, y + 0.14, p.y)), 9)
			c.alone(Vector3(p.x, y + 0.2, p.y + 0.2), 1.5, Color(col, 0.5))
		else:
			eco(p, 0.35, Color("ffd9a0"), "!" + segno, sentita)
	punto(p, 1.6, "Scava" if sentita != "" else "Raccogli", recita.bind(scena), ("!%s %s" % [segno, sentita]).strip_edges(), 0.8)

func tavola(p: Vector2, scena: String, ry := 0.0) -> void:
	Arredi.tavola_segni(c, p.x, p.y, quota(p.x, p.y), ry)
	c.blocca(p, Vector2(0.55, 0.12))
	punto(p, 1.8, "Leggi", recita.bind(scena), "", 1.9)
