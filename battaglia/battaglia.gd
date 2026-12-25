extends Node3D
## La battaglia in scena: mostra gli eventi delle regole (Scontro) e raccoglie le scelte del giocatore.
## Al massimo tre tocchi per azione: abilità, bersaglio, conferma.

const LX := 1.72
const LZ := 1.6
const GRADINO := 0.44
const CONSIGLI := {
	"mossa": "Le caselle azzurre sono quelle che puoi raggiungere. Prima ci si muove, poi si sceglie l'azione.",
	"rosso": "Le caselle rosse dicono dove cadrà il prossimo colpo. Spostati, oppure sposta chi lo prepara.",
	"marea": "La marea ha il suo turno, in alto a sinistra. Le caselle tratteggiate cambieranno alla prossima.",
	"bagnato": "Il fulmine vale molto di più su chi sta nell'acqua. Il fuoco, invece, vale la metà.",
	"scambio": "Rocco può scambiarsi di posto con un amico in pericolo, anche se è lontano: lo ripara e prende lui il colpo.",
	"riparo": "Chi è in guardia subisce meno danni. Aspetta che attacchi, oppure rompigli la guardia con quello che teme.",
	"notaio": "Sandro fa poco male, ma può indebolire la prossima mossa di un nemico o rimandarla.",
	"ricci": "I ricci non inseguono nessuno, ma chi ci finisce contro si punge. Vale per voi e vale per le murene.",
	"ritmo": "Iride batte il tempo: l'amico che scegli agisce subito dopo di lei. La sua onda, invece, spinge da lontano.",
	"cuore": "Il cuore è aperto: fino al suo prossimo turno i colpi fanno il doppio di quando è chiuso.",
	"conto": "Il Contabile timbra una casella sì e una no: basta un passo di lato per salvarsi.",
	"filo": "Due di voi sono cuciti insieme: quello che sente uno, a metà lo sente l'altro. Allontanali di quattro caselle e il filo si spezza.",
	"eco": "Ogni eco assomiglia a uno di voi, ma teme cose diverse. Tocca un'eco per vedere quali.",
	"scudo": "I provini si riparano a vicenda. Portane uno lontano dagli altri con una spinta, poi colpisci.",
	"scambia": "Il filo vi ha scambiato le mani: per un turno ognuno usa le abilità dell'altro. Poi passa.",
	"ombra": "La luce piena brucia tutto il campo, tranne chi ha un gradino più alto fra sé e la lampada. Le caselle in ombra restano libere.",
	"due_mani": "Cala e Nora possono colpire insieme: basta che siano tutte e due vicine allo stesso bersaglio.",
	"fascio": "Il fascio brucia tutta una riga. Chi ha i piedi nell'acqua si scotta la metà.",
	"buio": "È buio: le mosse di un nemico si vedono solo se qualcuno gli sta entro due caselle. Oppure se Iride posa la mano a terra.",
	"mani": "«Mano a terra» ripara Iride e chi le sta entro due caselle. Restate vicini, prima che arrivi il colpo.",
	"avanti": "Tazio guarda dove gli altri non guardano: confonde un nemico con il corno, o manda avanti un amico prima del suo turno.",
	"ancora": "Nerina tira i nemici con lo strascico e li inchioda con l'àncora. Chi è inchiodato non si sposta, e i suoi colpi si vedono arrivare.",
	"ombrello": "Con l'ombrello aperto i nemici se la prendono con Ottavio. Lui e chi gli sta accanto sono al riparo.",
	"rotta": "Guardia rotta: perde il turno e subisce metà danni in più. È il momento di picchiare.",
}

var s: Scontro
var fig: Dictionary = {}
var vis: Dictionary = {}       # quello che si vede ora: pv, guardia, rotta, riparo
var intenti: Dictionary = {}
var ante: Dictionary = {}
var cam: Camera3D
var cam_pos: Vector3
var _zoom := 1.0                    # meno di 1 = la camera si avvicina all'azione
var _zoom_ora := 1.0
var cam_guarda := Vector3(0, 0.6, 0.85)
var scossa := 0.0
var acqua_n: Node3D
var acqua_m: ShaderMaterial
var livello := -0.3
var sotto: Dictionary = {}     # casella -> quadro (zone e marea)
var sopra: Dictionary = {}     # casella -> quadro (scelta)
var terreni: Dictionary = {}
var ui: Control
var hud: Control
var striscia: Striscia
var cartiglio: PanelContainer
var azioni: HBoxContainer
var descr: PanelContainer
var descr_l: RichTextLabel
var conferma_b: Button
var consiglio: PanelContainer
var dialogo: Dialogo
var chi: Dictionary = {}       # eroe di turno
var sel := ""
var mira := Vector2i(-1, -1)
var pronte: Array[Vector2i] = []
var in_attesa := false
var cursore := Vector2i(3, 2)
var _n := FastNoiseLite.new()
var _visti: Dictionary = {}
var _filo: MeshInstance3D
var _guarda_ora := Vector3.ZERO
const GESTI := {"strascico": "arpione", "ombrello": "luce", "protocollo": "rinvio", "focaccia": "brodo"}   # abilità che si muovono come altre
signal scelta_fatta

func _ready() -> void:
	_n.seed = 5
	_n.frequency = 0.02
	s = Scontro.crea(Gioco.scontro, Gioco.brodi, Gioco.opzioni.facile, Gioco.squadra, Gioco.doni)
	_arena()
	_interfaccia()
	for u in s.unita:
		_nuova_figura(u)
	_aggiorna_tutto()
	Gioco.applica_opzioni()
	Suoni.musica(s.piano.musica)
	_ciclo.call_deferred()

# --- campo ---------------------------------------------------------------------

func centro(c: Vector2i, dim := 1) -> Vector3:
	var o := (dim - 1) * 0.5
	var h := 0.0
	for y in dim:
		for x in dim:
			h = maxf(h, s.altezza(c + Vector2i(x, y)) * GRADINO)
	return Vector3((c.x + o - 3.5) * LX, h, (c.y + o - 2.0) * LZ)

func _quota(x: float, z: float) -> float:
	var c := Vector2i(roundi(x / LX + 3.5), roundi(z / LZ + 2.0))
	if s.dentro(c):
		return s.altezza(c) * GRADINO
	var d := maxf(absf(x) - 4.0 * LX, absf(z) - 2.5 * LZ)
	var h := 0.05 + _n.get_noise_2d(x * 9.0, z * 9.0) * 0.5
	h = lerpf(-0.05, h, smoothstep(0.0, 1.2, d))
	if CAMPI[s.piano.campo].get("liscio", false):   # sul ponte di una nave o al chiuso il fondo sta sotto
		return -1.6
	h += smoothstep(-6.0, -12.0, z) * 2.6 - smoothstep(-14.0, -24.0, z) * 5.0
	return h - smoothstep(7.0, 12.0, z) * 1.5

const CAMPI := {
	"fondale": {"scuro": "7d7084", "chiaro": "b9a494", "caselle": ["c4ac98", "e0c8a8", "c0b4c8"], "acqua": ["b884b0", "2f8f9c", "12305a"],
		"cielo": {"alto": Color("141a46"), "mezzo": Color("5a3f7a"), "basso": Color("d9788a"), "sole_col": Color("ffb0a0"), "sole": Vector3(-0.7, 0.03, -1), "stelle": 0.9, "ambiente": Color("bcb0dc"), "forza_ambiente": 1.0, "nebbia": Color("6a5488"), "luce": Color("ffcfa8"), "forza": 2.1, "angolo": Vector3(-48, 34, 0), "da": 24.0, "a": 80.0}},
	"secca": {"scuro": "b09c80", "chiaro": "f0dcb0", "caselle": ["dcc8a0", "f4e2b8", "c8c0b0"], "acqua": ["c4d8dc", "4fa8a6", "1c4c62"],
		"cielo": {"alto": Color("6a8fb0"), "mezzo": Color("b8cfd0"), "basso": Color("f4e2c0"), "sole_col": Color("fff2d0"), "sole": Vector3(0.6, 0.2, -1), "stelle": 0.0, "ambiente": Color("c4d2dc"), "forza_ambiente": 0.95, "nebbia": Color("c2d0cc"), "luce": Color("fff0d2"), "forza": 1.45, "angolo": Vector3(-46, 40, 0), "da": 24.0, "a": 90.0}},
	"spiaggia": {"scuro": "8a6f68", "chiaro": "e0b98c", "caselle": ["caa684", "ecc99a", "b8a4a0"], "acqua": ["e0906c", "2f7c8a", "142c50"],
		"cielo": {"alto": Color("2a2c62"), "mezzo": Color("a24e60"), "basso": Color("f2a060"), "sole_col": Color("ffd49a"), "sole": Vector3(-0.5, 0.05, -1), "stelle": 0.35, "ambiente": Color("c8a8b4"), "forza_ambiente": 0.9, "nebbia": Color("a8687a"), "luce": Color("ffb27c"), "forza": 1.9, "angolo": Vector3(-42, -48, 0), "da": 26.0, "a": 90.0}},
	"molo": {"scuro": "4f4a66", "chiaro": "a08a94", "caselle": ["9a8a94", "c0a890", "8a8aa4"], "acqua": ["5a5a9c", "245a78", "0e2044"],
		"cielo": {"alto": Color("0d1234"), "mezzo": Color("34305e"), "basso": Color("8a4a62"), "sole_col": Color("e0a0a0"), "sole": Vector3(-0.6, 0.0, -1), "stelle": 0.9, "ambiente": Color("a8a4d4"), "forza_ambiente": 0.95, "nebbia": Color("4a4270"), "luce": Color("ffd0a0"), "forza": 1.5, "angolo": Vector3(-50, -30, 0), "da": 24.0, "a": 80.0}},
	"via": {"scuro": "5e7f86", "chiaro": "c2cdb8", "caselle": ["a9bcb0", "cdd2c0", "b4bccc"], "acqua": ["a8d8dc", "2f98a0", "12466a"],
		"cielo": {"alto": Color("2f6a9a"), "mezzo": Color("7ab8c4"), "basso": Color("d8ecd4"), "sole_col": Color("fff8dc"), "sole": Vector3(0.4, 0.4, -1), "stelle": 0.0, "ambiente": Color("a8d0dc"), "forza_ambiente": 0.95, "nebbia": Color("86bcc4"), "luce": Color("fff2d0"), "forza": 1.5, "angolo": Vector3(-52, 30, 0), "da": 20.0, "a": 74.0}},
	"scogliera": {"scuro": "3c3f52", "chiaro": "7c8494", "caselle": ["70788a", "8c94a0", "6a7088"], "acqua": ["9aa8b8", "3a6478", "14283e"],
		"cielo": {"alto": Color("4a5670"), "mezzo": Color("8c98a8"), "basso": Color("d8c8b8"), "sole_col": Color("ffe8c8"), "sole": Vector3(-0.5, 0.12, -1), "stelle": 0.0, "ambiente": Color("b0bccc"), "forza_ambiente": 0.95, "nebbia": Color("98a2ae"), "luce": Color("ffe4c4"), "forza": 1.35, "angolo": Vector3(-44, -36, 0), "da": 24.0, "a": 84.0}},
	"faro": {"scuro": "2c2f4a", "chiaro": "6a6a86", "caselle": ["5c607e", "7c7c96", "585c80"], "acqua": ["6a6aac", "1e4a70", "0a1636"],
		"cielo": {"alto": Color("070a22"), "mezzo": Color("1c2450"), "basso": Color("6a4a5a"), "sole_col": Color("ffcf80"), "sole": Vector3(0.5, 0.02, -1), "stelle": 1.2, "ambiente": Color("8c94d0"), "forza_ambiente": 0.75, "nebbia": Color("2c3060"), "luce": Color("ffc880"), "forza": 1.5, "angolo": Vector3(-34, -64, 0), "da": 24.0, "a": 84.0}},
	"varco": {"scuro": "2a2f58", "chiaro": "6a5a78", "caselle": ["a8845e", "bc9668", "8a6a50"], "acqua": ["6a78d0", "24407c", "0c1440"], "liscio": true, "mat": ["assi", "assi", "assi"],
		"cielo": {"alto": Color("0a0826"), "mezzo": Color("3a2468"), "basso": Color("7a6ab0"), "sole_col": Color("ffe9b0"), "sole": Vector3(0.1, 0.24, -1), "stelle": 2.0, "ambiente": Color("9a90dc"), "forza_ambiente": 0.8, "nebbia": Color("3a3070"), "luce": Color("ffd8a0"), "forza": 1.3, "angolo": Vector3(-46, 24, 0), "da": 24.0, "a": 84.0}},
	"cantina": {"scuro": "2c2838", "chiaro": "5a5060", "caselle": ["7c7078", "968678", "6a6070"], "acqua": ["5a7a80", "1e4e58", "0c2430"], "liscio": true, "mat": ["pietra", "pietra", "roccia"],
		"cielo": {"alto": Color("0c0a16"), "mezzo": Color("161222"), "basso": Color("241c2c"), "sole_col": Color("241c2c"), "sole": Vector3(0, -0.5, -1), "stelle": 0.0, "ambiente": Color("a090a8"), "forza_ambiente": 0.75, "nebbia": Color("1a1624"), "luce": Color("ffc890"), "forza": 1.2, "angolo": Vector3(-54, 20, 0), "da": 22.0, "a": 60.0}},
	"officina": {"scuro": "2a3040", "chiaro": "4e5868", "caselle": ["76808c", "98a0a4", "5e6874"], "acqua": ["5a8aa8", "1c4a68", "0c1c34"], "liscio": true, "mat": ["metallo", "metallo", "metallo"],
		"cielo": {"alto": Color("0a0e18"), "mezzo": Color("141c2a"), "basso": Color("202c3c"), "sole_col": Color("202c3c"), "sole": Vector3(0, -0.5, -1), "stelle": 0.0, "ambiente": Color("a0b0c4"), "forza_ambiente": 0.85, "nebbia": Color("18202e"), "luce": Color("ffe0a8"), "forza": 1.5, "angolo": Vector3(-56, -26, 0), "da": 22.0, "a": 60.0}},
	"archivio": {"scuro": "3a2c30", "chiaro": "6a5048", "caselle": ["a8805a", "c09a68", "8a6a54"], "acqua": ["8a7a60", "4e3a38", "241a24"], "liscio": true, "mat": ["assi", "assi", "legno"],
		"cielo": {"alto": Color("1a1016"), "mezzo": Color("2a1a1e"), "basso": Color("3a2626"), "sole_col": Color("3a2626"), "sole": Vector3(0, -0.5, -1), "stelle": 0.0, "ambiente": Color("d8b89c"), "forza_ambiente": 0.72, "nebbia": Color("2e1e20"), "luce": Color("ffe4bc"), "forza": 1.0, "angolo": Vector3(-40, 30, 0), "da": 22.0, "a": 90.0}},
	"citta": {"scuro": "2a3054", "chiaro": "5c6488", "caselle": ["7880a4", "8e94b4", "6a7096"], "acqua": ["5a70b8", "1c4270", "0a1434"], "liscio": true, "mat": ["pietra", "pietra", "pietra"],
		"cielo": {"alto": Color("050820"), "mezzo": Color("121a46"), "basso": Color("2a3870"), "sole_col": Color("c8d4f4"), "sole": Vector3(-0.4, 0.3, -1), "stelle": 2.2, "ambiente": Color("8a98dc"), "forza_ambiente": 0.72, "nebbia": Color("182250"), "luce": Color("b0c0f0"), "forza": 1.2, "angolo": Vector3(-38, 50, 0), "da": 22.0, "a": 90.0}},
	"mezzo": {"scuro": "20264e", "chiaro": "5a5078", "caselle": ["b08c64", "c8a070", "8e6e54"], "acqua": ["c8a45a", "2c4488", "0c1444"], "liscio": true, "mat": ["assi", "assi", "legno"],
		"cielo": {"alto": Color("0c0a30"), "mezzo": Color("38306e"), "basso": Color("8a7ab0"), "sole_col": Color("ffe9b0"), "sole": Vector3(0.0, 0.26, -1), "stelle": 2.2, "ambiente": Color("a49cdc"), "forza_ambiente": 0.8, "nebbia": Color("40386e"), "luce": Color("ffe8c0"), "forza": 1.3, "angolo": Vector3(-36, 40, 0), "da": 22.0, "a": 90.0}},
	"incrocio": {"scuro": "2c4a5c", "chiaro": "7a9a98", "caselle": ["a8b0a8", "c4c0a8", "8ea0a8"], "acqua": ["9adce0", "2c8a98", "0e3a5c"], "liscio": true, "mat": ["ciottoli", "pietra", "pietra"],
		"cielo": {"alto": Color("0a2a4c"), "mezzo": Color("1f6a86"), "basso": Color("7ac8c0"), "sole_col": Color("e8fff0"), "sole": Vector3(0.0, 0.5, -1), "stelle": 0.0, "ambiente": Color("a0d0d8"), "forza_ambiente": 0.85, "nebbia": Color("2c7088"), "luce": Color("e8fff0"), "forza": 1.3, "angolo": Vector3(-56, 24, 0), "da": 20.0, "a": 70.0}},
	"rovescio": {"scuro": "2a2844", "chiaro": "5c5a80", "caselle": ["b4b0c4", "d0c8c8", "9490ac"], "acqua": ["5a5a9c", "20244a", "0c0e24"], "liscio": true, "mat": ["pietra", "pietra", "pietra"],
		"cielo": {"alto": Color("0c0c20"), "mezzo": Color("1a1a38"), "basso": Color("2c2a50"), "sole_col": Color("2c2a50"), "sole": Vector3(0, -0.5, -1), "stelle": 0.0, "ambiente": Color("a8a8d4"), "forza_ambiente": 0.7, "nebbia": Color("1c1c3c"), "luce": Color("fff6e0"), "forza": 1.5, "angolo": Vector3(-34, -52, 0), "da": 24.0, "a": 90.0}},
	"nodo": {"scuro": "3a3654", "chiaro": "d8d0c8", "caselle": ["e8e0d4", "f6f0e4", "c8c0c0"], "acqua": ["d8c8f0", "4a4888", "14123a"], "liscio": true, "mat": ["sabbia", "sabbia", "sabbia"], "meta": "4a4664",
		"cielo": {"alto": Color("05040f"), "mezzo": Color("16123a"), "basso": Color("4a3a78"), "sole_col": Color("ffe9b0"), "sole": Vector3(0.0, 0.3, -1), "stelle": 3.0, "ambiente": Color("b4a8dc"), "forza_ambiente": 0.8, "nebbia": Color("221c4c"), "luce": Color("ffeccc"), "forza": 1.4, "angolo": Vector3(-44, 30, 0), "da": 24.0, "a": 90.0}},
	"ponte": {"scuro": "1e2648", "chiaro": "4c5478", "caselle": ["8a7a6c", "a08c74", "6c6470"], "acqua": ["5a70b8", "183c64", "081230"], "liscio": true, "mat": ["assi", "ciottoli", "pietra"],
		"cielo": {"alto": Color("050720"), "mezzo": Color("141c48"), "basso": Color("34406e"), "sole_col": Color("c0cce8"), "sole": Vector3(-0.4, 0.3, -1), "stelle": 1.5, "ambiente": Color("8492d0"), "forza_ambiente": 0.75, "nebbia": Color("1a2450"), "luce": Color("ffdc98"), "forza": 1.4, "angolo": Vector3(-46, 34, 0), "da": 24.0, "a": 80.0}},
	"ancore": {"scuro": "a8703c", "chiaro": "ecc88e", "caselle": ["dcb884", "f2dcaa", "c8a08c"], "acqua": ["a8dcd4", "3f9ca4", "1f5c84"],
		"cielo": {"alto": Color("2f78b4"), "mezzo": Color("8cc8d0"), "basso": Color("ffe6b0"), "sole_col": Color("fff4cc"), "sole": Vector3(0.35, 0.34, -1), "stelle": 0.0, "ambiente": Color("c4c8d4"), "forza_ambiente": 0.9, "nebbia": Color("d8d0b0"), "luce": Color("ffe2ac"), "forza": 1.6, "angolo": Vector3(-46, 40, 0), "da": 24.0, "a": 90.0}},
	"piazza": {"scuro": "8a7f92", "chiaro": "cfc6c6", "caselle": ["b4aab8", "d2c8c4", "9a8ca8"], "acqua": ["bfe4ee", "4fa8c4", "2a6a94"], "liscio": true, "mat": ["ciottoli", "pietra", "pietra"],
		"cielo": {"alto": Color("3f86c8"), "mezzo": Color("94cce0"), "basso": Color("fde8c0"), "sole_col": Color("fff4d0"), "sole": Vector3(-0.5, 0.3, -1), "stelle": 0.0, "ambiente": Color("c4cce4"), "forza_ambiente": 0.88, "nebbia": Color("c4dce0"), "luce": Color("ffe2b0"), "forza": 1.8, "angolo": Vector3(-44, -38, 0), "da": 30.0, "a": 140.0, "densita": 0.6}},
	"salita": {"scuro": "8a7f92", "chiaro": "cfc6c6", "caselle": ["b4aab8", "d2c8c4", "9a8ca8"], "acqua": ["bfe4ee", "4fa8c4", "2a6a94"], "liscio": true, "mat": ["ciottoli", "pietra", "pietra"],
		"cielo": {"alto": Color("3f86c8"), "mezzo": Color("94cce0"), "basso": Color("fde8c0"), "sole_col": Color("fff4d0"), "sole": Vector3(-0.5, 0.3, -1), "stelle": 0.0, "ambiente": Color("c4cce4"), "forza_ambiente": 0.88, "nebbia": Color("c4dce0"), "luce": Color("ffe2b0"), "forza": 1.8, "angolo": Vector3(-44, -38, 0), "da": 30.0, "a": 140.0, "densita": 0.6}},
	"isola": {"scuro": "8a7a68", "chiaro": "d8c8a8", "caselle": ["c09468", "d4ac7c", "a88058"], "acqua": ["fbf2d8", "ecdcb0", "d2bd90"], "liscio": true, "mat": ["assi", "assi", "legno"],
		"cielo": {"alto": Color("3a86cc"), "mezzo": Color("94cfe4"), "basso": Color("fdf0d0"), "sole_col": Color("fff6dc"), "sole": Vector3(0.4, 0.34, -1), "stelle": 0.0, "ambiente": Color("ccd6e8"), "forza_ambiente": 0.88, "nebbia": Color("cfe4e0"), "luce": Color("ffe8bc"), "forza": 1.75, "angolo": Vector3(-44, -34, 0), "da": 36.0, "a": 190.0, "densita": 0.55}},
	"chiocciola": {"scuro": "8a7a68", "chiaro": "e0ccaa", "caselle": ["c8b08c", "e4d0a8", "a8947c"], "acqua": ["ffe0a8", "4a9a9c", "2a5a78"], "liscio": true, "mat": ["ciottoli", "pietra", "pietra"],
		"cielo": {"alto": Color("4a5498"), "mezzo": Color("e0a080"), "basso": Color("ffe2a8"), "sole_col": Color("fff4cc"), "sole": Vector3(0.0, 0.3, -1), "stelle": 0.0, "ambiente": Color("e0ccd0"), "forza_ambiente": 0.86, "nebbia": Color("f0cca0"), "luce": Color("ffe4b4"), "forza": 1.25, "angolo": Vector3(-46, -28, 0), "da": 30.0, "a": 140.0, "densita": 0.6}},
	"canne": {"scuro": "8a6a96", "chiaro": "ecccc8", "caselle": ["d8b8bc", "f0d8cc", "b89cc0"], "acqua": ["c8b8e0", "5a80b8", "2c3c80"],
		"cielo": {"alto": Color("3a4a9a"), "mezzo": Color("a08ac8"), "basso": Color("ffd0b8"), "sole_col": Color("ffeed0"), "sole": Vector3(-0.4, 0.26, -1), "stelle": 0.0, "ambiente": Color("c8b8dc"), "forza_ambiente": 0.9, "nebbia": Color("c8a8c8"), "luce": Color("ffdcb8"), "forza": 1.55, "angolo": Vector3(-44, -38, 0), "da": 22.0, "a": 82.0}},
	"costole": {"scuro": "6a6478", "chiaro": "c8b8a4", "caselle": ["b8a898", "d4c4ac", "9a94a4"], "acqua": ["5a6ab0", "24407c", "0c1440"],
		"cielo": {"alto": Color("04061a"), "mezzo": Color("0a1030"), "basso": Color("141c3c"), "sole_col": Color("8a9cd8"), "sole": Vector3(-0.5, 0.4, -1), "stelle": 1.0, "ambiente": Color("6a7ccc"), "forza_ambiente": 0.34, "nebbia": Color("080c22"), "luce": Color("7088d8"), "forza": 0.3, "angolo": Vector3(-52, -30, 0), "da": 20.0, "a": 44.0}},
	"corsa": {"scuro": "6a6a90", "chiaro": "e0b8a8", "caselle": ["c8a8a8", "e8c8b4", "9a94b4"], "acqua": ["e0a8b8", "4a7ca4", "24406c"],
		"cielo": {"alto": Color("1c2a66"), "mezzo": Color("7a6ab0"), "basso": Color("ffb898"), "sole_col": Color("ffe4b8"), "sole": Vector3(0.6, 0.08, -1), "stelle": 0.7, "ambiente": Color("a8a8dc"), "forza_ambiente": 0.85, "nebbia": Color("b08ab0"), "luce": Color("ffc0a0"), "forza": 1.5, "angolo": Vector3(-38, 46, 0), "da": 24.0, "a": 90.0}},
	"dorso": {"scuro": "3f7058", "chiaro": "a8bc80", "caselle": ["7fa882", "a4bc88", "6a9080"], "acqua": ["ffd8b8", "4aa8b0", "1f5480"], "liscio": true, "mat": ["roccia", "roccia", "roccia"],
		"cielo": {"alto": Color("3a62b0"), "mezzo": Color("e8a8a0"), "basso": Color("ffe0a8"), "sole_col": Color("fff0c0"), "sole": Vector3(0.35, 0.14, -1), "stelle": 0.0, "ambiente": Color("b8bcd8"), "forza_ambiente": 0.85, "nebbia": Color("e0b8a8"), "luce": Color("ffdca0"), "forza": 1.6, "angolo": Vector3(-40, 38, 0), "da": 28.0, "a": 110.0}},
}

func _colore(x: float, z: float, y: float) -> Color:
	var k: Dictionary = CAMPI[s.piano.campo]
	var a := Color(k.scuro).lerp(Color(k.chiaro), _n.get_noise_2d(x * 12.0 + 50.0, z * 12.0) * 0.5 + 0.5)
	return Color(k.scuro).darkened(0.35).lerp(a, smoothstep(-0.2, 0.25, y))

func _arena() -> void:
	var tema: Dictionary = CAMPI[s.piano.campo]
	var w := Costruttore.ambiente(self, tema.cielo)
	w.add_to_group("ambiente")
	get_node("Sole").add_to_group("sole")
	var c := Costruttore.new()
	Costruttore.distesa(self, Costruttore.assi(-14, 14, 0.4, 160), Costruttore.assi(-12, 9, 0.4, 160), func(x: float, z: float) -> float: return _quota(x, z) - (0.12 if absf(x) < 4.0 * LX and absf(z) < 2.5 * LZ else 0.0), _colore, "sabbia", 4)
	var g := RandomNumberGenerator.new()
	g.seed = 9
	for y in Scontro.A:
		for x in Scontro.L:
			var h := s.altezza(Vector2i(x, y))
			var p := centro(Vector2i(x, y))
			var col := Color(tema.caselle[h])
			if tema.has("meta") and x >= 4:   # dall'altra parte la sabbia è nera
				col = Color(tema.meta).lightened(0.08 * h)
			col = col.lightened(0.05 if (x + y) % 2 else 0.0)
			c.scatola(Vector3(LX * 0.97, 0.7, LZ * 0.97), tema.get("mat", ["sabbia", "ciottoli", "roccia"])[h], col, Arredi.T(Vector3(p.x, p.y - 0.35, p.z)))
			for k in 2:
				var r := g.randf_range(0.05, 0.13)
				c.roccia(p + Vector3(g.randf_range(-0.7, 0.7), 0, (-0.66 if k else 0.68)), r, Color("efdccc") if g.randf() < 0.3 else col.darkened(0.2), x * 7 + y)
	c.zona = 1
	for i in (0 if tema.get("liscio", false) else 16):
		var a := i * TAU / 16.0 + 0.2
		var p := Vector3(cos(a) * g.randf_range(9.5, 12.5), 0, sin(a) * g.randf_range(6.6, 9.0) - 0.6)
		if p.z > 4.4 or (s.piano.campo in ["spiaggia", "molo", "via"] and p.z < -3.0):
			continue
		var r := g.randf_range(0.7, 1.9) * (1.0 if s.piano.campo in ["fondale", "scogliera", "faro"] else 0.6)
		c.roccia(Vector3(p.x, _quota(p.x, p.z) + r * 0.2, p.z), r, Color(tema.scuro), i, 0.95)
	c.zona = 2
	for q: Array in ([] if tema.get("liscio", false) else [[-8.2, -4.6], [8.3, -4.7]]):
		var y := _quota(q[0], q[1])
		c.cilindro(0.06, 0.09, 1.9, "legno", Arredi.TRAVE, Arredi.T(Vector3(q[0], y + 0.9, q[1])), 6)
		if s.piano.campo not in ["secca", "scogliera"]:
			Arredi.lanterna(c, Vector3(q[0], y + 1.95, q[1]))
			c.luce(Vector3(q[0], y + 2.0, q[1] + 0.4), Color("ffb25a"), 2.4, 7.5)
	call("_scena_" + s.piano.campo, c, g)
	c.posa(self)
	acqua_n = Node3D.new()
	add_child(acqua_n)
	acqua_m = Costruttore.acqua(acqua_n, Costruttore.assi(-14, 14, 0.4, 160), Costruttore.assi(-12, 9, 0.4, 160), _quota, 2)
	acqua_m.set_shader_parameter("cielo", Color(tema.acqua[0]))
	acqua_m.set_shader_parameter("basso", Color(tema.acqua[1]))
	acqua_m.set_shader_parameter("fondo", Color(tema.acqua[2]))
	_livello(-0.3)
	var q := PlaneMesh.new()
	q.size = Vector2(LX * 0.95, LZ * 0.95)
	for y in Scontro.A:
		for x in Scontro.L:
			var k := Vector2i(x, y)
			for d: Dictionary in [sotto, sopra]:
				var m := MeshInstance3D.new()
				m.mesh = q
				var sm := ShaderMaterial.new()
				sm.shader = load("res://shader/casella.gdshader")
				sm.render_priority = 2 if d == sotto else 3
				m.material_override = sm
				m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				m.visible = false
				add_child(m)
				d[k] = m
	Arredi.polvere(self, Vector3(9, 2, 5), Vector3(0, 2, 0), Color(0.7, 0.95, 1.0, 0.6), 40, 0.06)
	cam = Camera3D.new()
	cam.fov = 30.0
	cam.far = 300.0
	add_child(cam)
	var a := deg_to_rad(31.0)
	cam_pos = Vector3(0, sin(a), cos(a)) * 19.0
	_guarda_ora = cam_guarda
	cam.position = cam_pos + cam_guarda
	cam.rotation = Vector3(-a, 0, 0)

func _scena_fondale(c: Costruttore, g: RandomNumberGenerator) -> void:
	_coralli(c, g, 14)
	c.zona = 3
	c.scafo(18.0, 6.5, 5.4, -1.0, Color("7a5560"), Arredi.T(Vector3(-5.5, 5.6, -13.5), Vector3(0.35, 0.16, -0.1)))
	c.cilindro(0.2, 0.32, 9.0, "legno", Arredi.TRAVE, Arredi.T(Vector3(-4.0, 9.0, -13.5), Vector3(0.1, 0, -0.25)), 8)
	var p := Vector3(10.6, 0.0, -3.4)
	for i in 4:
		var a := i * PI / 2 + PI / 4
		c.tratto(p + Vector3(cos(a) * 1.3, 0, sin(a) * 1.3), p + Vector3(cos(a) * 0.35, 3.6, sin(a) * 0.35), 0.1, 0.08, "metallo", Color("b0584a"))

func _coralli(c: Costruttore, g: RandomNumberGenerator, n: int) -> void:
	var tinte := [Color("ef7f78"), Color("d65f96"), Color("7fd6c8"), Color("9f7fe0")]
	for i in n:
		var x := g.randf_range(-12, 12)
		var z := g.randf_range(-7.5, -5.0) if i % 4 else 5.4
		if i % 4 == 0:
			x = signf(x) * g.randf_range(7.6, 10.0)
		Arredi.corallo(c, x, z, _quota(x, z), g.randf_range(0.6, 1.2), tinte[i % 4], i, i % 4 >= 2)
		if i % 4 >= 2:
			c.alone(Vector3(x, _quota(x, z) + 0.8, z + 0.3), 3.0, Color(tinte[i % 4], 0.3))

func _scena_secca(c: Costruttore, g: RandomNumberGenerator) -> void:
	_coralli(c, g, 5)
	c.zona = 3
	for i in 9:
		Arredi.palo_secca(c, -13.0 + i * 3.3, -9.0 - (i * 7 % 5) * 1.6, _quota(-13.0 + i * 3.3, -9.0 - (i * 7 % 5) * 1.6), i)
	for i in 12:
		var x := g.randf_range(-11, 11)
		Arredi.alga(c, x, -5.4 - g.randf() * 1.6, _quota(x, -6.0), g.randf_range(0.5, 1.1), Color("7fae5e"), i)
	Arredi.barca(c, -9.5, -7.6, _quota(-9.5, -7.6) - 0.2, 0.5)

func _scena_spiaggia(c: Costruttore, _g: RandomNumberGenerator) -> void:
	Arredi.casa(c, -5.6, -9.4, 0.6, Arredi.BLU, 8.0, 4.8, 2.5, 1.95, 0.12, true, false)
	Arredi.casa(c, 4.6, -10.4, 0.7, Arredi.ROSSO, 9.0, 5.0, 2.8, 2.2, -0.1, true, false)
	c.zona += 1
	Arredi.carro(c, 10.2, -5.8, _quota(10.2, -5.8), 0.3)
	for q: Array in [[-9.6, -5.2], [-10.3, -4.4]]:
		Arredi.barile(c, q[0], q[1], _quota(q[0], q[1]))

func _scena_molo(c: Costruttore, _g: RandomNumberGenerator) -> void:
	Arredi.carro(c, -4.4, -6.2, _quota(-4.4, -6.2), 0.15)
	Arredi.carro(c, 3.8, -6.6, _quota(3.8, -6.6), -0.2)
	c.zona += 1
	Arredi.passerella(c, Vector2(9.0, -9.0), Vector2(9.0, -22.0), 0.6, 3.0)
	c.scafo(11.0, 4.0, 3.0, -1.0, Color("6a2f34"), Arredi.T(Vector3(3.0, 2.6, -17.0), Vector3(0.0, 0.1, 0.0)))
	c.cilindro(0.12, 0.2, 9.0, "legno", Arredi.TRAVE, Arredi.T(Vector3(3.0, 6.0, -17.0)), 8)
	c.scatola(Vector3(5.0, 3.6, 0.06), "tela", Color("d8b86a"), Arredi.T(Vector3(3.0, 7.0, -16.9)))
	for x: float in [-1.0, 7.0]:
		Arredi.lanterna(c, Vector3(x, 3.6, -15.6))
		c.luce(Vector3(x, 3.6, -14.6), Color("ffb25a"), 2.4, 8.0)

func _scena_via(c: Costruttore, g: RandomNumberGenerator) -> void:
	_coralli(c, g, 9)
	c.zona = 3
	for i in 5:
		Arredi.colonna(c, Vector3(-11.0 + i * 5.4, _quota(-11.0 + i * 5.4, -8.2) - 0.2, -8.2), 6.5 - (i * 3 % 4) * 1.3, i, i == 2)
	for i in 6:
		var x := g.randf_range(-11, 11)
		Arredi.alga(c, x, -5.6, _quota(x, -5.6), g.randf_range(0.8, 1.8), Color("4f9e84"), i)

func _scena_scogliera(c: Costruttore, _g: RandomNumberGenerator) -> void:
	Arredi.relitto_spezzato(c, Vector3(-1.5, 1.0, -11.5), 0.12)

func _scena_faro(c: Costruttore, _g: RandomNumberGenerator) -> void:
	for q: Array in [[-6.6, 0.25], [-1.6, -0.1], [4.2, 0.1], [9.6, -0.3]]:
		Arredi.carro_olio(c, q[0], -6.4, _quota(q[0], -6.4), q[1])
	c.luce(Vector3(5.2, 3.4, 0.4), Color("ffd890"), 3.4, 12.0)

## In mare aperto, fra le due rive: il ponte della nave e l'aria che si sfilaccia.
func _scena_varco(c: Costruttore, g: RandomNumberGenerator) -> void:
	c.scafo(27.0, 11.5, 3.0, -1.0, Color("a85a40"), Arredi.T(Vector3(0, -0.5, 0)))
	c.zona = 3
	for z: float in [-4.6, 4.5]:
		c.scatola(Vector3(18.0, 0.14, 0.16), "legno", Arredi.TRAVE, Arredi.T(Vector3(0, 1.0 if z < 0 else 0.3, z)))
		for i in 13:
			c.scatola(Vector3(0.12, 1.1 if z < 0 else 0.4, 0.12), "legno", Arredi.TRAVE, Arredi.T(Vector3(-9.0 + i * 1.5, 0.45 if z < 0 else 0.1, z)))
	c.cilindro(0.2, 0.3, 12.0, "legno", Arredi.TRAVE, Arredi.T(Vector3(-3.4, 5.6, -5.2), Vector3(0, 0, 0.05)), 10)
	c.scatola(Vector3(6.4, 0.18, 0.18), "legno", Arredi.TRAVE, Arredi.T(Vector3(-3.6, 6.8, -5.1)))
	c.scatola(Vector3(5.8, 3.6, 0.06), "tela", Color("d8b890"), Arredi.T(Vector3(-3.6, 4.9, -5.06)))
	Arredi.lanterna(c, Vector3(2.4, 2.6, -4.8))
	c.luce(Vector3(2.4, 2.4, -4.0), Color("ffb25a"), 3.0, 10.0)
	_fili(c, g, 26)

## Fili d'oro che scendono da dove il cielo è strappato.
func _fili(c: Costruttore, g: RandomNumberGenerator, n: int) -> void:
	c.zona = 4
	for i in n:
		var p := Vector3(g.randf_range(-20, 20), g.randf_range(3, 7), g.randf_range(-26, -9))
		var q := p + Vector3(g.randf_range(-3, 3), g.randf_range(6, 14), g.randf_range(-3, 0))
		var m := (p + q) * 0.5 + Vector3(g.randf_range(-1.5, 1.5), 0, 0)
		for k: Array in [[p, m], [m, q]]:
			c.tratto(k[0], k[1], 0.035, 0.035, "lume", Color("ffd97a"), 4)
		c.alone(p, 1.6, Color(1, 0.85, 0.5, 0.5))

## Sotto la locanda: volte di pietra, botti e una finestrella.
func _scena_cantina(c: Costruttore, _g: RandomNumberGenerator) -> void:
	for i in 14:
		for k in 5:
			c.scatola(Vector3(1.9, 1.0, 0.8), "pietra", Color("6a5e66").darkened(fposmod(i * 0.31 + k * 0.17, 0.22)), Arredi.T(Vector3(-13.2 + i * 1.96 + (0.9 if k % 2 else 0.0), -0.4 + k * 1.02, -6.4)))
	c.zona = 3
	for i in 4:
		var x := -9.6 + i * 6.4
		c.cilindro(0.55, 0.7, 5.6, "pietra", Color("8a7a78"), Arredi.T(Vector3(x, 1.2, -5.4)), 10)
		c.cilindro(1.0, 0.6, 0.6, "pietra", Color("9a8a84"), Arredi.T(Vector3(x, 4.0, -5.4)), 10)
	for i in 6:
		var x := -7.6 + i * 3.0 + (0.6 if i > 2 else 0.0)
		c.cilindro(0.95, 0.95, 1.6, "legno", Color("8a5a38"), Arredi.T(Vector3(x, 0.5, -5.0), Vector3(PI / 2, 0, 0)), 14)
		for z: float in [-4.5, -5.3]:
			c.cilindro(1.0, 1.0, 0.12, "metallo", Arredi.FERRO, Arredi.T(Vector3(x, 0.5, z), Vector3(PI / 2, 0, 0)), 14)
	for s: float in [-1.0, 1.0]:
		c.scatola(Vector3(1.2, 6.0, 14.0), "pietra", Color("4e4450"), Arredi.T(Vector3(s * 9.4, 0.6, -0.4)))
		Arredi.lanterna(c, Vector3(s * 6.4, 3.0, -5.0))
		c.luce(Vector3(s * 6.0, 3.0, -4.0), Color("ffb25a"), 3.4, 10.0)

## Sotto la diga: scaffali, sagome sul muro e l'argano con il filo.
func _scena_officina(c: Costruttore, g: RandomNumberGenerator) -> void:
	Arredi.parete_officina(c, -7.0, 13.0, g)
	c.zona = 4
	Arredi.argano(c, Vector3(0.8, -0.2, -5.9))
	for s: float in [-1.0, 1.0]:
		c.luce(Vector3(s * 5.4, 4.0, -3.6), Color("ffd8a0"), 3.0, 11.0)
		c.scatola(Vector3(1.0, 6.0, 13.0), "metallo", Color("3a4454"), Arredi.T(Vector3(s * 9.6, 0.6, -0.4)))

## In mezzo al ponte di Ponteluce, di notte. L'unica luce viene da una finestra.
func _scena_ponte(c: Costruttore, g: RandomNumberGenerator) -> void:
	c.scatola(Vector3(40.0, 1.2, 9.4), "pietra", Color("5a5468"), Arredi.T(Vector3(0, -0.95, 0)))
	c.zona = 3
	for i in 16:
		c.scatola(Vector3(0.24, 1.2, 0.24), "legno", Arredi.TRAVE, Arredi.T(Vector3(-15.0 + i * 2.0, 0.4, -4.7)))
	c.scatola(Vector3(32.0, 0.16, 0.2), "legno", Arredi.TRAVE, Arredi.T(Vector3(0, 1.0, -4.7)))
	c.zona = 5
	for i in 9:
		Arredi.torre(c, Vector3(-20.0 + i * 5.0, -1.4, -15.0 - (i * 5 % 3) * 2.0), 4.0 + (i % 3) * 0.6, 4.0 + (i * 7 % 4) * 1.2, Color("7a80a8").darkened(0.1 * (i % 3)), 0.0, i, false, i == 3)
	c.alone(Vector3(-5.0, 1.6, -13.0), 9.0, Color(1.0, 0.8, 0.45, 0.7))
	c.luce(Vector3(-4.6, 2.4, -4.0), Color("ffce80"), 3.2, 13.0)
	_fili(c, g, 14)

## Sotto il palazzo: cassetti fino al soffitto, e carte che volano.
func _scena_archivio(c: Costruttore, g: RandomNumberGenerator) -> void:
	Arredi.scaffale(c, Vector3(0, -0.6, -6.6), 27.0, 8.0, g)
	c.scatola(Vector3(30.0, 0.5, 20.0), "assi", Color("6a4a3a"), Arredi.T(Vector3(0, -0.5, 2.0)))
	c.zona = 4
	for s: float in [-1.0, 1.0]:
		Arredi.scaffale(c, Vector3(s * 9.6, -0.6, -1.0), 9.0, 7.0, g, -s * PI / 2)
		c.cilindro(0.5, 0.2, 0.3, "metallo", Color("c8963c"), Arredi.T(Vector3(s * 5.2, 5.0, -3.6)), 12)
		c.sfera(0.2, "lume", Color("ffe8b0"), Arredi.T(Vector3(s * 5.2, 4.7, -3.6)), 8)
		c.alone(Vector3(s * 5.2, 4.7, -3.4), 3.4, Color(1, 0.86, 0.6, 0.5))
		c.luce(Vector3(s * 5.2, 4.2, -3.0), Color("ffd8a0"), 3.2, 12.0)
	for i in 30:
		c.scatola(Vector3(0.4, 0.01, 0.3), "tela", Color("f4ead2"), Arredi.T(Vector3(g.randf_range(-9, 9), g.randf_range(-0.5, 5.0), g.randf_range(-6.0, -4.4)), Vector3(g.randf_range(-1, 1), g.randf() * TAU, g.randf_range(-1, 1))))

## Il vicolo dietro il magazzino, con la città spenta.
func _scena_citta(c: Costruttore, g: RandomNumberGenerator) -> void:
	c.scatola(Vector3(44.0, 1.2, 16.0), "pietra", Color("4a5278"), Arredi.T(Vector3(0, -0.84, -2.0)))
	for i in 9:
		c.zona = 3 + i / 3
		Arredi.torre(c, Vector3(-20.0 + i * 5.0, -0.4, -8.4 - (i * 5 % 3) * 1.6), 4.2 + (i % 3) * 0.5, 4.6 + (i * 7 % 5) * 1.0, Color("7c86b4").darkened(0.1 * (i % 3)), 0.0, i, false, false)
	c.zona = 7
	for x: float in [-6.4, 6.4]:
		Arredi.globo(c, x, -4.6, -0.3, false)
	for i in 5:
		Arredi.cassa(c, g.randf_range(6.5, 8.5) * (1 if i % 2 else -1), g.randf_range(-3.6, 3.0), -0.35, g.randf_range(0.7, 1.0), g.randf())
	c.luce(Vector3(4.6, 2.6, -2.6), Color("ffb850"), 3.4, 11.0)
	c.alone(Vector3(4.6, 2.2, -4.2), 5.0, Color(1.0, 0.7, 0.32, 0.4))

## Le zattere legate insieme sopra lo strappo: a sinistra le stelle giuste, a destra le stelle al contrario.
func _scena_mezzo(c: Costruttore, g: RandomNumberGenerator) -> void:
	for i in 13:
		c.scatola(Vector3(1.5, 0.4, 10.0), "assi", Color("8a6a4c").darkened(g.randf() * 0.2), Arredi.T(Vector3(-9.4 + i * 1.56, -0.62, 0)))
	Arredi.tre_flotte(c, -1.2, 0.55)
	Arredi.cucitura(c, Vector3(0, -1.0, -20.0), 24.0)
	for i in 14:   # la cucitura sull'acqua
		var z := -5.6 - i * 1.1
		c.tratto(Vector3(-0.8, -0.16, z), Vector3(0.8, -0.16, z - 0.6), 0.07, 0.07, "lume", Color("ffd97a"), 5)
	_fili(c, g, 12)

## La strada in fondo al mare, fra due pareti d'acqua: case di qua a sinistra, case di là a destra.
func _scena_incrocio(c: Costruttore, g: RandomNumberGenerator) -> void:
	c.scatola(Vector3(60.0, 1.0, 40.0), "ciottoli", Color("7a8a88"), Arredi.T(Vector3(0, -0.74, -6.0)))
	for i in 4:
		c.zona = 3 + i / 2
		Arredi.casa(c, -17.0 + i * 4.4 - 0.6, -9.0 - i % 2 * 1.4, -0.4, [Arredi.OCRA, Arredi.BLU, Arredi.ROSSO, Arredi.VERDE][i], 5.4, 4.0, 2.3, 1.8, 0.0)
	for i in 4:
		c.zona = 5 + i / 2
		Arredi.torre(c, Vector3(4.0 + i * 4.4, -0.4, -9.0 - i % 2 * 1.4), 3.6, 3.4 + (i * 7 % 3), Color("a8a4b0").darkened(0.1 * (i % 2)), 0.0, i, false, false)
	Arredi.pareti_acqua(c, 15.0, 13.0, -12.5)
	for q: Array in [[-7.4, -4.6], [7.4, -4.6]]:
		c.cilindro(0.06, 0.09, 2.2, "legno", Arredi.TRAVE, Arredi.T(Vector3(q[0], 0.6, q[1])), 6)
		Arredi.lanterna(c, Vector3(q[0], 1.7, q[1]))
		c.luce(Vector3(q[0], 1.9, q[1] + 0.4), Color("ffb25a"), 2.6, 8.0)
	_fili(c, g, 10)

## La stanza della lampada, sottosopra: un tamburo di pietra con le finestre strette.
func _scena_rovescio(c: Costruttore, g: RandomNumberGenerator) -> void:
	c.cilindro(17.0, 17.0, 0.6, "pietra", Color("5a5878"), Arredi.T(Vector3(0, -0.62, 0)), 40)
	Arredi.tamburo(c, Vector3(0, -0.4, 0), 11.5, 9.0, g)
	_fili(c, g, 8)

## La spiaggia sotto il mare: due sabbie e due fili che scendono dall'alto.
func _scena_nodo(c: Costruttore, g: RandomNumberGenerator) -> void:
	c.scatola(Vector3(30.0, 0.6, 40.0), "sabbia", Color("e8e0d4"), Arredi.T(Vector3(-15.0, -0.66, -4.0)))
	c.scatola(Vector3(30.0, 0.6, 40.0), "sabbia", Color("3c3856"), Arredi.T(Vector3(15.0, -0.66, -4.0)))
	Arredi.due_fili(c, Vector3(0, 3.4, -9.0), 16.0)
	for i in 18:
		var s := -1.0 if i % 2 else 1.0
		c.roccia(Vector3(s * g.randf_range(8.0, 15.0), -0.4, g.randf_range(-8.0, 3.0)), g.randf_range(0.3, 1.0), Color("f4eee4") if s < 0 else Color("2c2844"), i, 0.8)

## La strada di Iride: fra le àncore grandi, con il mare in piedi all'orizzonte.
func _scena_ancore(c: Costruttore, g: RandomNumberGenerator) -> void:
	Arredi.mare_in_piedi(self, Color("7ccac4"), Color("22688e"))
	for q: Array in [[-9.0, -7.4, 5.2, 0.5, -0.25], [-2.6, -9.4, 7.0, -0.4, 0.32], [5.4, -7.6, 6.0, 0.6, -0.2], [11.2, -9.6, 8.0, -0.3, 0.28]]:
		Arredi.ancora(c, Arredi.T(Vector3(q[0], _quota(q[0], q[1]) + q[2] * 0.34, q[1]), Vector3(0, q[3], q[4])), q[2], [Color("9a5a3c"), Color("6a5a5c"), Color("a0603c")][int(q[2]) % 3])
	c.zona = 3
	for i in 9:
		Arredi.catena(c, Vector3(-7.8 + i * 1.8, _quota(-7.8 + i * 1.8, -4.9) + 0.05, -4.9 - sin(i) * 0.3), Vector3(-6.0 + i * 1.8, _quota(-6.0 + i * 1.8, -4.9) + 0.05, -4.9 - sin(i + 1.0) * 0.3), 0.2)
	for i in 10:
		var x := g.randf_range(-11, 11)
		Arredi.alga(c, x, -5.7, _quota(x, -5.7), g.randf_range(0.5, 1.2), Color("7a9a5a") if i % 2 else Color("b86a4a"), i)

## La piazza davanti alla taverna: case a graticcio, la fontana di lato, prato ai bordi.
func _scena_piazza(c: Costruttore, g: RandomNumberGenerator) -> void:
	c.scatola(Vector3(26.0, 1.2, 14.0), "ciottoli", Color("a49cac"), Arredi.T(Vector3(0, -0.8, -0.4)))
	c.scatola(Vector3(90.0, 1.2, 40.0), "sabbia", Color("5c9a48"), Arredi.T(Vector3(0, -0.84, -14.0)))
	c.scatola(Vector3(60.0, 1.2, 9.0), "sabbia", Color("5c9a48"), Arredi.T(Vector3(0, -0.84, 10.4)))
	for q: Array in [[-9.6, 5.4, 3, 0, false], [-3.0, 6.0, 2, 4, false], [4.2, 5.4, 3, 2, true], [10.6, 5.2, 2, 1, false]]:
		c.zona += 1
		Citta.palazzo(c, Vector3(q[0], -0.25, -8.0), q[1], 4.2, q[2], q[3], {"tetto": Citta.TETTI[q[3]], "fronte": q[4], "accese": 2})
	c.zona = 12
	Citta.fontana(c, Vector3(9.4, -0.25, -2.4), 1.5)
	Citta.banco(c, Vector3(-9.0, -0.25, -3.2), Color("d5553f"), "frutta")
	Citta.albero(c, Vector3(0.9, -0.3, -6.4), 4.2, Citta.FOGLIA, 1, Color("f8d0dc"))
	for i in 7:
		Citta.cipresso(c, Vector3(-18.0 + i * 6.0, -0.4, -14.0 - (i % 2) * 3.0), 7.0, i)
	for x: float in [-6.6, 6.9]:
		Arredi.globo(c, x, -5.2, -0.3, false)
	for i in 26:
		var x := g.randf_range(-12.0, 12.0)
		Citta.ciuffo(c, Vector3(x, -0.3, g.randf_range(6.2, 7.6)), i)

## Una terrazza della Salita: case addosso ad altre case, panni stesi e lampioni spenti.
func _scena_salita(c: Costruttore, _g: RandomNumberGenerator) -> void:
	c.scatola(Vector3(30.0, 1.2, 14.0), "ciottoli", Color("b4a898"), Arredi.T(Vector3(0, -0.8, -0.4)))
	for q: Array in [[-12.4, 5.0, 3, 1, false, -0.25], [-6.6, 4.8, 3, 3, true, -0.25], [-0.8, 5.2, 3, 0, false, 0.5], [5.4, 5.4, 2, 2, true, 1.2], [11.8, 5.0, 3, 4, false, 1.9]]:
		c.zona += 1
		Citta.palazzo(c, Vector3(q[0], q[5], -8.4), q[1], 4.2, q[2], q[3], {"fronte": q[4], "accese": 0})
		c.scatola(Vector3(q[1] + 0.9, 3.0, 5.4), "pietra", Color("a89a8c"), Arredi.T(Vector3(q[0], q[5] - 1.5, -8.0)))
	for i in 8:
		c.zona = 20 + i / 4
		Citta.palazzo(c, Vector3(-19.0 + i * 5.4, 2.4 + (i % 2) * 1.4, -15.0 - (i % 2) * 2.0), 4.8, 3.8, 3, i + 1, {"porta": false, "cieca": true, "fronte": i % 3 == 1, "accese": 0})
	c.zona = 30
	for q: Array in [[-7.4, -4.4, -0.2], [0.2, -5.0, 0.5], [8.0, -4.4, 0.9]]:
		c.scatola(Vector3(0.9, 1.6, 0.9), "pietra", Color("9a8e84"), Arredi.T(Vector3(q[0], q[2] - 0.8, q[1])))
		Citta.lampione(c, Vector3(q[0], q[2], q[1]), true)
	c.tratto(Vector3(-6.0, 4.6, -5.6), Vector3(4.6, 5.0, -5.6), 0.025, 0.025, "tela", Color("e8e0d0"), 4)
	for i in 10:
		c.scatola(Vector3(0.5, 0.64 + 0.14 * (i % 3), 0.03), "tela", [Color("f4ead6"), Color("d86a5a"), Color("8ab0c8"), Color("f0d080"), Color("9ab87a")][i % 5], Arredi.T(Vector3(-5.4 + i * 1.06, 4.2 + i * 0.04, -5.6), Vector3(0.06 * (i % 3 - 1), 0, 0)))
	Citta.muretto(c, Vector2(-14.0, 6.9), Vector2(14.0, 6.9), -0.6)

## Il cortile della Chiocciola, con il telo teso davanti al faro.
func _scena_chiocciola(c: Costruttore, _g: RandomNumberGenerator) -> void:
	c.scatola(Vector3(30.0, 1.2, 14.0), "ciottoli", Color("d8c4a0"), Arredi.T(Vector3(0, -0.8, -0.4)))
	for q: Array in [[-13.0, 4.8, 3, 1, false, 0.7], [-7.6, 4.8, 3, 2, true, 0.35], [6.6, 4.8, 3, 3, true, -0.35], [12.2, 4.8, 3, 4, false, -0.7]]:
		c.zona += 1
		Citta.palazzo(c, Vector3(q[0], -0.25, -9.4 + absf(q[0]) * 0.16), q[1], 4.0, q[2], q[3], {"fronte": q[4], "accese": 1, "ry": q[5]})
	c.zona = 10
	Citta.campanile(c, Vector3(-2.6, -0.2, -9.6), 2.7, 8.4, Citta.TETTI[1])
	var d := Costruttore.new()   # il telo
	var tinte := [Color("2a1c3c"), Color("1c2444"), Color("1a1a26")]
	for i in 15:
		var x := -1.1 + i * 0.4
		d.scatola(Vector3(0.42, 4.4, 0.06), "tela", (tinte[i / 5] as Color).lightened(0.05 * (i % 2)), Arredi.T(Vector3(x, 5.2 + sin(i * 1.7) * 0.08, -7.6 + 0.05 * (i % 2)), Vector3(0, 0.12 * (i % 2), 0)))
	d.posa(self)
	c.alone(Vector3(2.0, 7.4, -9.0), 15.0, Color(1.0, 0.9, 0.66, 0.8))
	for i in 9:
		c.zona = 20 + i / 4
		var x := -21.0 + i * 5.2
		if absf(x - 1.6) > 2.0:
			Citta.palazzo(c, Vector3(x, 1.6 + (i % 2) * 1.3, -16.0 - (i % 2) * 2.0), 4.8, 3.8, 3, i + 1, {"porta": false, "cieca": true, "fronte": i % 3 == 1, "accese": 1})
	c.zona = 30
	for x: float in [-8.4, 8.4]:
		Arredi.globo(c, x, -4.6, -0.2)
	Citta.muretto(c, Vector2(-14.0, 6.9), Vector2(14.0, 6.9), -0.6)

## Il molo di Isola Piccola: la città da una parte, il vuoto dall'altra.
func _scena_isola(c: Costruttore, _g: RandomNumberGenerator) -> void:
	for i in 48:
		c.scatola(Vector3(0.6, 1.0, 12.6), "assi", Color("b88a5c").darkened(fposmod(i * 0.37, 0.16)), Arredi.T(Vector3(-14.6 + i * 0.62, -0.72, 0.9)))
	c.zona = 3
	for q: Array in [[-13.0, 4.8, 3, 1, false], [-8.2, 4.6, 3, 2, true], [-3.8, 4.0, 2, 4, false]]:
		c.zona += 1
		Citta.palazzo(c, Vector3(q[0], -0.25, -8.6), q[1], 4.0, q[2], q[3], {"fronte": q[4], "accese": 0})
	for i in 5:
		c.zona = 8 + i / 3
		Citta.palazzo(c, Vector3(-18.0 + i * 4.2, 2.6 + (i % 2) * 1.3, -14.0 - (i % 2) * 2.0), 4.2, 3.8, 3, i + 1, {"porta": false, "cieca": true, "fronte": i % 2 == 1, "accese": 0})
	c.zona = 12
	for i in 7:
		var x := -0.6 + i * 2.2
		c.cilindro(0.09, 0.11, 1.2, "legno", Arredi.TRAVE, Arredi.T(Vector3(x, 0.4, -5.2)), 7)
		if i < 6:
			c.tratto(Vector3(x, 0.8, -5.2), Vector3(x + 1.1, 0.55, -5.2), 0.03, 0.03, "tela", Arredi.CORDA, 5)
			c.tratto(Vector3(x + 1.1, 0.55, -5.2), Vector3(x + 2.2, 0.8, -5.2), 0.03, 0.03, "tela", Arredi.CORDA, 5)
	for q: Array in [[2.6, Arredi.ROSSO, 0.14], [8.4, Color("3f8ab8"), -0.12]]:   # le barche appese
		var x: float = q[0]
		c.zona += 1
		c.cilindro(0.12, 0.16, 5.0, "legno", Arredi.TRAVE, Arredi.T(Vector3(x - 1.5, 2.3, -5.6)), 8)
		c.tratto(Vector3(x - 1.5, 4.6, -5.6), Vector3(x + 1.7, 4.9, -6.8), 0.1, 0.08, "legno", Arredi.TRAVE, 7)
		c.scafo(3.0, 1.1, 0.6, -0.5, q[1], Arredi.T(Vector3(x + 0.8, 1.7, -6.6), Vector3(0, 0.25, q[2])))
		for k: float in [-1.2, 1.2]:
			c.tratto(Vector3(x + 0.8, 4.8, -6.6), Vector3(x + 0.8 + k, 1.9 + k * q[2], -6.6), 0.03, 0.03, "tela", Arredi.CORDA, 5)
	preload("res://mondo/isola.gd").drappo(c, Vector3(-0.9, -0.2, -5.4), 5.0)
	c.zona = 20
	for i in 9:   # lontano, la Schiena
		c.roccia(Vector3(-10.0 + i * 11.0, -6.0, -92.0 - (i % 3) * 5.0), 8.0 + (i * 5 % 4) * 1.6, Color("5a5a78"), i, 0.8)

## Le canne d'organo di corallo, fitte come un bosco.
func _scena_canne(c: Costruttore, g: RandomNumberGenerator) -> void:
	Arredi.mare_in_piedi(self, Color("8aa8d0"), Color("3a4a90"), Color("fff0f0"))
	var tinte := [Color("c0607a"), Color("a05aa0"), Color("d88a70"), Color("7a5ab0")]
	for i in 17:
		c.zona = 3 + i / 6
		var x := -12.0 + i * 1.5
		var z := -6.2 - (i % 3) * 1.5
		var y := _quota(x, z)
		for k in 4:
			var h := g.randf_range(2.2, 6.4)
			var r := g.randf_range(0.16, 0.32)
			var o := Arredi.T(Vector3(x + cos(k * 2.4) * 0.5, y + h * 0.5 - 0.2, z + sin(k * 2.4) * 0.4), Vector3(sin(k) * 0.05, 0, cos(k) * 0.05))
			var t: Color = tinte[i % 4].lerp(Color("f4c0c8"), g.randf() * 0.35)
			c.cilindro(r, r * 0.86, h, "scafo", t, o, 9)
			c.anello(r * 0.72, r * 1.22, "tela", t.lightened(0.3), o * Arredi.T(Vector3(0, h * 0.5, 0)))
			c.cilindro(r * 0.8, r * 0.8, 0.03, "tela", Color("2a1a3a"), o * Arredi.T(Vector3(0, h * 0.5 + 0.01, 0)), 9)
	_coralli(c, g, 8)

## Dentro la balena, di notte: costole che si chiudono in alto, e la luce la portano gli eroi.
func _scena_costole(c: Costruttore, g: RandomNumberGenerator) -> void:
	for i in 9:
		c.zona = 3 + i / 3
		var x := -12.0 + i * 3.0
		var prima := Vector3(x, 0.0, -6.0)
		for q in 8:
			var a := (q + 1) / 8.0 * 1.9
			var p := Vector3(x + 0.3 * sin(a * 1.4), sin(a * 0.86) * 7.4, -6.0 + (1.0 - cos(a)) * 3.6 - 0.5 * sin(a))
			c.tratto(prima, p, 0.42 - q * 0.036, 0.39 - q * 0.036, "intonaco", Color("f0e4cc").darkened(0.05 * (i % 3)), 9)
			prima = p
	for i in 8:
		var x := g.randf_range(-11, 11)
		Arredi.alga(c, x, -5.4, _quota(x, -5.4), g.randf_range(0.4, 1.0), Color("5a8a6a") if i % 2 else Color("9a5a78"), i)

## La corsa: a sinistra il mare si sta alzando, a destra il colle con le colonne.
func _scena_corsa(c: Costruttore, g: RandomNumberGenerator) -> void:
	c.zona = 3
	for i in 9:   # la parete d'acqua, con la cresta che cade
		var z := -4.0 - i * 2.4
		c.scafo(5.0, 9.0 - i * 0.3, 3.4, 1.0, Color("2f7aa0").lerp(Color("245a86"), i / 9.0), Arredi.T(Vector3(-13.6 - i * 0.7, 1.0, z), Vector3(0, 0.25, 0.1)))
		for k in 5:
			c.sfera(g.randf_range(0.5, 0.95), "tela", Color("ffffff") if k % 2 else Color("d8f2f4"), Arredi.T(Vector3(-11.4 - i * 0.7 + k * 0.3, 4.4 + sin(i + k) * 0.5 - k * 0.35, z + k * 0.6)), 8)
	c.zona = 4
	c.sfera(8.0, "roccia", Color("6a8a78"), Arredi.T(Vector3(13.0, -4.2, -21.0)).scaled_local(Vector3(1.5, 0.9, 0.8)), 20)
	for i in 5:
		Arredi.colonna(c, Vector3(5.6 + i * 3.6, 1.0 + sin((i + 0.5) / 5.0 * PI) * 2.0, -19.0 - i % 2 * 2.0), 3.6 + (i * 5 % 3) * 0.8, i, i % 3 == 1)
	_coralli(c, g, 7)

## Sul guscio: placche verdi, colonne, e il mare tutto intorno.
func _scena_dorso(c: Costruttore, g: RandomNumberGenerator) -> void:
	c.sfera(1.0, "roccia", Color("5f8f72"), Arredi.T(Vector3(-1.2, -3.0, -1.0)).scaled_local(Vector3(14.5, 2.75, 9.6)), 40)
	for i in 26:
		var x := g.randf_range(-11.0, 9.0)
		var z := g.randf_range(-7.4, -4.4) if i % 3 else g.randf_range(4.3, 5.4)
		var y := -3.0 + 2.75 * sqrt(maxf(0.0, 1.0 - pow((x + 1.2) / 14.5, 2) - pow((z + 1.0) / 9.6, 2)))
		c.zona = 3
		if i % 4 == 0:
			c.sfera(1.0, "tela", Color("6ab85e"), Arredi.T(Vector3(x, y, z)).scaled_local(Vector3(0.6, 0.12, 0.4)), 9)
		else:
			Arredi.alga(c, x, z, y, g.randf_range(0.4, 0.9), Color("5fb070") if i % 2 else Color("8ac06a"), i)
	c.zona = 4
	for q: Array in [[-10.6, -4.8, 3.4], [-7.0, -6.6, 5.2], [-2.2, -7.2, 4.2], [2.6, -6.8, 5.6]]:
		Arredi.colonna(c, Vector3(q[0], -0.9, q[1]), q[2], int(q[2]), q[2] < 4.0)

func _livello(y: float) -> void:
	livello = y
	acqua_n.position.y = y
	acqua_m.set_shader_parameter("quota", y)
	for i: int in fig:
		fig[i].mat.set_shader_parameter("acqua", y)

func quota_marea(n: int) -> float:
	return -0.3 if n == 0 else n * GRADINO - 0.14

func _nuova_figura(u: Dictionary) -> void:
	var chi_e: String = s.dati.unita[u.tipo].get("figura", u.tipo)
	var f := Figura.crea(chi_e, 1.05 if fogli_da_eroe(chi_e) else (0.95 if u.dim > 1 else 1.0))
	if u.tipo.begins_with("eco_"):   # la stessa persona, vista attraverso l'acqua
		f.mat.set_shader_parameter("tinta", Color(0.62, 0.7, 1.0, 0.25))
	add_child(f)
	f.verso = "dx" if u.lato == "eroi" else "sx"
	f.position = centro(u.c, u.dim)
	f.mat.set_shader_parameter("acqua", livello)
	fig[u.i] = f
	if s.piano.get("buio", false) and (u.lato == "eroi" or u.capo):
		var l := OmniLight3D.new()
		l.light_color = Color("ffb060") if u.lato == "eroi" else Color("ffe08a")
		l.light_energy = 1.5
		l.omni_range = 4.2
		l.light_specular = 0.0
		l.position = Vector3(0.2, 1.7, 0.9)
		f.add_child(l)
	f.suona(_riposo(u))
	vis[u.i] = {"pv": u.pv, "guardia": u.guardia, "rotta": false, "riparo": false}
	intenti[u.i] = u.intento.duplicate(true)

func fogli_da_eroe(tipo: String) -> bool:
	return Figura.fogli()[tipo].anim.has("guardia_lato")

func _riposo(u: Dictionary) -> String:
	if vis.has(u.i) and vis[u.i].rotta and fig[u.i].ha("rotto"):
		return "rotto"
	if u.aperto:
		return "aperto"
	return "guardia" if fig[u.i].ha("guardia") else "fermo"

func _process(dt: float) -> void:
	scossa = maxf(0.0, scossa - dt / Engine.time_scale * 2.6)   # in tempo reale, anche durante il fermo sul colpo
	_guarda_ora = _guarda_ora.lerp(cam_guarda, 1.0 - exp(-dt * (5.0 if _zoom_ora > 0.985 else 9.0)))
	var t := Time.get_ticks_msec() * 0.06
	_zoom_ora = lerpf(_zoom_ora, _zoom if int(Gioco.opzioni.scossa) > 0 else 1.0, 1.0 - exp(-dt * (7.0 if _zoom < 1.0 else 12.0)))
	cam.position = cam_pos * _zoom_ora + _guarda_ora + Vector3(sin(t * 1.3), cos(t * 1.7), 0) * scossa * scossa * 0.35 * [0.0, 0.4, 1.0][int(Gioco.opzioni.scossa)]

	_disegna_filo()

## Il filo d'oro fra i due eroi cuciti.
func _disegna_filo() -> void:
	if _filo == null:
		if s.legati.is_empty():
			return
		_filo = MeshInstance3D.new()
		var q := CylinderMesh.new()
		q.top_radius = 0.035
		q.bottom_radius = 0.035
		q.height = 1.0
		q.radial_segments = 5
		q.material = Costruttore.materiale("lume")
		_filo.mesh = q
		add_child(_filo)
	_filo.visible = not s.legati.is_empty()
	if _filo.visible:
		var a: Vector3 = fig[s.legati[0]].position + Vector3(0, 1.1, 0.2)
		var b: Vector3 = fig[s.legati[1]].position + Vector3(0, 1.1, 0.2)
		var d := b - a
		if d.length() > 0.05:
			var y := d.normalized()
			var x := y.cross(Vector3.FORWARD if absf(y.z) < 0.9 else Vector3.UP).normalized()
			_filo.transform = Transform3D(Basis(x, d, x.cross(y)), (a + b) * 0.5)

func inquadra(p: Vector3) -> void:
	cam_guarda = Vector3(0, 0.6, 0.85).lerp(p, 0.15)

# --- colori delle caselle ------------------------------------------------------

func _tingi(d: Dictionary, c: Vector2i, col: Color, pieno := 0.25, tratt := false, batte := false) -> void:
	var m: MeshInstance3D = d[c]
	m.visible = true
	m.position = centro(c)
	m.position.y = maxf(m.position.y, livello) + (0.05 if d == sotto else 0.075)
	var sm: ShaderMaterial = m.material_override
	sm.set_shader_parameter("tinta", col)
	sm.set_shader_parameter("pieno", pieno)
	sm.set_shader_parameter("tratteggio", 1.0 if tratt else 0.0)
	sm.set_shader_parameter("battito", 1.0 if batte else 0.0)

func _pulisci(d: Dictionary) -> void:
	for c: Vector2i in d:
		d[c].visible = false

func _aggiorna_tutto() -> void:
	for u in s.unita:
		if vis.has(u.i):
			vis[u.i].riparo = u.riparo
			vis[u.i].guardia = u.guardia
			vis[u.i].rotta = u.rotta
			intenti[u.i] = u.intento.duplicate(true)
	_pulisci(sotto)
	var poi := s.prossima_marea()
	for y in Scontro.A:
		for x in Scontro.L:
			var c := Vector2i(x, y)
			if s.allagata(c) != s.allagata(c, poi):
				_tingi(sotto, c, Color("7fe6ff") if poi > s.marea else Color("f2dca0"), 0.0, true)
	for v in s.nemici():
		if not s.si_vede(v):
			continue
		for c in s.zona(v):
			_tingi(sotto, c, Color("ff4a3c"), 0.3, false, true)
	_mostra_terreni()
	striscia.aggiorna()

func _mostra_terreni() -> void:
	for c: Vector2i in terreni.keys():
		if (terreni[c].tipo == "gesso" and not s.gesso.has(c)) or (terreni[c].tipo == "fuoco" and not s.fuoco.has(c)):
			terreni[c].n.queue_free()
			terreni.erase(c)
	for c: Vector2i in s.gesso:
		if not terreni.has(c):
			var m := MeshInstance3D.new()
			var q := PlaneMesh.new()
			q.size = Vector2(LX, LZ) * 0.92
			m.mesh = q
			var sm := StandardMaterial3D.new()
			sm.albedo_texture = load("res://arte/gesso.png")
			sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			sm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
			sm.render_priority = 1
			m.material_override = sm
			m.position = centro(c) + Vector3(0, 0.03, 0)
			add_child(m)
			terreni[c] = {"tipo": "gesso", "n": m}
	for c: Vector2i in s.fuoco:
		if terreni.has(c) and terreni[c].tipo == "fuoco":
			continue
		if terreni.has(c):
			terreni[c].n.queue_free()
		var n := Node3D.new()
		n.position = centro(c)
		add_child(n)
		_scintille(n, Vector3(0, 0.1, 0), Color(1.0, 0.55, 0.2), 22, false, 1.6)
		var l := OmniLight3D.new()
		l.light_color = Color("ff8a3c")
		l.light_energy = 2.0
		l.omni_range = 3.5
		l.position.y = 0.7
		n.add_child(l)
		terreni[c] = {"tipo": "fuoco", "n": n}

func _scintille(padre: Node, p: Vector3, col: Color, n: int, una_volta := true, forza := 3.0) -> void:
	var q := CPUParticles3D.new()
	q.amount = n
	q.lifetime = 0.7
	q.one_shot = una_volta
	q.explosiveness = 0.95 if una_volta else 0.0
	q.direction = Vector3.UP
	q.spread = 75.0 if una_volta else 12.0
	q.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	q.emission_sphere_radius = 0.2 if una_volta else 0.5
	q.gravity = Vector3(0, -7, 0) if una_volta else Vector3.ZERO
	q.initial_velocity_min = forza * 0.5
	q.initial_velocity_max = forza
	var m := QuadMesh.new()
	m.size = Vector2(0.12, 0.12)
	var sm := StandardMaterial3D.new()
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	sm.vertex_color_use_as_albedo = true
	m.material = sm
	q.mesh = m
	q.color = col * 1.5
	var cu := Curve.new()
	cu.add_point(Vector2(0, 1))
	cu.add_point(Vector2(1, 0))
	q.scale_amount_curve = cu
	q.position = p
	padre.add_child(q)
	q.emitting = true
	if una_volta:
		get_tree().create_timer(1.2).timeout.connect(q.queue_free)

# --- interfaccia ---------------------------------------------------------------

func _interfaccia() -> void:
	ui = Tema.radice(5, self)
	ui.add_child(SopraCampo.new(self))
	hud = Tema.margine(ui)
	var c := Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(c)
	striscia = Striscia.new(self)
	c.add_child(striscia)
	var m := Tema.bottone("Menu", _menu, 130, 72)
	m.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	m.offset_left = -130
	m.focus_mode = Control.FOCUS_NONE
	c.add_child(m)
	azioni = HBoxContainer.new()
	azioni.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	azioni.offset_top = -112
	azioni.offset_bottom = 0
	azioni.alignment = BoxContainer.ALIGNMENT_CENTER
	azioni.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(azioni)
	descr = PanelContainer.new()
	descr.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	descr.offset_top = -226
	descr.offset_bottom = -124
	descr.offset_right = 760
	descr.visible = false
	descr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(descr)
	descr_l = RichTextLabel.new()
	descr_l.bbcode_enabled = true
	descr_l.fit_content = true
	descr_l.scroll_active = false
	descr_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	descr_l.add_theme_font_size_override("normal_font_size", 26)
	descr_l.add_theme_font_size_override("bold_font_size", 28)
	descr.add_child(descr_l)
	conferma_b = Tema.bottone("Conferma", conferma, 250, 100)
	conferma_b.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	conferma_b.offset_left = -250
	conferma_b.offset_top = -226
	conferma_b.offset_bottom = -124
	conferma_b.focus_mode = Control.FOCUS_NONE
	conferma_b.add_theme_stylebox_override("normal", Tema.riquadro(Color("b8701c"), Tema.CARTA, 16, 14, 3))
	conferma_b.add_theme_font_size_override("font_size", 34)
	conferma_b.visible = false
	c.add_child(conferma_b)
	dialogo = Dialogo.new()
	ui.add_child(dialogo)

func _bottoni() -> void:
	for n in azioni.get_children():
		azioni.remove_child(n)
		n.queue_free()
	if chi.is_empty():
		return
	azioni.add_child(_scheda())
	for id: String in chi.abilita:
		var a := s.ab(id, chi)
		var b := Tema.bottone("", premi.bind(id), 178, 104)
		b.name = id
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.size_flags_stretch_ratio = 1.0
		b.focus_mode = Control.FOCUS_NONE
		b.disabled = not s.puo_usare(chi, id)
		if sel == id:
			b.add_theme_stylebox_override("normal", Tema.riquadro(Color("5a4a2a"), Tema.OTTONE, 12, 14, 5))
		var nome: String = a.nome
		b.draw.connect(func() -> void:
			var f: Font = load("res://ui/AlegreyaSans-Bold.ttf")
			var col := Tema.CARTA if not b.disabled else Color("8a8ca6")
			var corpo := 25
			var righe: Array = [nome]
			if f.get_string_size(nome, HORIZONTAL_ALIGNMENT_LEFT, -1, corpo).x > b.size.x - 20:
				var sp := nome.rfind(" ")
				righe = [nome.substr(0, sp), nome.substr(sp + 1)]
			for i in righe.size():
				b.draw_string(f, Vector2(10, (36 if righe.size() == 1 else 28) + i * 26), righe[i], HORIZONTAL_ALIGNMENT_CENTER, b.size.x - 20, corpo, col)
			var y := b.size.y - 24
			if a.has("tipo"):
				Icone.disegna(b, a.tipo, Vector2(28, y), 15)
			if a.has("oggetto"):
				b.draw_string(f, Vector2(10, y + 9), "×%d" % s.brodi, HORIZONTAL_ALIGNMENT_CENTER, b.size.x - 20, 25, Tema.OTTONE)
			for i in int(a.costo):
				b.draw_circle(Vector2(b.size.x - 22 - i * 22, y), 8, Tema.MARE if chi.get("fiato", 0) > i else Color("5a5c7c"))
			if a.has("ridai"):
				b.draw_arc(Vector2(b.size.x - 22, y), 8, 0, TAU, 20, Tema.MARE, 2.5, true)
				b.draw_string(f, Vector2(b.size.x - 52, y + 8), "+", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Tema.MARE))
		azioni.add_child(b)
	var torna: bool = chi.mosso
	azioni.add_child(Tema.bottone("Torna\nindietro" if torna else "Passa", annulla if torna else passa, 140, 104))
	if torna:
		azioni.add_child(Tema.bottone("Passa", passa, 110, 104))

func _scheda() -> Control:
	var u := chi
	var p := Control.new()
	p.custom_minimum_size = Vector2(250, 104)
	p.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.draw.connect(func() -> void:
		var f: Font = load("res://ui/AlegreyaSans-Bold.ttf")
		p.draw_style_box(Tema.riquadro(Color(Tema.INCHIOSTRO, 0.94), Tema.OTTONE, 12, 0), Rect2(Vector2.ZERO, p.size))
		var viso := Striscia.faccia(u, s.dati)
		p.draw_texture_rect_region(viso[0], Rect2(5, 5, 94, 94), viso[1])
		p.draw_string(f, Vector2(108, 30), u.nome, HORIZONTAL_ALIGNMENT_LEFT, -1, 27, Tema.CARTA)
		p.draw_rect(Rect2(108, 40, 128, 14), Color("3a3560"))
		p.draw_rect(Rect2(108, 40, 128.0 * u.pv / u.pvmax, 14), Color("7fc96a"))
		p.draw_string(f, Vector2(108, 74), "%d / %d" % [u.pv, u.pvmax], HORIZONTAL_ALIGNMENT_LEFT, -1, 21, Tema.CARTA)
		for i in Scontro.FIATO_MAX:
			p.draw_circle(Vector2(116 + i * 24, 88), 8, Tema.MARE if i < u.fiato else Color("45476a")))
	return p

func _menu() -> void:
	if not dialogo.aperto and not Gioco.in_cambio:
		var m := MenuBattaglia.new()
		m.b = self
		ui.add_child(m)

func consiglia(id: String) -> void:
	if _visti.has(id) or Gioco.segni.has("consiglio_" + id):
		return
	_visti[id] = true
	Gioco.segna("consiglio_" + id)
	if is_instance_valid(consiglio):
		consiglio.queue_free()
	consiglio = PanelContainer.new()
	consiglio.add_theme_stylebox_override("panel", Tema.riquadro(Tema.CARTA, Color("b98a4a"), 14, 16))
	consiglio.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l := Tema.etichetta(CONSIGLI[id], 26, Color("2a2135"))
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 900
	consiglio.add_child(l)
	ui.add_child(consiglio)
	consiglio.reset_size()
	consiglio.position = Vector2((ui.size.x - consiglio.size.x) * 0.5, ui.size.y - 142 - consiglio.size.y)
	var c := consiglio
	var w := c.create_tween()
	c.modulate.a = 0.0
	w.tween_property(c, "modulate:a", 1.0, 0.25)
	w.tween_interval(6.5)
	w.tween_property(c, "modulate:a", 0.0, 0.5)
	w.tween_callback(c.queue_free)

func annuncia(t: String, col := Tema.CARTA, tempo := 0.9) -> void:
	if is_instance_valid(cartiglio):
		cartiglio.queue_free()
	cartiglio = PanelContainer.new()
	cartiglio.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cartiglio.add_child(Tema.etichetta(t, 34, col, true))
	ui.add_child(cartiglio)
	cartiglio.reset_size()
	cartiglio.position = Vector2((ui.size.x - cartiglio.size.x) * 0.5, 104)
	var c := cartiglio
	var w := c.create_tween()
	w.tween_interval(tempo)
	w.tween_property(c, "modulate:a", 0.0, 0.3)
	w.tween_callback(c.queue_free)

func numero(p: Vector3, t: String, col: Color, corpo := 46) -> void:
	var l := Tema.etichetta(t, corpo, col, true)
	l.add_theme_color_override("font_outline_color", Tema.INCHIOSTRO)
	l.add_theme_constant_override("outline_size", 12)
	ui.add_child(l)
	l.reset_size()
	l.position = cam.unproject_position(p) - l.size * 0.5
	l.pivot_offset = l.size * 0.5
	l.scale = Vector2.ONE * 1.6
	var w := l.create_tween()
	w.tween_property(l, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	w.parallel().tween_property(l, "position:y", l.position.y - 46, 0.5).set_ease(Tween.EASE_OUT)
	w.tween_property(l, "modulate:a", 0.0, 0.35).set_delay(0.25)
	w.tween_callback(l.queue_free)

# --- scelte del giocatore ------------------------------------------------------

func _turno_eroe(u: Dictionary) -> void:
	chi = u
	in_attesa = true
	cursore = u.c
	inquadra(fig[u.i].position)
	fig[u.i].bordo(Color(1.0, 0.82, 0.4, 1.0))
	_deseleziona()
	if s.piano.get("buio", false) and not Gioco.vale("consiglio_buio"):
		consiglia("buio")
	elif s.turno < 2:
		consiglia("mossa")
	elif not s.nemici().filter(func(v: Dictionary) -> bool: return s.si_vede(v) and u.c in s.zona(v)).is_empty():
		consiglia("rosso")
	elif s.ordine(3).has(-1):
		consiglia("marea")
	elif s.nemici().any(func(v: Dictionary) -> bool: return v.spine) and not Gioco.vale("consiglio_ricci"):
		consiglia("ricci")
	elif s.nemici().any(func(v: Dictionary) -> bool: return v.tipo == "faro") and not Gioco.vale("consiglio_fascio"):
		consiglia("fascio")
	elif not s.legati.is_empty() and not Gioco.vale("consiglio_filo"):
		consiglia("filo")
	elif u.has("sue"):
		consiglia("scambia")
	elif s.nemici().any(func(v: Dictionary) -> bool: return v.tipo == "lampada") and not Gioco.vale("consiglio_ombra"):
		consiglia("ombra")
	elif s.nemici().any(func(v: Dictionary) -> bool: return v.tipo == "contabile") and not Gioco.vale("consiglio_conto"):
		consiglia("conto")
	elif s.nemici().any(func(v: Dictionary) -> bool: return v.tipo.begins_with("eco_")) and not Gioco.vale("consiglio_eco"):
		consiglia("eco")
	elif u.tipo == "cala":
		consiglia("due_mani")
	elif s.nemici().any(func(v: Dictionary) -> bool: return v.tipo == "provino") and not Gioco.vale("consiglio_scudo"):
		consiglia("scudo")
	elif u.tipo == "iride":
		consiglia("ritmo")
	elif u.tipo == "iride15":
		consiglia("mani")
	elif u.tipo == "tazio":
		consiglia("avanti")
	elif u.tipo == "nerina":
		consiglia("ancora")
	elif u.tipo == "ottavio":
		consiglia("ombrello")
	elif u.tipo == "rocco":
		consiglia("scambio")
	elif u.tipo == "sandro":
		consiglia("notaio")
	elif s.nemici().any(func(v: Dictionary) -> bool: return v.riparo):
		consiglia("riparo")
	elif s.marea > 0 and u.tipo == "lina":
		consiglia("bagnato")
	await scelta_fatta
	in_attesa = false
	fig[u.i].bordo(Color(1, 0.8, 0.4, 0))
	chi = {}
	_pulisci(sopra)
	_bottoni()

func _deseleziona() -> void:
	sel = ""
	mira = Vector2i(-1, -1)
	ante = {}
	pronte.clear()
	striscia.aggiorna()
	descr.visible = false
	conferma_b.visible = false
	_pulisci(sopra)
	if not chi.mosso:
		for c: Vector2i in s.raggiungibili(chi):
			if c != chi.c:
				_tingi(sopra, c, Color("6fb8ff"), 0.2)
	_bottoni()

func premi(id: String) -> void:
	if not in_attesa or not s.puo_usare(chi, id):
		return
	if sel == id:
		_deseleziona()
		return
	sel = id
	mira = Vector2i(-1, -1)
	ante = {}
	var a := s.ab(id, chi)
	pronte = s.bersagli(chi, id)
	_pulisci(sopra)
	var amico: bool = a.has("cura") or a.has("scambio") or a.has("anticipo") or a.has("terreno") and not a.has("pot") or a.has("luce") or a.has("ascolto")
	if not amico:
		for y in Scontro.A:
			for x in Scontro.L:
				var c := Vector2i(x, y)
				var d: Vector2i = c - chi.c
				if c != chi.c and absi(d.x) + absi(d.y) <= int(a.gittata) and (not a.get("linea", false) or d.x == 0 or d.y == 0):
					_tingi(sopra, c, Color("f2c46a"), 0.06)
	for c in pronte:
		_tingi(sopra, c, Color("8fe08a") if amico else Color("ffb03c"), 0.4)
	if is_instance_valid(consiglio):
		consiglio.queue_free()
	descr.visible = true
	var t: String = "[b]%s[/b]   %s" % [a.nome, a.testo]
	if pronte.is_empty():
		t += "\n[color=#ffb08a]%s[/color]" % ("Nessuno ne ha bisogno qui vicino." if a.has("cura") else "È già indebolito o rinviato." if a.has("clausola") or a.has("rinvio") else "Nessun bersaglio da qui: prova a spostarti prima.")
	elif pronte.size() > 1:
		t += "\n[color=#ffd98a]Scegli il bersaglio.[/color]"
	descr_l.text = t
	conferma_b.visible = false
	_bottoni()
	var presi := {}
	for c in pronte:
		var v := s.chi_in(c)
		presi[v.i if not v.is_empty() else -1 - c.x - c.y * 8] = c
	if presi.size() == 1:
		punta(pronte[0])

func punta(c: Vector2i) -> void:
	mira = c
	cursore = c
	ante = s.anteprima(chi, sel, c)
	premi_colori()
	conferma_b.visible = true
	var a := s.ab(sel, chi)
	var t: String = "[b]%s[/b]   %s" % [a.nome, a.testo]
	var pezzi: Array[String] = []
	for i: int in ante.danni:
		pezzi.append("%s −%d%s" % [s.unita[i].nome, ante.danni[i], " (KO)" if i in ante.ko else (" (guardia rotta)" if i in ante.rotte else "")])
	for i: int in ante.cure:
		pezzi.append("%s +%d" % [s.unita[i].nome, ante.cure[i]])
	if a.has("scambio"):
		pezzi.append("%s al riparo, %s al suo posto" % [s.chi_in(c).nome, chi.nome])
	elif a.has("anticipo"):
		pezzi.append("tocca subito a %s: in alto, la nuova fila dei turni" % s.chi_in(c).nome)
	elif a.has("clausola"):
		pezzi.append("%s colpirà più piano" % s.chi_in(c).nome)
	elif a.has("rinvio"):
		pezzi.append("in alto, la nuova fila dei turni")
	striscia.aggiorna()
	if not pezzi.is_empty():
		t += "\n[color=#ffd98a]%s[/color]" % ",  ".join(pezzi)
	descr_l.text = t
	Suoni.fx("mira", 1.0, 0.6)

func premi_colori() -> void:
	for c in pronte:
		_tingi(sopra, c, Color("ffb03c"), 0.18)
	if s.ab(sel, chi).get("terreno", "") == "gesso":
		for c in s.croce(mira):
			if not s.allagata(c):
				_tingi(sopra, c, Color.WHITE, 0.4)
	else:
		_tingi(sopra, mira, Color("fff0b0"), 0.55, false, true)
	for i: int in ante.get("arrivo", {}):
		for c in s.caselle(s.unita[i], ante.arrivo[i]):
			_tingi(sopra, c, Color("e08aff"), 0.35, true)

func tocca(c: Vector2i) -> void:
	if not in_attesa or not s.dentro(c):
		return
	cursore = c
	if sel != "":
		if c == mira:
			conferma()
			return
		if c in pronte:
			punta(c)
			return
		var v := s.chi_in(c)
		if not v.is_empty():
			for q in pronte:
				if q in s.caselle(v):
					if mira in s.caselle(v):
						conferma()
					else:
						punta(q)
					return
		_deseleziona()
		return
	if not chi.mosso and s.raggiungibili(chi).has(c) and c != chi.c:
		in_attesa = false
		_pulisci(sopra)
		Suoni.fx("tocco", 1.2)
		await mostra(s.muovi(chi, c))
		if s.piano.get("buio", false):   # da qui si vede altro
			_aggiorna_tutto()
		in_attesa = true
		_deseleziona()
		return
	var u := s.chi_in(c)
	if not u.is_empty():
		_informa(u)

func _informa(u: Dictionary) -> void:
	descr.visible = true
	var t := "[b]%s[/b]   Vita %d su %d. " % [u.nome, u.pv, u.pvmax]
	if u.lato == "nemici":
		t += "Teme: %s." % " e ".join(u.deboli)
		if u.riparo:
			t += " È in guardia."
		if not s.si_vede(u):
			t += "\nÈ troppo buio per capire che cosa prepara: serve qualcuno entro due caselle, o la mano a terra."
		elif u.intento.get("tipo", "") == "zona":
			t += "\nProssima mossa: %s, nelle caselle rosse." % u.intento.nome
		elif u.intento.get("tipo", "") == "insegue":
			t += "\nVuole raggiungere %s." % s.unita[u.intento.u].nome
	else:
		t += "Fiato %d." % u.fiato
	descr_l.text = t

func conferma() -> void:
	if not in_attesa or sel == "" or mira.x < 0:
		return
	in_attesa = false
	var id := sel
	var c := mira
	sel = ""
	ante = {}
	descr.visible = false
	conferma_b.visible = false
	_pulisci(sopra)
	azioni.visible = false
	await mostra(s.usa(chi, id, c))
	azioni.visible = true
	scelta_fatta.emit()

func annulla() -> void:
	if in_attesa and s.annulla_mossa(chi):
		fig[chi.i].position = centro(chi.c)
		if s.piano.get("buio", false):
			_aggiorna_tutto()
		_deseleziona()

func passa() -> void:
	if in_attesa:
		ante = {}
		descr.visible = false
		conferma_b.visible = false
		scelta_fatta.emit()

func _unhandled_input(e: InputEvent) -> void:
	if not in_attesa:
		return
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		var c := casella_sotto(e.position)
		if c.x >= 0:
			tocca(c)
		elif sel != "":
			_deseleziona()
	elif e.is_action_pressed("conferma"):
		tocca(cursore)
	elif e.is_action_pressed("annulla"):
		if sel != "":
			_deseleziona()
		else:
			annulla()
	elif e.is_action_pressed("menu"):
		_menu()
	elif e is InputEventKey and e.pressed and e.physical_keycode >= KEY_1 and e.physical_keycode <= KEY_4:
		premi(chi.abilita[e.physical_keycode - KEY_1])
	elif e is InputEventJoypadButton and e.pressed and e.button_index in [JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER]:
		var i: int = chi.abilita.find(sel) + (1 if e.button_index == JOY_BUTTON_RIGHT_SHOULDER else -1)
		premi(chi.abilita[posmod(i, chi.abilita.size())])
	else:
		for k: Array in [["sinistra", Vector2i.LEFT], ["destra", Vector2i.RIGHT], ["alto", Vector2i.UP], ["basso", Vector2i.DOWN]]:
			if e.is_action_pressed(k[0]) and s.dentro(cursore + k[1]):
				if sel == "":
					_deseleziona()
				else:
					if mira.x >= 0:
						premi_colori()
				cursore += k[1]
				_tingi(sopra, cursore, Color.WHITE, 0.1, false, true)

## Casella sotto il dito. In mira vince il personaggio toccato, anche se la figura copre altre caselle.
func casella_sotto(p: Vector2) -> Vector2i:
	if sel != "":
		var preso := Vector2i(-1, -1)   # se due corpi si coprono vince quello più vicino al dito
		var scarto := 1e9
		for c in pronte:
			var v := s.chi_in(c)
			if v.is_empty():
				continue
			var q: Vector3 = fig[v.i].position
			var a := cam.unproject_position(q)
			var b := cam.unproject_position(q + Vector3(0, s.dati.unita[v.tipo].get("alto", 3.2 if v.dim > 1 else 1.7) * 0.95, 0))
			var l := (a.y - b.y) * 0.45
			if Rect2(a.x - l, b.y, l * 2.0, a.y - b.y).has_point(p):
				var k := absf(p.x - a.x) / l + absf(p.y - (a.y + b.y) * 0.5) / (a.y - b.y) + (3.0 if v.dim > 1 else 0.0)   # il piccolo dietro al grande
				if k < scarto:
					scarto = k
					preso = mira if mira in s.caselle(v) else c
		if preso.x >= 0:
			return preso
	var o := cam.project_ray_origin(p)
	var d := cam.project_ray_normal(p)
	var meglio := Vector2i(-1, -1)
	var vicino := 1e9
	for y in Scontro.A:
		for x in Scontro.L:
			var c := Vector2i(x, y)
			var m := centro(c)
			m.y = maxf(m.y, livello)
			var t := (m.y - o.y) / d.y
			var q := o + d * t
			if absf(q.x - m.x) <= LX * 0.5 and absf(q.z - m.z) <= LZ * 0.5 and t < vicino:
				vicino = t
				meglio = c
	if sel != "" and meglio not in pronte:   # un dito appena fuori dalla casella vale lo stesso
		var entro := 44.0
		for c in pronte:
			var m := centro(c)
			m.y = maxf(m.y, livello)
			var k := cam.unproject_position(m).distance_to(p)
			if k < entro:
				entro = k
				meglio = c
	return meglio

# --- svolgimento ---------------------------------------------------------------

func aspetta(t: float) -> void:
	await get_tree().create_timer(t, false).timeout

func _ciclo() -> void:
	await aspetta(0.9)
	annuncia(s.piano.annuncio, Tema.OTTONE, 1.6)
	Suoni.fx("campana" if s.con_capo else "onda", 0.8)
	scossa = 0.7
	await aspetta(1.6)
	while s.esito == "":
		var u := s.corrente()
		striscia.aggiorna()
		if u.lato == "eroi":
			await mostra(s.inizia_eroe(u))
			_aggiorna_tutto()
			if u.pv > 0 and s.esito == "":
				await _turno_eroe(u)
			s.fine_turno(u)
		else:
			if u.i >= 0:
				inquadra(fig[u.i].position)
			await aspetta(0.25)
			await mostra(s.passo_automatico())
		_aggiorna_tutto()
	await aspetta(0.8)
	if s.esito == "vinta":
		_vinta()
	else:
		_persa()

func _vinta() -> void:
	Suoni.musica("")
	Suoni.fx("vittoria")
	annuncia(s.piano.get("vinta", "Vittoria!"), Tema.OTTONE, 1.8)
	for u in s.eroi():
		fig[u.i].suona("gioia")
	for u in s.nemici():   # chi si è fermato prima dell'ultimo colpo
		if fig[u.i].ha("rotto"):
			fig[u.i].suona("rotto")
	hud.visible = false
	_pulisci(sotto)
	inquadra(Vector3.ZERO)
	await aspetta(2.4)
	Gioco.brodi = s.brodi
	Gioco.prove += 1
	if s.piano.has("dopo"):
		Gioco.dopo = s.piano.dopo
		Gioco.vai(Gioco.luogo, Gioco.punto)
		return
	dialogo.apri()
	var testi: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://dati/dialoghi.json"))
	for r: Dictionary in testi.vittoria:
		if r.c == "":
			Suoni.fx("campana", 0.55, 1.2)
			scossa = 0.5
		await dialogo.riga(r.c, r.t, r.get("u", ""))
		await dialogo.toccato
	Gioco.segna("campana")
	Gioco.vai("santa_chiglia", Vector2(0.0, 6.6))

func _persa() -> void:
	Suoni.musica("")
	annuncia("L'acqua vi riporta a riva..." if s.piano.campo in ["fondale", "secca", "via", "cantina", "ponte"] else "Un passo indietro, e si respira...", Tema.CARTA, 2.0)
	await aspetta(2.4)
	if s.piano.has("dopo"):
		Gioco.dopo = s.piano.perso
		# un po' più indietro: lo scontro riparte quando si torna avanti, non appena si arriva
		var q: Array = s.piano.perso_punto
		Gioco.vai(Gioco.luogo, Vector2(q[0], q[1]))
		return
	Gioco.segna("perso")
	Gioco.vai("fondale", Vector2(30.5, 2.0))

func mostra(ev: Array[Dictionary]) -> void:
	await _mostra_eventi(ev)
	if _zoom < 1.0:
		_zoom = 1.0
		cam_guarda = Vector3(0, 0.6, 0.85)
		# si torna a scegliere solo a camera ferma: un tocco su una casella che scivola cadrebbe accanto
		while _zoom_ora < 0.985 or _guarda_ora.distance_to(cam_guarda) > 0.12:
			await get_tree().process_frame

func _mostra_eventi(ev: Array[Dictionary]) -> void:
	for e in ev:
		match e.e:
			"cammina": await _cammina(e)
			"azione": await _azione(e)
			"danno": await _danno(e)
			"guardia":
				vis[e.u].guardia = e.resta
			"rotta":
				vis[e.u].rotta = true
				intenti[e.u] = {}
				var f: Figura = fig[e.u]
				numero(f.position + Vector3(0, 2.4, 0), "GUARDIA ROTTA!", Color("ffe25a"), 40)
				Suoni.fx("rotta")
				scossa = 0.8
				_scintille(self, f.position + Vector3(0, 1, 0.3), Color("ffe25a"), 30)
				f.suona(_riposo(s.unita[e.u]))
				consiglia("rotta")
				await aspetta(0.6)
			"scambio":
				var w := create_tween().set_parallel()
				for i: int in [e.u, e.v]:
					w.tween_property(fig[i], "position", centro(s.unita[i].c), 0.32).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
				await w.finished
			"fiacco", "rinvio", "anticipo":
				numero(fig[e.u].position + Vector3(0, 1.7, 0), {"fiacco": "−40% danni", "rinvio": "più tardi", "anticipo": "tocca a te!"}[e.e], Color("ffd98a"), 38)
				await aspetta(0.5)
			"inchioda":
				numero(fig[e.u].position + Vector3(0, 1.7, 0), "inchiodato", Color("ffd98a"), 38)
				Suoni.fx("tonfo")
				await aspetta(0.4)
			"insieme":
				inquadra(fig[e.v].position)
				numero(fig[e.u].position + Vector3(0, 2.2, 0), "Insieme!", Color("ffe25a"), 42)
				fig[e.u].suona("colpo", true, "guardia")
				_verso(s.unita[e.u], fig[e.v].position)
				await _slancio(fig[e.u], fig[e.v].position)
				Suoni.fx("colpo", 1.15)
				_fendente(fig[e.v].position + Vector3(0, 1.1, 0.4), -1.0, Color("ffe6a0"))
			"cuce":
				consiglia("filo")
				numero(fig[e.u].position + Vector3(0, 1.9, 0), "cuciti", Color("ffd97a"), 42)
				numero(fig[e.v].position + Vector3(0, 1.9, 0), "cuciti", Color("ffd97a"), 42)
				Suoni.fx("arpione", 1.4)
				await aspetta(0.5)
			"scuce":
				numero((fig[e.u].position + fig[e.v].position) * 0.5 + Vector3(0, 1.6, 0), "il filo si spezza", Color("ffd97a"), 38)
				Suoni.fx("colpo", 1.8, 0.6)
			"scambia":
				consiglia("scambia")
				for k: int in [e.u, e.v]:
					numero(fig[k].position + Vector3(0, 1.9, 0), "mani scambiate", Color("8fe0ff"), 38)
				Suoni.fx("mira", 0.7)
				await aspetta(0.5)
			"apre":
				fig[e.u].suona("aperto")
				_scintille(self, fig[e.u].position + Vector3(0, 2.0, 0.6), Color("ffd97a"), 40)
				Suoni.fx("tamburo", 0.6)
				consiglia("cuore")
				await aspetta(0.4)
			"riprende":
				vis[e.u].rotta = false
				vis[e.u].guardia = s.unita[e.u].guardiamax
				fig[e.u].suona(_riposo(s.unita[e.u]))
				annuncia("%s si rimette in guardia" % s.unita[e.u].nome)
				await aspetta(0.8)
			"sposta":
				var u := s.unita[e.u]
				Suoni.fx("tira", 1.2, 0.7)
				var w := create_tween()
				w.tween_property(fig[e.u], "position", centro(e.a, u.dim), 0.28).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
				await w.finished
			"ko":
				var f: Figura = fig[e.u]
				var u := s.unita[e.u]
				f.suona("ko")
				Suoni.fx("ko")
				if u.lato == "nemici":
					await aspetta(0.5)
					var w := create_tween()
					w.tween_method(func(x: float) -> void: f.mat.set_shader_parameter("opaco", x), 1.0, 0.0, 0.7)
					if u.capo and u.dim > 1:
						for v in s.unita:
							if v.lato == "nemici" and v.pv > 0:
								v.pv = 0
								vis[v.i].pv = 0
								var h: Figura = fig[v.i]
								w.parallel().tween_property(h, "position:x", h.position.x + 9.0, 0.9)
					await w.finished
					f.visible = false
				else:
					await aspetta(0.5)
			"cura":
				vis[e.u].pv = s.unita[e.u].pv
				numero(fig[e.u].position + Vector3(0, 2, 0), "+%d" % e.n, Color("a8f08a"))
				_scintille(self, fig[e.u].position + Vector3(0, 0.8, 0.3), Color("a8f08a"), 24)
				Suoni.fx("cura")
				await aspetta(0.5)
			"riparo":
				vis[e.u].riparo = true
				fig[e.u].lampo(Color("ffe6a0"), 0.5)
			"ascolta":   # il fondo risponde: un cerchio sotto ogni passo
				for v in s.nemici():
					_onda_a_terra(fig[v.i].position, 1.6 * v.dim)
				_aggiorna_tutto()
				await aspetta(0.4)
			"terreno": _mostra_terreni()
			"marea": await _marea(e)
			"intento": intenti[e.u] = s.unita[e.u].intento.duplicate(true)
			"arriva":
				_nuova_figura(s.unita[e.u])
				var f: Figura = fig[e.u]
				var p := f.position
				f.position = p + Vector3(3 * signf(p.x), 0, 0)
				f.suona("cammina")
				annuncia("Arriva un altro granchio!" if s.unita[e.u].tipo == "granchio" else "Scendono granseole dal guscio!" if s.unita[e.u].tipo == "granseola" else "Arrivano i rinforzi!")
				var w := create_tween()
				w.tween_property(f, "position", p, 0.7)
				await w.finished
				f.suona("fermo")

func _cammina(e: Dictionary) -> void:
	var u := s.unita[e.u]
	var f: Figura = fig[e.u]
	f.suona("cammina")
	for c: Vector2i in e.via.slice(1):
		var a := centro(c, u.dim)
		var d := a - f.position
		if u.lato == "eroi" or absf(d.x) > 0.1:
			f.guarda(Vector2(d.x, d.z if u.lato == "eroi" else 0.0))
		var w := create_tween()
		w.tween_property(f, "position", a, 0.17 if u.lato == "eroi" else 0.2)
		await w.finished
		Suoni.fx("acqua" if s.allagata(c) else "passo", 1.0, 0.4)
	f.verso = "dx" if u.lato == "eroi" else "sx"
	f.suona(_riposo(u))
	inquadra(f.position)

func _verso(u: Dictionary, p: Vector3) -> void:
	var f: Figura = fig[u.i]
	if absf(p.x - f.position.x) > 0.3:
		f.guarda(Vector2(p.x - f.position.x, 0))

func _azione(e: Dictionary) -> void:
	var u := s.unita[e.u]
	var f: Figura = fig[e.u]
	var p := centro(e.c)
	inquadra(p)
	_verso(u, p)
	if u.lato == "nemici":
		if e.has("celle"):
			annuncia(e.ab, Color("ff9a80"), 1.0)
			_nemico_colpisce(u, f, e)
			await aspetta(0.45)
			if u.tipo != "paguro":
				var elettrico: bool = e.colpo == "fulmine"
				Suoni.fx("fulmine" if elettrico else ("fuoco" if e.colpo == "fuoco" else "schianto"))
				scossa = 0.8
				for c: Vector2i in e.celle:
					if elettrico and c == e.celle[0]:
						_fulmine(f.position + Vector3(0, 1.6, 0.1), centro(c) + Vector3(0, 0.3, 0.1))
					_scintille(self, centro(c) + Vector3(0, 0.2, 0), {"fulmine": Color("cfe8ff"), "fuoco": Color("ff8a3c")}.get(e.colpo, Color("8fe6ff") if s.allagata(c) else Color("e8c8a0")), 8, true, 4.0)
				_pulisci(sotto)
				return
			var campana: bool = e.ab.begins_with("Rintocco")
			Suoni.fx("campana" if campana else ("onda" if e.ab == "Ondata" else "schianto"))
			scossa = 1.0
			for c: Vector2i in e.celle:
				_scintille(self, centro(c) + Vector3(0, 0.2, 0), Color("8fe6ff") if s.allagata(c) or e.ab == "Ondata" else Color("e8c8a0"), 8, true, 4.0)
			_pulisci(sotto)
		else:
			f.suona("colpo", true, _riposo(u))
			await aspetta(0.28)
		return
	var a := s.ab(e.ab, u)
	annuncia(a.nome, Tema.CARTA, 0.7)
	cam_guarda = Vector3(0, 0.6, 0.85).lerp((f.position + p) * 0.5, 0.45)
	_zoom = 0.86
	var magia: bool = e.ab in ["gesso", "bottiglia", "fiamma", "luce", "brodo", "cambio", "clausola", "rinvio", "onda", "ritmo", "ascolto", "squillo", "avanti", "ombrello", "protocollo", "focaccia"]
	f.suona("magia" if magia else "colpo", true, "guardia")
	match GESTI.get(e.ab, e.ab):
		"ascolto":   # tre battiti che si allargano dalla mano
			await aspetta(0.2)
			for i in 3:
				Suoni.fx("tamburo", 0.8 + i * 0.08, 0.8)
				_onda_a_terra(f.position, 2.0 + i * 1.7)
				await aspetta(0.16)
		"squillo", "avanti":
			await aspetta(0.2)
			Suoni.fx("corno", 0.85 if e.ab == "squillo" else 1.25)
			for i in 3:
				_urto(f.position + Vector3(0.5, 1.3, 0.3), Color("ffd98a"), 0.7 + i * 0.4)
				await aspetta(0.1)
			_scintille(self, p + Vector3(0, 1.0, 0.3), Color("ffd98a"), 18)
			await aspetta(0.15)
		"getta":
			await aspetta(0.15)
			Suoni.fx("arpione", 0.7)
			await _lancio(f.position + Vector3(0.3, 1.6, 0.1), p + Vector3(0, 0.3, 0.1), Color("a8a0b0"))
			Suoni.fx("tonfo")
			scossa = 0.9
			_onda_a_terra(p, 1.6)
			_polvere(p)
		"arpione":
			Suoni.fx("arpione")
			await aspetta(0.16)
			await _corda(f.position + Vector3(0.5 * signf(p.x - f.position.x), 1.0, 0.1), p + Vector3(0, 0.8, 0.1))
		"bottiglia":
			await aspetta(0.3)
			await _lancio(f.position + Vector3(0, 1.6, 0.1), p + Vector3(0, 0.6, 0.1), Color("8fe0ff"))
			Suoni.fx("fulmine")
			scossa = 0.8
			_fulmine(p + Vector3(0, 9, 0), p)
			var prima := p
			for i: int in e.get("catena", []):
				_fulmine(prima + Vector3(0, 0.7, 0.1), fig[i].position + Vector3(0, 0.6, 0.1))
				prima = fig[i].position
		"fiamma":
			await aspetta(0.35)
			await _lancio(f.position + Vector3(0.4, 1.9, 0.1), p + Vector3(0, 0.8, 0.1), Color("ff9a4a"))
			Suoni.fx("fuoco")
			_scintille(self, p + Vector3(0, 0.5, 0.2), Color("ff8a3c"), 40, true, 5.0)
		"gesso":
			await aspetta(0.35)
			Suoni.fx("gesso")
			await aspetta(0.25)
		"luce":
			Suoni.fx("luce")
			var l := OmniLight3D.new()
			l.light_color = Color("ffd98a")
			l.omni_range = 9.0
			l.light_energy = 0.0
			l.position = f.position + Vector3(0.4, 2.2, 0.3)
			add_child(l)
			var w := create_tween()
			w.tween_property(l, "light_energy", 7.0, 0.3)
			w.tween_property(l, "light_energy", 0.0, 0.9)
			w.tween_callback(l.queue_free)
			await aspetta(0.6)
		"penna":
			await aspetta(0.2)
			await _lancio(f.position + Vector3(0.4, 1.3, 0.1), p + Vector3(0, 0.8, 0.1), Color("ff5a6a"))
			Suoni.fx("gesso", 1.5)
		"clausola", "rinvio":
			await aspetta(0.3)
			Suoni.fx("pagina", 0.8)
			_scintille(self, p + Vector3(0, 1.0, 0.3), Color("ffd98a") if e.ab == "clausola" else Color("a8d8ff"), 24)
			await aspetta(0.25)
		"onda":   # il colpo corre sotto le caselle fino al bersaglio
			await aspetta(0.2)
			Suoni.fx("tamburo")
			var passi := maxi(1, absi(e.c.x - u.c.x) + absi(e.c.y - u.c.y))
			for i in passi:
				var q := f.position.lerp(p, (i + 1.0) / passi)
				_onda_a_terra(q, 0.9)
				_polvere(q)
				await aspetta(0.07)
			scossa = 0.5
		"ritmo":
			for i in 2:
				Suoni.fx("tamburo", 1.0 + i * 0.12)
				_onda_a_terra(f.position, 2.2)
				await aspetta(0.22)
			_onda_a_terra(p, 1.4)
		"cambio":
			await aspetta(0.2)
			Suoni.fx("tira", 0.9)
		"brodo":
			await aspetta(0.35)
		_:
			await _slancio(f, p)
			Suoni.fx("colpo")
			_fendente(p + Vector3(0, 0.9, 0.35), signf(p.x - f.position.x), Icone.COL.get(a.get("tipo", ""), Tema.CARTA))

## Chi colpisce da vicino si butta avanti, e torna al suo posto da solo.
func _slancio(f: Figura, p: Vector3) -> void:
	var da := f.position
	var d := (p - da) * Vector3(1, 0, 1)
	var w := create_tween()
	w.tween_property(f, "position", da - d.normalized() * 0.16, 0.1).set_ease(Tween.EASE_OUT)
	w.tween_property(f, "position", da + d.normalized() * minf(0.6, d.length() * 0.45), 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await w.finished
	_polvere(da)
	var r := create_tween()
	r.tween_interval(0.16)
	r.tween_property(f, "position", da, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func _polvere(p: Vector3) -> void:
	_scintille(self, p + Vector3(0, 0.1, 0.1), Color("8fe6ff") if p.y < livello - 0.02 else Color("cdb692") * 0.7, 6, true, 1.6)

## Materiale per i bagliori disegnati a mano: pieno, senza luci, si spegne con l'alfa.
func _materiale_lampo(col: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.no_depth_test = true
	m.disable_fog = true
	m.albedo_color = col.lerp(Color.WHITE, 0.45) * Color(1.5, 1.5, 1.5, 1.0)
	return m

## La scia di un colpo: una mezzaluna che si apre e svanisce.
func _fendente(p: Vector3, verso: float, col: Color) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in 21:
		var t := i / 20.0
		var a := lerpf(-1.25, 1.35, t)
		var largo := 0.3 * sin(t * PI)
		for r: float in [1.0, 1.0 - largo]:
			st.add_vertex(Vector3(cos(a) * r, sin(a) * r, 0))
	_svanisce(st.commit(), p - Vector3(0.55 * verso, 0, 0), Vector3(0.5 * verso, 0.75, 1), Vector3(1.0 * verso, 1.15, 1), 0.24, col, -0.5 * verso)

## L'urto: un anello che si allarga, più grande se il colpo è forte.
func _urto(p: Vector3, col: Color, grande: float) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in 33:
		var a := i * TAU / 32.0
		for r: float in [1.0, 0.82]:
			st.add_vertex(Vector3(cos(a) * r, sin(a) * r, 0))
	_svanisce(st.commit(), p, Vector3.ONE * 0.2, Vector3.ONE * grande, 0.26, col)
	if grande >= 1.0 and Gioco.opzioni.lampi:
		var raggi := SurfaceTool.new()
		raggi.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in 8:
			var a := i * TAU / 8.0 + 0.2
			var l := 1.0 if i % 2 == 0 else 0.62
			for q: Vector2 in [Vector2.from_angle(a - 0.12) * 0.24, Vector2.from_angle(a) * l, Vector2.from_angle(a + 0.12) * 0.24]:
				raggi.add_vertex(Vector3(q.x, q.y, 0))
		_svanisce(raggi.commit(), p, Vector3.ONE * 0.5, Vector3.ONE * grande * 1.25, 0.2, Color.WHITE)

## Un cerchio sul terreno, per il tamburo di Iride.
func _onda_a_terra(p: Vector3, grande: float) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in 33:
		var a := i * TAU / 32.0
		for r: float in [1.0, 0.86]:
			st.add_vertex(Vector3(cos(a) * r, 0, sin(a) * r))
	_svanisce(st.commit(), Vector3(p.x, maxf(p.y, livello) + 0.12, p.z), Vector3.ONE * 0.25, Vector3.ONE * grande, 0.42, Color("ffc46a"))

func _svanisce(mesh: Mesh, p: Vector3, da: Vector3, a: Vector3, t: float, col: Color, gira := 0.0) -> void:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var sm := _materiale_lampo(col)
	m.material_override = sm
	m.position = p
	m.scale = da
	add_child(m)
	var w := create_tween().set_parallel()
	w.tween_property(m, "scale", a, t).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	w.tween_property(m, "rotation:z", gira, t)
	w.tween_property(sm, "albedo_color:a", 0.0, t).set_ease(Tween.EASE_IN)
	w.chain().tween_callback(m.queue_free)

func _nemico_colpisce(u: Dictionary, f: Figura, e: Dictionary) -> void:
	var da_lontano: bool = e.ab.begins_with("Rintocco") or e.colpo in ["fulmine", "fuoco"]
	f.suona("magia" if da_lontano and f.ha("magia") else "colpo", true, _riposo(u))
	if e.colpo == "fuoco" and not e.celle.is_empty():
		_lancio(f.position + Vector3(0, 1.5, 0.1), centro(e.celle[0]) + Vector3(0, 0.3, 0.1), Color("ff9a4a"))

func _corda(a: Vector3, b: Vector3) -> void:
	var m := MeshInstance3D.new()
	var sm := StandardMaterial3D.new()
	sm.albedo_color = Color("f0dcae")
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.material_override = sm
	var k := BoxMesh.new()
	k.size = Vector3(0.06, 0.06, 1.0)
	m.mesh = k
	add_child(m)
	var tira := func(t: float) -> void:
		var q := a.lerp(b, t)
		if a.distance_to(q) > 0.05:
			m.look_at_from_position((a + q) * 0.5, q, Vector3.UP)
			m.scale = Vector3(1, 1, a.distance_to(q))
	var w := create_tween()
	w.tween_method(tira, 0.02, 1.0, 0.14)
	await w.finished
	var w2 := create_tween()
	w2.tween_interval(0.1)
	w2.tween_method(tira, 1.0, 0.05, 0.3)
	w2.tween_callback(m.queue_free)

func _lancio(a: Vector3, b: Vector3, col: Color) -> void:
	var n := Node3D.new()
	add_child(n)
	var m := MeshInstance3D.new()
	var k := SphereMesh.new()
	k.radius = 0.14
	k.height = 0.28
	var sm := StandardMaterial3D.new()
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sm.albedo_color = col * 1.6
	m.mesh = k
	m.material_override = sm
	n.add_child(m)
	var l := OmniLight3D.new()
	l.light_color = col
	l.omni_range = 4.0
	l.light_energy = 2.5
	n.add_child(l)
	var w := create_tween()
	w.tween_method(func(t: float) -> void: n.position = a.lerp(b, t) + Vector3(0, sin(t * PI) * 1.2, 0), 0.0, 1.0, 0.34)
	await w.finished
	n.queue_free()

func _fulmine(a: Vector3, b: Vector3) -> void:
	var c := Costruttore.new()
	var g := RandomNumberGenerator.new()
	var p := a
	for i in 7:
		var q := a.lerp(b, (i + 1) / 7.0)
		if i < 6:
			q += Vector3(g.randf_range(-0.35, 0.35), g.randf_range(-0.2, 0.2), 0)
		c.tratto(p, q, 0.05, 0.05, "lume", Color("cfeaff"), 4)
		p = q
	var n := Node3D.new()
	add_child(n)
	c.posa(n)
	var l := OmniLight3D.new()
	l.light_color = Color("bfe4ff")
	l.light_energy = 6.0
	l.omni_range = 7.0
	l.position = b + Vector3(0, 1, 0.5)
	n.add_child(l)
	var w := create_tween()
	# due soli bagliori, sotto il limite di tre al secondo; con i lampi ridotti resta acceso e basta
	if Gioco.opzioni.lampi:
		for t: float in [0.12, 0.08]:
			w.tween_callback(func() -> void: n.visible = not n.visible).set_delay(t)
	w.tween_interval(0.14)
	w.tween_callback(n.queue_free)

func _danno(e: Dictionary) -> void:
	var u := s.unita[e.u]
	var f: Figura = fig[e.u]
	vis[e.u].pv = e.pv
	f.lampo(Color.WHITE, 0.2)
	if f.ha("colpito") and not vis[e.u].rotta:
		f.suona("colpito", true, _riposo(u))
	var alto := 2.6 if u.dim > 1 else 1.5
	numero(f.position + Vector3(randf_range(-0.2, 0.2), alto, 0), str(e.n) + ("!" if e.forte else ""), Color("ffe25a") if e.forte else (Color("ff9a88") if u.lato == "eroi" else Tema.CARTA), 54 if e.forte else 44)
	Suoni.fx("ferita" if u.lato == "eroi" else "colpo", 1.15 if e.forte else 1.0)
	var tinta: Color = Icone.COL.get(e.tipo, Color("ffd8a0"))
	_urto(f.position + Vector3(0, 0.9, 0.35), tinta, 1.0 if e.forte else 0.65)
	if e.forte and u.lato == "nemici":
		_zoom = 0.8
	scossa = maxf(scossa, 0.55 if e.forte or u.lato == "eroi" else 0.35)
	_scintille(self, f.position + Vector3(0, 0.9, 0.3), tinta, 18 if e.forte else 12)
	# piccolo fermo sul colpo
	Gioco.fermo_colpo()
	await aspetta(0.3)

func _marea(e: Dictionary) -> void:
	var acque: Array = s.piano.get("acque", ["La marea sale", "La marea si ritira"])
	inquadra(Vector3.ZERO)
	annuncia(acque[0] if e.a > e.da else (acque[1] if e.a < e.da else "L'acqua resta alta"), Color("a8ecff"), 1.2)
	Suoni.fx("onda")
	_pulisci(sotto)
	var w := create_tween()
	w.tween_method(_livello, livello, quota_marea(e.a), 1.2).set_trans(Tween.TRANS_SINE)
	await w.finished
	_mostra_terreni()

func _notification(cosa: int) -> void:
	if cosa == NOTIFICATION_WM_GO_BACK_REQUEST and in_attesa and not get_tree().paused:
		_menu()

func _exit_tree() -> void:
	Gioco.libera_tempo()
