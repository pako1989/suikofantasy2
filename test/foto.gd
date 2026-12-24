extends Node
## Avvia una scena in uno stato preciso e salva immagini. Uso:
## godot --path . res://test/foto.tscn -- luogo=santa_chiglia pos=0,3 segni=arrivo,campana dopo=60 file=/tmp/x.png

func _ready() -> void:
	var a := {}
	for s in OS.get_cmdline_user_args():
		var k := s.split("=")
		a[k[0]] = k[1]
	Gioco.storia = a.get("storia", "")
	if Gioco.storia != "":
		Gioco._aggiunte({})
	for s: String in a.get("segni", "").split(",", false):
		Gioco.segna(s)
	Gioco.dopo = a.get("scena", "")
	Gioco.scontro = a.get("scontro", "campana")
	if a.has("squadra"):
		Gioco.squadra = Array(a.squadra.split(","))
		Gioco.gruppo = Gioco.squadra.duplicate()
	Gioco.perle = Array(a.get("perle", "").split(",", false))
	Gioco.opzioni.qualita = int(a.get("qualita", "2"))
	var p := Vector2.INF
	if a.has("pos"):
		var q: PackedStringArray = a.pos.split(",")
		p = Vector2(float(q[0]), float(q[1]))
	get_parent().remove_child.call_deferred(self)
	await get_tree().process_frame
	_vai.call_deferred(a, p)

func _vai(a: Dictionary, p: Vector2) -> void:
	var albero := Engine.get_main_loop() as SceneTree
	albero.root.add_child(self)
	RenderingServer.render_loop_enabled = false   # si disegna solo quello che si salva
	Gioco.vai(a.luogo, p)
	for i in int(a.get("dopo", "50")):
		await albero.process_frame
	# azione=spallata,6,2,5,2 film=/tmp/f: muove il primo eroe, usa l'abilità e salva i fotogrammi
	if a.has("azione"):
		var b := albero.current_scene
		var q: PackedStringArray = a.azione.split(",")
		var chi: int = b.s.unita.find_custom(func(u: Dictionary) -> bool: return q[0] in u.abilita)
		var u: Dictionary = b.s.unita[chi]
		if q.size() > 3:
			u.c = Vector2i(int(q[3]), int(q[4]))
			b.fig[chi].position = b.centro(u.c)
		u.fiato = 5
		b._pulisci(b.sopra)
		RenderingServer.render_loop_enabled = true
		b.mostra(b.s.usa(u, q[0], Vector2i(int(q[1]), int(q[2]))))
		for i in int(a.get("n", "24")):
			await albero.process_frame
			await RenderingServer.frame_post_draw
			albero.root.get_texture().get_image().save_png("%s_%03d.png" % [a.film, i])
		albero.quit()
		return
	if a.has("chiama"):   # chiama=squarcio attesa=90: un momento di regia, senza aspettarne la fine
		for x: String in a.chiama.split(","):
			albero.current_scene.call(x)
		for i in int(a.get("attesa", "60")):
			await albero.process_frame
	if a.has("quadro"):   # quadro=torre riga=1: un quadro dell'introduzione
		var q := albero.current_scene
		Gioco.racconto = a.get("racconto", "inizio")
		await q.mostra(a.quadro)
		q._riga(q.TESTI[a.quadro][int(a.get("riga", "0"))])
		q.avanti()
		for i in int(a.get("attesa", "60")):
			await albero.process_frame
	if a.has("parla"):
		albero.current_scene.recita(a.parla)
		for i in int(a.get("attesa", "60")):
			await albero.process_frame
	if a.has("finestra"):   # opzioni, conferma
		var f: Control = MenuGioco.new(false) if a.finestra == "opzioni" else MenuGioco.new(true) if a.finestra != "conferma" else Conferma.new("Ricominciare da capo?", "Il salvataggio attuale verrà sostituito.", "Ricomincia", func() -> void: pass)
		albero.current_scene.ui.add_child(f)
		if a.finestra in ["diario", "squadra", "corde"]:
			f.call(a.finestra)
		if a.finestra == "mappe":   # finestra=mappe carta=via: la mappa di un luogo
			f.diario()
			var di: Diario = f.find_children("*", "Diario", true, false)[0]
			di._apri(a.get("sezione", "mappe"))
			var ma: Mappe = di.find_children("*", "Mappe", true, false)[0] if di.sezione == "mappe" else null
			if a.get("carta", "") == "terre":
				ma.terre()
			elif a.has("carta"):
				ma.luogo(a.carta)
		for i in 6:
			await albero.process_frame
	if a.has("mappa"):   # mappa=58,1.4,0: larghezza e centro (x, z) visti dall'alto, senza persone né pulsanti
		_dall_alto(albero.current_scene, a.mappa.split(","))
		await albero.process_frame
	Gioco._velo.visible = false
	RenderingServer.render_loop_enabled = true
	await albero.process_frame
	await albero.process_frame
	await RenderingServer.frame_post_draw
	print("PESO triangoli %d, disegni %d" % [Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME), Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)])
	albero.root.get_texture().get_image().save_png(a.get("file", "/tmp/foto.png"))
	print("chiamate di disegno ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), ", triangoli ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
	albero.quit()

## Il luogo visto dall'alto a 45 gradi, senza prospettiva: è la base delle mappe del Diario (strumenti/arte/mappe.py).
func _dall_alto(l: Luogo, q: PackedStringArray) -> void:
	l.set_process(false)
	l.ui.visible = false
	l._freccia.visible = false
	for n in l.get_children():
		if n is Figura:
			n.visible = false
	var e: Environment = (l.get_tree().get_first_node_in_group("ambiente") as WorldEnvironment).environment
	e.fog_enabled = false
	e.glow_enabled = false
	l.cam.attributes = null
	(l.get_tree().get_first_node_in_group("ambiente") as WorldEnvironment).camera_attributes = null
	l.cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	l.cam.keep_aspect = Camera3D.KEEP_WIDTH
	l.cam.size = float(q[0])
	l.cam.rotation = Vector3(-PI / 4, 0, 0)
	l.cam.position = Vector3(float(q[1]), 0, float(q[2])) + Vector3(0, 1, 1) * 60.0
