extends Luogo
## Ponteluce: un paese in piedi nell'acqua, senza una finestra accesa. Di sera, la mattina dopo, e l'ultima notte.

enum {SERA, MATTINA, NOTTE}
const RIVA := 0.3
const PONTE := Rect2(-7.2, 1.0, 6.6, 2.4)
const PORTA := Vector2(9.6, -1.9)        # la casa azzurra
const LOCANDA := Vector2(5.4, -2.2)
var ora := SERA
var mare := -0.3
var acqua: ShaderMaterial
var folla: Array[Figura] = []

func quota(x: float, z: float) -> float:
	if x > -7.0 and x < -0.8:
		return -1.2
	if z > 7.6 or x < -17.4:
		return -1.4
	return RIVA

func costruisci() -> void:
	ora = NOTTE if Gioco.vale("p_notte") else MATTINA if Gioco.vale("p_mattina") else SERA
	limiti = Rect2(-17.0, -3.4, 37.6, 10.8)
	limiti_cam = Rect2(-11.0, 0.4, 25.0, 4.6)
	mare = [-0.3, -0.1 if not Gioco.vale("lista_fatta") else 0.16, 0.42][ora]
	if pos == Vector2.ZERO:
		pos = [Vector2(-11.0, 2.8), Vector2(5.0, 0.6), Vector2(9.8, 0.7)][ora]
	if ora == MATTINA:
		ambiente({"alto": Color("7fa0b4"), "mezzo": Color("c8d4cc"), "basso": Color("f0e2c8"), "sole_col": Color("fff4dc"), "sole": Vector3(0.4, 0.16, -1), "stelle": 0.0, "ambiente": Color("c4d0dc"), "forza_ambiente": 0.9, "nebbia": Color("c4d0cc"), "luce": Color("fff0d4"), "forza": 1.5, "angolo": Vector3(-42, 40, 0), "da": 24.0, "a": 90.0})
	elif ora == SERA:
		ambiente({"alto": Color("0c1030"), "mezzo": Color("3a3a72"), "basso": Color("a07898"), "sole_col": Color("d8c8f0"), "sole": Vector3(-0.4, 0.2, -1), "stelle": 1.5, "ambiente": Color("9a98d4"), "forza_ambiente": 0.75, "nebbia": Color("4a4a80"), "luce": Color("b8b8ff"), "forza": 0.8, "angolo": Vector3(-42, -36, 0), "da": 22.0, "a": 84.0})
	else:
		ambiente({"alto": Color("04061a"), "mezzo": Color("101840"), "basso": Color("2a3464"), "sole_col": Color("a8b8e8"), "sole": Vector3(-0.4, 0.3, -1), "stelle": 1.9, "ambiente": Color("7686cc"), "forza_ambiente": 0.62, "nebbia": Color("141c44"), "luce": Color("8ea4f0"), "forza": 0.55, "angolo": Vector3(-46, -30, 0), "da": 20.0, "a": 76.0})
	acqua = Costruttore.acqua(self, Costruttore.assi(-30, 32, 0.8, 200), Costruttore.assi(-22, 14, 0.6, 80), func(x: float, z: float) -> float: return quota(x, z) if z > -9.0 else -1.4, 3)
	(get_node("Acqua") as Node3D).position.y = mare
	acqua.set_shader_parameter("quota", mare)
	if ora != MATTINA:
		acqua.set_shader_parameter("cielo", Color("6a70b8") if ora == SERA else Color("3a4a90"))
		acqua.set_shader_parameter("basso", Color("2a4a78") if ora == SERA else Color("16305e"))
		acqua.set_shader_parameter("fondo", Color("121c44") if ora == SERA else Color("0a1230"))
		acqua.set_shader_parameter("schiuma", Color("a8b0e0"))
	_piani()
	_case()
	_molo()
	_ponte()
	_diga()
	Arredi.polvere(self, Vector3(15, 3, 6), Vector3(2, 2, 2), Color(1, 0.95, 0.8, 0.5) if ora == MATTINA else Color(0.75, 0.85, 1.0, 0.5), 45, 0.05)
	match ora:
		SERA: _sera()
		MATTINA: _mattina()
		NOTTE: _notte()
	if ora == SERA and not Gioco.vale("p_arrivo"):
		cartello("Ponteluce", "Dall'altra parte")
		Gioco.dopo = "p_inizio"
	elif ora == MATTINA and not Gioco.vale("m_inizio"):
		Gioco.dopo = "m_inizio"
	elif ora == NOTTE and not Gioco.vale("n_inizio"):
		Gioco.dopo = "n_inizio"

func _piani() -> void:
	for lato: Array in [[-17.0, 5, 1], [0.2, 11, 2]]:   # la riva del molo e la piazza
		c.zona = lato[2]
		for i: int in lato[1]:
			for k in 7:
				var col := Color("b8a890").darkened(fposmod(i * 0.37 + k * 0.23, 0.18))
				c.scatola(Vector3(1.94, 1.6, 1.62), "ciottoli" if k in [2, 3, 4] else "pietra", col, Arredi.T(Vector3(lato[0] + 1.0 + i * 2.0, RIVA - 0.8, -2.8 + k * 1.66)))
		c.scatola(Vector3(lato[1] * 2.0 - 0.1, 0.5, 11.4), "pietra", Color("6a5e54"), Arredi.T(Vector3(lato[0] + lato[1], RIVA - 0.31, 2.2)))
		c.scatola(Vector3(lato[1] * 2.0, 1.8, 0.4), "pietra", Color("8a7e78"), Arredi.T(Vector3(lato[0] + lato[1], RIVA - 0.95, 8.0)))
	c.zona = 3
	c.scatola(Vector3(60, 1.6, 8.0), "pietra", Color("8a8078"), Arredi.T(Vector3(2, RIVA - 0.85, -7.6)))

## Una casa del paese: finestre scure, la riga dell'acqua segnata sul muro.
func _casa(x: float, z: float, w: float, h: float, col: Color, seme: int, porta := true) -> void:
	Arredi.torre(c, Vector3(x, RIVA, z), w, h, col, 0.0, seme, porta, false)
	c.scatola(Vector3(w + 0.04, 0.7, w * 0.8 + 0.04), "intonaco", col.darkened(0.3), Arredi.T(Vector3(x, RIVA + 0.7, z)))

func _case() -> void:
	var muri := [Color("e8b8a0"), Color("b8ccb0"), Color("e8d49c"), Color("c0b8d8"), Color("dca890")]
	c.zona = 4
	for q: Array in [[-15.4, 3.8, 5.4, 0], [-11.4, 3.6, 4.2, 1], [14.2, 3.8, 4.4, 2]]:
		_casa(q[0], -5.4, q[1], q[2], muri[q[3]], q[3] + 1)
	c.zona = 5
	for i in 13:   # le file dietro, più in alto e più scure
		_casa(-24.0 + i * 4.4, -12.4 - (i % 2) * 1.6, 3.8, 5.6 + (i * 5 % 4) * 0.9, muri[i % 5].darkened(0.12), i, false)
	c.zona = 6
	for i in 11:
		Arredi.torre(c, Vector3(-28.0 + i * 6.0, RIVA + 1.6, -22.0), 4.6, 6.4 + (i * 7 % 5) * 1.1, muri[(i + 2) % 5].darkened(0.25), 0.0, i + 2, false, false)
	_locanda()
	# la casa dalla porta azzurra
	c.zona = 8
	_casa(PORTA.x, -5.0, 4.4, 3.4, Color("f0e4cc"), 1, false)
	var o := Arredi.T(Vector3(PORTA.x, RIVA, -3.22))
	c.scatola(Vector3(1.3, 2.1, 0.14), "legno", Arredi.TRAVE, o * Arredi.T(Vector3(0, 1.05, 0)))
	c.scatola(Vector3(1.05, 1.9, 0.14), "assi", Color("4f9cc8"), o * Arredi.T(Vector3(0, 0.98, 0.04)))
	c.scatola(Vector3(1.05, 0.5, 0.15), "assi", Color("8ab0bc"), o * Arredi.T(Vector3(0, 0.27, 0.045)))   # scrostata in basso
	c.sfera(0.06, "metallo", Color("e6bd62"), o * Arredi.T(Vector3(0.36, 1.0, 0.16)), 6)
	c.scatola(Vector3(1.8, 0.2, 0.7), "pietra", Color("cbbca8"), o * Arredi.T(Vector3(0, 0.08, 0.4)))
	# la grondaia di Elio, più nuova di tutto il resto
	c.tratto(Vector3(PORTA.x - 2.4, 3.9, -3.0), Vector3(PORTA.x + 2.3, 3.7, -3.0), 0.09, 0.09, "metallo", Color("c8864a"))
	c.tratto(Vector3(PORTA.x + 2.3, 3.7, -3.0), Vector3(PORTA.x + 2.3, 0.4, -3.0), 0.08, 0.08, "metallo", Color("c8864a"))
	for x: float in [-1.6, 1.6]:
		c.scatola(Vector3(0.8, 0.24, 0.3), "legno", Arredi.LEGNO, o * Arredi.T(Vector3(x, 0.8, 0.1)))
		for k in 4:
			c.sfera(0.09, "tela", [Color("e2604e"), Color("f2c452"), Color("f4ead6"), Color("7fa86c")][k], o * Arredi.T(Vector3(x - 0.27 + k * 0.18, 0.98, 0.14)), 6)
	# muri e pali da non attraversare
	for q: Array in [[-13.6, -4.6, 4.6, 1.4], [3.6, -4.6, 3.9, 1.5], [9.6, -4.6, 2.3, 1.3], [14.2, -4.6, 2.0, 1.3]]:
		c.blocca(Vector2(q[0], q[1]), Vector2(q[2], q[3]))

func _locanda() -> void:
	c.zona = 7
	var o := Arredi.T(Vector3(3.6, RIVA, -5.4))
	c.scatola(Vector3(7.4, 4.0, 4.0), "intonaco", Color("e8caa0"), o * Arredi.T(Vector3(0, 2.0, 0)))
	c.scatola(Vector3(7.5, 0.7, 4.1), "intonaco", Color("a88a70"), o * Arredi.T(Vector3(0, 0.5, 0)))
	c.scafo(9.4, 6.0, 2.6, 1.0, Color("a8503c"), o * Arredi.T(Vector3(0, 3.9, 0)))
	for x: float in [-3.6, -0.2, 3.6]:
		c.scatola(Vector3(0.22, 4.0, 0.2), "legno", Arredi.TRAVE, o * Arredi.T(Vector3(x, 2.0, 2.02)))
	c.scatola(Vector3(7.4, 0.2, 0.2), "legno", Arredi.TRAVE, o * Arredi.T(Vector3(0, 3.8, 2.04)))
	c.scatola(Vector3(1.4, 2.2, 0.12), "assi", Color("7a4a34"), o * Arredi.T(Vector3(1.8, 1.1, 2.04)))
	c.scatola(Vector3(2.0, 0.6, 0.1), "assi", Color("f1e0b8"), o * Arredi.T(Vector3(1.8, 2.9, 2.14)))
	# la finestra grande: l'unica che si vede da tutto il paese
	var accesa := Gioco.vale("loc_finestra")
	c.scatola(Vector3(2.7, 2.0, 0.1), "legno", Arredi.TRAVE, o * Arredi.T(Vector3(-1.9, 1.9, 2.03)))
	c.scatola(Vector3(2.4, 1.7, 0.1), "vetro" if accesa else "metallo", Color("ffcf80") if accesa else Color("2a3454"), o * Arredi.T(Vector3(-1.9, 1.9, 2.06)))
	for i in 2:
		c.scatola(Vector3(0.08, 1.7, 0.12), "legno", Arredi.TRAVE, o * Arredi.T(Vector3(-2.3 + i * 0.8, 1.9, 2.08)))
	if accesa:
		c.alone(o * Vector3(-1.9, 1.9, 2.6), 5.4 if ora == NOTTE else 3.0, Color(1.0, 0.8, 0.45, 0.65))
		c.luce(o * Vector3(-1.9, 1.9, 3.4), Color("ffce80"), 3.4 if ora == NOTTE else 1.2, 12.0)
	# la panca con le tre tazze
	c.scatola(Vector3(2.4, 0.1, 0.5), "assi", Arredi.LEGNO, Arredi.T(Vector3(1.8, RIVA + 0.5, -2.3)))
	for x: float in [0.8, 2.8]:
		c.scatola(Vector3(0.12, 0.5, 0.4), "legno", Arredi.TRAVE, Arredi.T(Vector3(x, RIVA + 0.25, -2.3)))
	for i in 3:
		c.cilindro(0.09, 0.07, 0.14, "intonaco", [Color("e8e0d0"), Color("8ab0bc"), Color("d08a70")][i], Arredi.T(Vector3(1.3 + i * 0.5, RIVA + 0.62, -2.25)), 8)
	c.blocca(Vector2(1.8, -2.3), Vector2(1.2, 0.3))

func _molo() -> void:
	c.zona = 10
	for x: float in [-16.0, -10.4, -8.0]:
		c.cilindro(0.2, 0.24, 0.8, "legno", Arredi.TRAVE, Arredi.T(Vector3(x, RIVA + 0.4, 7.2)), 8)
	# la scalinata che scende nell'acqua, un anno per gradino
	for i in 6:
		c.scatola(Vector3(3.0, 0.3, 0.5), "pietra", Color("cbbca8").darkened(0.05 * i), Arredi.T(Vector3(-13.4, RIVA - 0.12 - i * 0.24, 8.1 + i * 0.46)))
	c.scatola(Vector3(0.3, 1.5, 2.6), "pietra", Color("a89a8c"), Arredi.T(Vector3(-15.1, RIVA - 0.1, 8.6)))
	# la barca nera con la cuccia, e le navi al largo
	if ora != NOTTE:
		c.scafo(7.6, 2.8, 1.9, -1.0, Color("26283e"), Arredi.T(Vector3(-10.2, 1.0, 10.4)))
		c.scatola(Vector3(0.8, 0.6, 0.7), "assi", Arredi.LEGNO, Arredi.T(Vector3(-8.0, 1.1, 10.2)))
	for i in 5:
		Arredi.nave_muta(c, Vector3(-46.0 + i * 8.5, -1.0, -30.0 - (i % 2) * 7.0), 10.0, 0.2)
	for q: Array in [[-16.2, 1.0, 0.8], [-15.6, 0.2, 0.6], [16.6, 5.8, 0.8]]:
		Arredi.cassa(c, q[0], q[1], RIVA, q[2], q[0])
	Arredi.barile(c, 0.9, 6.6, RIVA)
	Arredi.barile(c, 12.4, 6.8, RIVA)

func _ponte() -> void:
	c.zona = 11
	passerelle.append({"r": PONTE, "y": 0.62})
	for i in 12:
		c.scatola(Vector3(0.52, 0.12, 2.5), "assi", Arredi.LEGNO.darkened(fposmod(i * 0.41, 0.24)), Arredi.T(Vector3(PONTE.position.x + 0.3 + i * 0.55, 0.56, 2.2), Vector3(0, 0.03 * (i % 3 - 1), 0)))
	for z: float in [1.0, 3.4]:
		c.tratto(Vector3(PONTE.position.x, 1.5 if z < 2 else 1.0, z), Vector3(PONTE.end.x, 1.5 if z < 2 else 1.0, z), 0.07, 0.07, "legno", Arredi.TRAVE)
		for i in 5:
			c.scatola(Vector3(0.14, 2.6 if z < 2 else 2.0, 0.14), "legno", Arredi.TRAVE, Arredi.T(Vector3(PONTE.position.x + 0.1 + i * 1.6, 0.25, z)))
	for s: float in [-7.5, -0.4]:   # le due rampe
		c.scatola(Vector3(0.9, 0.3, 2.5), "pietra", Color("a89a8c"), Arredi.T(Vector3(s, 0.4, 2.2)))
	if ora == MATTINA:   # assi e cassette sull'acqua alta
		for i in 6:
			c.scatola(Vector3(1.5, 0.08, 0.5), "assi", Arredi.LEGNO.darkened(0.1 * (i % 2)), Arredi.T(Vector3(0.9 + i * 1.7, RIVA + 0.05, 3.6 + 0.1 * (i % 2)), Vector3(0, 0.05 * (i % 3 - 1), 0)))

func _diga() -> void:
	c.zona = 12
	c.scatola(Vector3(5.0, 9.0, 9.0), "pietra", Color("7a7480"), Arredi.T(Vector3(21.4, 3.4, -6.4)))
	for i in 5:
		c.scatola(Vector3(5.2, 0.3, 9.2), "pietra", Color("938c94"), Arredi.T(Vector3(21.4, 0.6 + i * 1.8, -6.4)))
	c.scatola(Vector3(1.8, 2.5, 0.2), "metallo", Color("5a4a40"), Arredi.T(Vector3(19.9, RIVA + 1.25, -1.84)))
	c.scatola(Vector3(1.5, 2.2, 0.2), "metallo", Color("8a5a3c"), Arredi.T(Vector3(19.9, RIVA + 1.1, -1.78)))
	c.blocca(Vector2(21.0, -4.0), Vector2(2.2, 2.0))
	if Gioco.vale("loc_notte") and not Gioco.vale("off_undici"):   # da sotto esce una luce che trema
		c.alone(Vector3(19.9, 0.6, -1.5), 2.6, Color(1.0, 0.85, 0.5, 0.6))
	for q: Array in [[17.4, -1.4], [17.4, 6.6]]:
		c.cilindro(0.16, 0.2, 2.6, "legno", Arredi.TRAVE, Arredi.T(Vector3(q[0], 1.3, q[1])), 8)
		c.blocca_tondo(Vector2(q[0], q[1]), 0.25)

func _comparsa(id: String, x: float, z: float, verso := "giu") -> Figura:
	var f := metti(id, Vector2(x, z), verso)
	c.blocca_tondo(Vector2(x, z), 0.35)
	folla.append(f)
	return f

# --- la sera -------------------------------------------------------------------

func _sera() -> void:
	seguaci(["lina", "ulisse", "rocco", "sandro"])
	var arrivo := not Gioco.vale("p_arrivo")
	persona("nives", Vector2(-13.8, 1.6), func() -> void: pass, "dx", "", "mai", "dottoressa")
	persona("cala", Vector2(-8.6, 1.8), func() -> void: pass, "sx", "", "mai")
	persona("gemma", Vector2(-13.2, 4.4), func() -> void: pass, "dx", "", "mai")
	for q: Array in [["abitante", -15.6, 2.8, "dx"], ["abitante_f", -15.0, 4.2, "dx"], ["profugo", -12.0, 0.4, "giu"], ["abitante_f", -9.8, 0.2, "giu"], ["abitante", 1.8, 5.4, "sx"], ["abitante_f", 13.4, 1.0, "giu"], ["abitante", 11.8, 4.6, "sx"]]:
		_comparsa(q[0], q[1], q[2], q[3])
	if not arrivo:
		for id: String in ["nives", "cala", "gemma"]:
			gente[id].fig.visible = false
			gente[id].ingombro.c = Vector2.INF
	persona("aren", Vector2(-3.0, 1.4), recita.bind("p_aren"), "giu", "Saluta")
	_milo("p_milo")
	persona("pia", Vector2(2.6, 2.0), recita.bind("p_pia"), "sx")
	punto(Vector2(-13.4, 7.0), 1.8, "Guarda", recita.bind("p_gradini"), "", 1.0)
	punto(Vector2(-9.6, 7.0), 1.7, "Guarda", recita.bind("p_molo"), "", 1.4)
	punto(PORTA, 1.7, "Guarda", recita.bind("p_casa_sera"), "", 2.4)
	punto(LOCANDA, 1.8, "Locanda", recita.bind("p_locanda"), "p_arrivo", 2.6)
	Suoni.musica("ponteluce")

## L'acrobata sta in piedi sul parapetto, con il braccio alzato.
func _milo(scena: String) -> void:
	persona("milo", Vector2(-5.6, 1.4), recita.bind(scena), "giu")
	gente.milo.fig.position = Vector3(-5.6, 1.54, 1.04)
	gente.milo.fig.suona("saluto")

func cala_via() -> void:
	dialogo.nascondi()
	cammina("cala", Vector2(0.4, 1.8), 3.0)
	await get_tree().create_timer(1.4).timeout
	var w := create_tween()
	w.tween_property(gente.cala.fig, "position:z", -3.0, 1.0)
	await w.finished
	await Gioco.velo(1.0, 0.4)
	for id: String in ["cala", "nives", "gemma"]:
		gente[id].fig.visible = false
		gente[id].ingombro.c = Vector2.INF
	await Gioco.velo(0.0, 0.5)

# --- la mattina ----------------------------------------------------------------

func _mattina() -> void:
	var dopo := Gioco.vale("c3_verita")
	persona("aren", Vector2(-3.0, 1.4), recita.bind("m_aren"), "giu", "Saluta")
	_milo("m_milo")
	persona("pia", Vector2(2.2, 1.4), recita.bind("m_pia"), "giu")
	persona("lina", Vector2(7.2, 0.4) if not dopo else Vector2(7.4, 2.6), recita.bind("m_lina_attesa"), "su" if not dopo else "dx")
	persona("rocco", Vector2(3.4, 3.0), recita.bind("m_rocco"), "sx")
	persona("iride", Vector2(13.6, 3.4), recita.bind("m_iride"), "dx")
	persona("sandro", Vector2(-13.2, 6.4), recita.bind("m_sandro"), "giu")
	punto(PORTA, 1.8, "Bussa", recita.bind("m_porta"), "!c3_verita", 2.6)
	punto(Vector2(1.8, -1.6), 1.5, "Guarda", recita.bind("m_panca"), "", 1.3)
	punto(Vector2(14.6, -1.6), 1.6, "Raccogli", recita.bind("m_perla"), "!m_perla", 1.0)
	punto(Vector2(-7.9, 4.4), 1.7, "Leggi", recita.bind("m_lanterna"), "!lettera_lanterna_ponte", 0.8)
	punto(Vector2(19.4, -0.9), 2.0, "Diga", recita.bind("m_diga"), "!officina", 2.8)
	if not Gioco.vale("lettera_lanterna_ponte"):
		c.zona = 13
		c.cilindro(0.2, 0.2, 0.36, "tela", Color("f0dcb0"), Arredi.T(Vector3(-7.4, 0.36, 4.5), Vector3(0, 0, 0.3)), 8)
	if not Gioco.vale("m_perla"):
		c.sfera(0.11, "lume", Color("ff8a5a"), Arredi.T(Vector3(14.6, RIVA + 0.16, -1.8)))
		c.alone(Vector3(14.6, RIVA + 0.2, -1.6), 1.2, Color(1, 0.6, 0.35, 0.6))
	if dopo:
		persona("ulisse", Vector2(-16.0, 6.2), recita.bind("m_ulisse"), "giu")
		persona("nives", Vector2(10.6, 5.2), recita.bind("m_nives"), "sx", "Parla", "", "dottoressa")
		persona("elio", Vector2(12.0, -1.8), recita.bind("m_elio"), "su")
		gente.elio.fig.position.y = 1.7
		for s: float in [-0.25, 0.25]:   # la scala
			c.tratto(Vector3(12.0 + s, RIVA, -1.7), Vector3(12.0 + s, 3.9, -2.7), 0.05, 0.05, "legno", Arredi.LEGNO)
		for i in 8:
			c.scatola(Vector3(0.6, 0.06, 0.08), "legno", Arredi.LEGNO, Arredi.T(Vector3(12.0, 0.6 + i * 0.42, -1.78 - i * 0.12)))
		persona("cala", Vector2(16.6, 1.0), func() -> void: pass, "dx", "", "mai")
		persona("lina_la", Vector2(12.6, 5.6), func() -> void: pass, "sx", "", "mai")
		persona("brando", Vector2(9.0, 6.4), func() -> void: pass, "dx", "", "mai")
	for q: Array in [["abitante", -10.6, 1.0, "dx"], ["abitante_f", -15.0, 1.8, "giu"], ["abitante", 4.2, 6.2, "su"], ["abitante_f", 15.6, 5.4, "sx"], ["profuga", 6.0, 5.0, "dx"], ["nico", 5.0, 5.6, "dx"]]:
		_comparsa(q[0], q[1], q[2], q[3])
	Suoni.musica("ponteluce_giorno")

## La lista letta ad alta voce: tutti in cerchio, e la camera più larga.
func in_piazza() -> void:
	dialogo.nascondi()
	await Gioco.velo(1.0, 0.4)
	var i := 0
	for f in folla:
		var a := 0.5 + i * 0.42
		f.position = Vector3(10.4 + cos(a) * 4.2, RIVA, 3.6 + sin(a) * 1.6)
		f.guarda(Vector2(-cos(a), -sin(a)))
		i += 1
	cam_fissa = Vector2(10.6, 3.4)
	cam_dist = 18.0
	await Gioco.velo(0.0, 0.5)
	for f in folla:
		f.suona("fermo")

# --- l'ultima notte ------------------------------------------------------------

func _notte() -> void:
	seguaci(["cala"])
	persona("nives", Vector2(1.6, 0.6), func() -> void: pass, "sx", "", "mai", "dottoressa")
	persona("ulisse", Vector2(3.4, -0.9), func() -> void: pass, "su", "", "mai")
	persona("aren", Vector2(-1.4, 3.1), recita.bind("n_aren"), "giu", "Guarda")
	persona("brando", Vector2(5.6, -0.8), recita.bind("n_brando"), "sx")
	persona("delia", Vector2(9.4, -0.6), recita.bind("n_delia"), "giu")
	persona("elio", Vector2(1.4, 4.6), recita.bind("n_elio"), "dx")
	persona("pia", Vector2(5.0, 3.6), recita.bind("n_pia"), "sx")
	persona("rocco", Vector2(6.0, 3.8), func() -> void: pass, "sx", "", "mai")
	persona("riparatore", Vector2(12.0, 2.8), recita.bind("n_teo"), "sx")
	persona("iride", Vector2(2.8, 5.6), func() -> void: pass, "sx", "", "mai")
	var l := metti("latta_spento", Vector2(6.6, -1.1), "sx", 0.6)
	l.name = "LattaSpento"
	# la fila, con la mano sulla spalla di chi sta davanti
	for i in 9:
		var f := _comparsa(["abitante", "abitante_f", "profuga", "abitante", "nico", "abitante_f", "profugo", "abitante", "abitante_f"][i], 2.6 + i * 1.15, 2.1 + 0.18 * sin(i * 1.7), "sx")
		f.name = "Fila%d" % i
		c.ostacoli[-1].r = 0.15   # tra uno e l'altro si passa
	for i in 4:
		_comparsa(["abitante_f", "abitante", "profugo", "abitante_f"][i], -9.6 - i * 1.3, 1.6 + 0.3 * (i % 2), "sx")
	# il groviglio, in mezzo al ponte
	var g := metti("groviglio", Vector2(-4.2, -0.6), "sx")
	g.position.y = 0.2
	c.luce(Vector3(-4.2, 2.6, 1.4), Color("ffd97a"), 2.6, 9.0)
	c.zona = 14
	c.tratto(Vector3(-4.2, 4.2, -0.8), Vector3(4.0, 20.0, -14.0), 0.06, 0.06, "lume", Color("ffd97a"), 5)
	limiti = Rect2(0.4, -3.4, 16.6, 10.8)
	punto(Vector2(1.0, 2.2), 1.9, "Al ponte", func() -> void: await recita("n_ancora" if Gioco.vale("n_scontro") else "n_ponte"), "", 1.8)
	Suoni.musica("ponte_notte")

func scontro_ponte() -> void:
	await _regia("scontro", "ponte_" + ("letta" if Gioco.vale("letta") else "bruciata" if Gioco.vale("bruciata") else "firmata"))
