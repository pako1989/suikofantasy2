class_name Scontro
extends RefCounted
## Regole della battaglia, senza grafica. Ogni azione restituisce una lista di eventi
## (dizionari con chiave "e") che la scena anima in ordine. Nessun caso: l'anteprima è esatta.

const L := 8
const A := 5
const FIATO_MAX := 5
const DIREZIONI: Array[Vector2i] = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]
const URTO_CONTRO := 14
const DANNO_FUOCO := 10
const DANNO_SPINE := 24

var dati: Dictionary
var piano: Dictionary = {}      # la voce di "scontri" da cui nasce la battaglia
var con_capo := false           # se c'è un capo, sconfitto lui è finita
var alt: PackedInt32Array = []
var unita: Array[Dictionary] = []
var gesso: Dictionary = {}      # casella -> turni di marea rimasti
var fuoco: Dictionary = {}
var marea := 0
var ciclo: Array = [0]
var fase := 0
var t_marea := 0.0
var periodo_marea := 160.0
var legati: Array = []           # i due eroi cuciti insieme: quello che sente uno, a metà lo sente l'altro
var brodi := 1
var ascolta := -1                # chi tiene la mano a terra: finché dura, il buio non nasconde niente
var turno := 0                  # quanti turni di unità sono passati
var esito := ""                 # "", "vinta", "persa"
var _annulla: Dictionary = {}

## Agli eroi si aggiunge la loro eco: stesso disegno, dall'altra parte del campo.
static func carica_dati() -> Dictionary:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://dati/scontro.json"))
	for id: String in d.unita.keys():
		var b: Dictionary = d.unita[id]
		if b.lato != "eroi":
			continue
		var lontano: bool = id in ["lina", "ulisse", "sandro", "iride"]
		var x := {"nome": "Quasi " + b.nome, "lato": "nemici", "figura": id, "pv": int(b.pv) + 110, "att": float(b.att) + 24.0, "dif": float(b.dif) + 4.0, "vel": float(b.vel) - 1.5, "mov": 3, "guardia": 3,
			"deboli": ["fulmine", "fuoco"] if id in ["nora", "rocco", "cala"] else ["punta", "urto"], "alto": 2.15, "vicino": 3 if lontano else 1,
			"mosse": [{"nome": "Da lontano", "forma": "croce", "gittata": 4, "pot": 0.8}, {"nome": "Quasi uguale", "forma": "davanti", "pot": 1.0}] if lontano else [{"nome": "Passo gemello", "forma": "insegue", "pot": 0.95}, {"nome": "Colpo gemello", "forma": "linea", "pot": 0.85}]}
		if b.has("faccia"):
			x.faccia = b.faccia
		d.unita["eco_" + id] = x
	return d

## squadra = chi scende in campo; doni(id) = quello che livello e perle cambiano (vedi Gioco.doni).
static func crea(nome: String, brodi_portati := 1, facile := false, squadra: Array = ["nora", "lina", "ulisse"], doni := Callable()) -> Scontro:
	var s := Scontro.new()
	s.dati = carica_dati()
	var d: Dictionary = s.dati.scontri[nome]
	s.piano = d
	for riga: String in d.altezze:
		for c in riga:
			s.alt.append(int(c))
	s.ciclo = d.marea
	s.marea = int(s.ciclo[0])
	s.periodo_marea = 1000.0 / float(d.vel_marea)
	s.t_marea = s.periodo_marea
	s.brodi = brodi_portati
	if d.has("con") and d.con not in squadra:   # chi non può mancare: prende il posto dell'ultimo
		squadra = squadra.slice(0, d.eroi.size() - 1) + [d.con]
	for i in mini(squadra.size(), d.eroi.size()):
		var u := s.aggiungi(squadra[i], Vector2i(int(d.eroi[i][0]), int(d.eroi[i][1])))
		if doni.is_valid():
			s._dona(u, doni.call(squadra[i]))
	s.brodi += int(d.get("brodi", 0))
	for u in s.unita:
		u.fiato = mini(FIATO_MAX, u.fiato + int(d.get("fiato", 0)))
	for u: Array in d.nemici:
		if u[0] == "eco":   # l'eco di chi sta in quel posto della squadra
			if int(u[3]) < squadra.size():
				s.aggiungi("eco_" + squadra[int(u[3])], Vector2i(int(u[1]), int(u[2])), facile)
			continue
		s.aggiungi(u[0], Vector2i(int(u[1]), int(u[2])), facile)
	s.con_capo = s.unita.any(func(u: Dictionary) -> bool: return u.capo)
	for u in s.nemici():
		s._pianifica(u)
	return s

func _dona(u: Dictionary, d: Dictionary) -> void:
	u.pvmax = roundi(u.pvmax * d.pv)
	u.pv = u.pvmax
	u.att *= d.att
	u.dif *= d.dif
	u.vel += d.vel
	u.t = 1000.0 / u.vel
	u.mov += int(d.mov)
	u.fiato = mini(FIATO_MAX, u.fiato + int(d.fiato))
	u.primo = d.tipo

func aggiungi(tipo: String, c: Vector2i, facile := false) -> Dictionary:
	var b: Dictionary = dati.unita[tipo]
	var u := {
		"i": unita.size(), "tipo": tipo, "nome": b.nome, "lato": b.lato, "c": c, "dim": int(b.get("dim", 1)),
		"pv": int(b.pv), "pvmax": int(b.pv), "att": float(b.att), "dif": float(b.dif), "vel": float(b.vel), "mov": int(b.mov),
		"guardia": int(b.get("guardia", 0)), "guardiamax": int(b.get("guardia", 0)), "deboli": b.get("deboli", []),
		"abilita": b.get("abilita", []), "fiato": 2, "rotta": false, "riparo": false, "luce": false, "acquatico": b.get("acquatico", false),
		"pesante": b.get("pesante", false), "capo": b.get("capo", false), "mosso": false, "intento": {}, "conta": 0, "furia": false,
		"riparo_da": -1, "fiacco": false, "rinviato": false, "primo": "", "mosse": b.get("mosse", []), "alla_meta": b.get("alla_meta", {}), "vicino": int(b.get("vicino", 1)), "spine": b.get("spine", false),
		"cuore": b.get("cuore", false), "aperto": false, "inchiodato": false,
		"t": 1000.0 / float(b.vel),
	}
	if facile and u.lato == "nemici":
		u.att *= 0.75
	unita.append(u)
	return u

# --- domande sul campo ---------------------------------------------------------

func dentro(c: Vector2i) -> bool:
	return c.x >= 0 and c.y >= 0 and c.x < L and c.y < A

func altezza(c: Vector2i) -> int:
	return alt[c.y * L + c.x]

func allagata(c: Vector2i, livello := marea) -> bool:
	return dentro(c) and altezza(c) < livello

func prossima_marea() -> int:
	return int(ciclo[(fase + 1) % ciclo.size()])

func vivi(lato: String) -> Array[Dictionary]:
	return unita.filter(func(u: Dictionary) -> bool: return u.lato == lato and u.pv > 0)

func eroi() -> Array[Dictionary]:
	return vivi("eroi")

func nemici() -> Array[Dictionary]:
	return vivi("nemici")

func caselle(u: Dictionary, c: Vector2i = u.c) -> Array[Vector2i]:
	var r: Array[Vector2i] = []
	for y in int(u.dim):
		for x in int(u.dim):
			r.append(c + Vector2i(x, y))
	return r

func chi_in(c: Vector2i, tranne := -1) -> Dictionary:
	for u in unita:
		if u.pv > 0 and u.i != tranne and c in caselle(u):
			return u
	return {}

func distanza(a: Vector2i, u: Dictionary) -> int:
	var m := 99
	for c in caselle(u):
		m = mini(m, absi(a.x - c.x) + absi(a.y - c.y))
	return m

func bagnata(u: Dictionary) -> bool:
	return caselle(u).any(func(c: Vector2i) -> bool: return allagata(c))

func ci_sta(u: Dictionary, c: Vector2i) -> bool:
	for q in caselle(u, c):
		if not dentro(q) or not chi_in(q, u.i).is_empty():
			return false
	return true

## Caselle raggiungibili e loro costo. L'acqua costa doppio, un gradino alto più di 1 non si sale.
func raggiungibili(u: Dictionary, passi := -1) -> Dictionary:
	var m: int = (0 if u.inchiodato else u.mov) if passi < 0 else passi
	var costo := {u.c: 0}
	var coda: Array[Vector2i] = [u.c]
	while not coda.is_empty():
		var c: Vector2i = coda.pop_front()
		for d in DIREZIONI:
			var n := c + d
			if not ci_sta(u, n):
				continue
			if u.dim == 1 and absi(altezza(n) - altezza(c)) > 1:
				continue
			var k: int = costo[c] + (2 if allagata(n) and not u.acquatico else 1)
			if k <= m and k < costo.get(n, 99):
				costo[n] = k
				coda.append(n)
	return costo

func corrente() -> Dictionary:
	var m: Dictionary = {}
	for u in unita:
		if u.pv > 0 and (m.is_empty() or u.t < m.t - 0.001):
			m = u
	if m.is_empty() or t_marea < m.t - 0.001:
		return {"tipo": "marea", "lato": "marea", "i": -1}
	return m

## I prossimi n turni, per la striscia in alto.
func ordine(n := 8) -> Array[int]:
	var t := {-1: t_marea}
	for u in unita:
		if u.pv > 0:
			t[u.i] = u.t
	var r: Array[int] = []
	while r.size() < n:
		var k := -1
		for i: int in t:
			if t[i] < t[k] - 0.001 or (absf(t[i] - t[k]) <= 0.001 and k == -1 and i >= 0):
				k = i
		r.append(k)
		t[k] += periodo_marea if k < 0 else 1000.0 / unita[k].vel
	return r

# --- azioni degli eroi ---------------------------------------------------------

## Un'abilità come la usa "u": una perla può cambiare il tipo del suo primo colpo.
func ab(id: String, u: Dictionary = {}) -> Dictionary:
	var a: Dictionary = dati.abilita[id]
	if u.get("primo", "") != "" and u.abilita[0] == id and a.has("tipo"):
		a = a.duplicate()
		a.tipo = u.primo
	return a

func puo_usare(u: Dictionary, id: String) -> bool:
	var a := ab(id)
	return u.fiato >= int(a.costo) and (not a.has("oggetto") or brodi > 0)

func bersagli(u: Dictionary, id: String, da: Vector2i = u.c) -> Array[Vector2i]:
	var a := ab(id)
	var g := int(a.gittata)
	var r: Array[Vector2i] = []
	if a.has("luce") or a.has("ascolto"):
		return [da]
	if a.has("scambio") or a.has("anticipo"):
		for v in eroi():
			if v.i != u.i and distanza(da, v) <= g:
				r.append(v.c)
		return r
	if a.has("cura"):
		for v in eroi():
			if v.pv < v.pvmax and (distanza(da, v) <= g or v.i == u.i):
				r.append(da if v.i == u.i else v.c)
		return r
	if a.get("terreno", "") == "gesso":
		for y in A:
			for x in L:
				var c := Vector2i(x, y)
				if absi(x - da.x) + absi(y - da.y) <= g and not allagata(c):
					r.append(c)
		return r
	for v in nemici():
		if (a.has("rinvio") and v.rinviato) or (a.has("clausola") and v.fiacco):
			continue
		for c in caselle(v):
			var d := absi(da.x - c.x) + absi(da.y - c.y)
			if d > g:
				continue
			if a.get("linea", false):
				if da.x != c.x and da.y != c.y:
					continue
				var passo := (c - da).sign()
				var q := da + passo
				var libero := true
				while q != c:
					var o := chi_in(q, u.i)
					if not o.is_empty() and o.i != v.i:
						libero = false
					q += passo
				if not libero:
					continue
			r.append(c)
	return r

func croce(c: Vector2i) -> Array[Vector2i]:
	var r: Array[Vector2i] = [c]
	for d in DIREZIONI:
		if dentro(c + d):
			r.append(c + d)
	return r

## Danno di un colpo, uguale in anteprima e in partita.
func danno(u: Dictionary, v: Dictionary, pot: float, tipo: String) -> int:
	var d: float = u.att * pot * 60.0 / (60.0 + v.dif)
	if tipo in v.deboli:
		d *= 1.4
	if v.rotta:
		d *= 1.5
	if tipo == "fulmine" and bagnata(v):
		d *= 1.5
	if tipo == "fuoco" and bagnata(v):
		d *= 0.5
	if v.cuore:   # chiuso si difende, aperto batte
		d *= 1.5 if v.aperto else 0.75
	if u.fiacco:
		d *= 0.6
	if v.riparo:
		d *= 0.6
	if v.lato == "eroi":
		if caselle(v).any(func(c: Vector2i) -> bool: return gesso.has(c)):
			d *= 0.6
	return maxi(1, roundi(d))

## Prova l'azione su una copia e riassume: {danni:{i:n}, cure:{i:n}, guardia:{i:n}, arrivo:{i:c}, rotte:[i], ko:[i]}
func anteprima(u: Dictionary, id: String, c: Vector2i) -> Dictionary:
	var s := copia()
	var r := {"danni": {}, "cure": {}, "guardia": {}, "arrivo": {}, "rotte": [], "ko": []}
	for e in s.usa(s.unita[u.i], id, c):
		match e.e:
			"danno": r.danni[e.u] = r.danni.get(e.u, 0) + e.n
			"cura": r.cure[e.u] = e.n
			"guardia": r.guardia[e.u] = r.guardia.get(e.u, 0) + e.n
			"sposta": r.arrivo[e.u] = e.a
			"rotta": r.rotte.append(e.u)
			"ko": r.ko.append(e.u)
	r.rinvio = [] if s.ordine(8) == ordine(8) else s.ordine(8)
	return r

func copia() -> Scontro:
	var s := Scontro.new()
	s.dati = dati
	s.alt = alt
	s.unita = unita.duplicate(true)
	s.piano = piano
	s.con_capo = con_capo
	s.gesso = gesso.duplicate()
	s.fuoco = fuoco.duplicate()
	s.marea = marea
	s.ciclo = ciclo
	s.fase = fase
	s.t_marea = t_marea
	s.periodo_marea = periodo_marea
	s.brodi = brodi
	s.legati = legati.duplicate()
	s.ascolta = ascolta
	s.turno = turno
	return s

func muovi(u: Dictionary, c: Vector2i) -> Array[Dictionary]:
	if u.mosso or c == u.c or not raggiungibili(u).has(c):
		return []
	_annulla = {"i": u.i, "c": u.c}
	var ev: Array[Dictionary] = [{"e": "cammina", "u": u.i, "da": u.c, "a": c, "via": percorso(u, c)}]
	u.c = c
	u.mosso = true
	return ev

func annulla_mossa(u: Dictionary) -> bool:
	if not u.mosso or _annulla.get("i", -1) != u.i:
		return false
	u.c = _annulla.c
	u.mosso = false
	return true

func percorso(u: Dictionary, c: Vector2i) -> Array[Vector2i]:
	var costo := raggiungibili(u)
	var via: Array[Vector2i] = [c]
	while via[0] != u.c:
		var meglio := via[0]
		for d in DIREZIONI:
			var n: Vector2i = via[0] + d
			if costo.has(n) and costo[n] < costo[meglio] and (u.dim > 1 or absi(altezza(n) - altezza(via[0])) <= 1):
				meglio = n
		if meglio == via[0]:
			break
		via.push_front(meglio)
	return via

func usa(u: Dictionary, id: String, c: Vector2i) -> Array[Dictionary]:
	var a := ab(id, u)
	var ev: Array[Dictionary] = [{"e": "azione", "u": u.i, "ab": id, "c": c}]
	u.fiato = clampi(u.fiato - int(a.costo) + int(a.get("ridai", 0)), 0, FIATO_MAX)
	if a.has("cura"):
		brodi -= 1
		var v := chi_in(c)
		var n := mini(int(a.cura), v.pvmax - v.pv)
		v.pv += n
		ev.append({"e": "cura", "u": v.i, "n": n})
	elif a.has("scambio"):
		var v := chi_in(c)
		var mio: Vector2i = u.c
		u.c = v.c
		v.c = mio
		_ripara(v, u, ev)
		ev.append({"e": "scambio", "u": u.i, "v": v.i})
	elif a.has("anticipo"):   # l'amico agisce subito dopo chi batte il tempo
		var v := chi_in(c)
		v.t = minf(v.t, u.t + 0.01)
		ev.append({"e": "anticipo", "u": v.i})
	elif a.has("clausola"):
		var v := chi_in(c)
		v.fiacco = true
		ev.append({"e": "fiacco", "u": v.i})
	elif a.has("rinvio"):
		var v := chi_in(c)
		v.rinviato = true
		v.t += float(a.rinvio) * 1000.0 / v.vel
		ev.append({"e": "rinvio", "u": v.i})
	elif a.has("ascolto"):
		ascolta = u.i
		for v in eroi():
			if distanza(u.c, v) <= 2:
				_ripara(v, u, ev)
		ev.append({"e": "ascolta", "u": u.i})
	elif a.has("luce"):
		u.luce = true
		for v in eroi():
			if distanza(u.c, v) <= 1:
				_ripara(v, u, ev)
		for v in nemici():
			if v.intento.get("tipo", "") == "insegue":
				v.intento.u = u.i
				ev.append({"e": "intento", "u": v.i})
	elif a.get("terreno", "") == "gesso":
		for q in croce(c):
			if not allagata(q):
				gesso[q] = 3
		ev.append({"e": "terreno"})
	else:
		var v := chi_in(c)
		var bagnato := bagnata(v)
		var presi: Array[Dictionary] = [v]
		if a.tipo == "fulmine" and bagnato:
			presi = _catena(v)
			ev[0]["catena"] = presi.map(func(x: Dictionary) -> int: return x.i)
		for w in presi:
			_colpisci(u, w, float(a.pot) * (1.0 if w.i == v.i else 0.6), a.tipo, ev)
		if a.has("coppia"):
			for w in eroi():
				if w.tipo == a.coppia and w.i != u.i and v.pv > 0 and distanza(w.c, v) <= 2:
					ev.append({"e": "insieme", "u": w.i, "v": v.i})
					_colpisci(w, v, float(a.pot) * 0.8, a.tipo, ev)
		if a.has("inchioda") and v.pv > 0:
			v.inchiodato = true
			ev.append({"e": "inchioda", "u": v.i})
		if a.has("spinta") and v.pv > 0:
			var via := _direzione(u.c, c)
			_spingi(v, via if int(a.spinta) > 0 else -via, absi(int(a.spinta)), ev)
		if a.get("terreno", "") == "fuoco" and not allagata(c):
			fuoco[c] = 2
			ev.append({"e": "terreno"})
	_controlla(ev)
	return ev

func _ripara(v: Dictionary, da: Dictionary, ev: Array[Dictionary]) -> void:
	v.riparo = true
	v.riparo_da = da.i
	ev.append({"e": "riparo", "u": v.i})

func _direzione(da: Vector2i, a: Vector2i) -> Vector2i:
	var d := a - da
	return Vector2i(signi(d.x), 0) if absi(d.x) >= absi(d.y) else Vector2i(0, signi(d.y))

## Tutti quelli nell'acqua collegati al bersaglio, casella bagnata per casella bagnata.
func _catena(v: Dictionary) -> Array[Dictionary]:
	var presi: Array[Dictionary] = [v]
	var i := 0
	while i < presi.size():
		for w in unita:
			if w.pv > 0 and w not in presi and bagnata(w) and caselle(w).any(func(c: Vector2i) -> bool: return distanza(c, presi[i]) <= 1):
				presi.append(w)
		i += 1
	return presi

func _colpisci(u: Dictionary, v: Dictionary, pot: float, tipo: String, ev: Array[Dictionary]) -> void:
	var n := danno(u, v, pot, tipo)
	_ferisci(v, n, ev, tipo in v.deboli, tipo)
	if v.pv > 0 and tipo in v.deboli:
		_incrina(v, 2 if tipo == "fulmine" and bagnata(v) else 1, ev)

## Certi scontri finiscono prima dell'ultimo colpo: sotto questa vita il capo non scende.
func fermata(v: Dictionary) -> int:
	return ceili(v.pvmax * float(piano.get("fine_a", 0.0))) if v.capo else 0

func _ferisci(v: Dictionary, n: int, ev: Array[Dictionary], forte := false, tipo := "") -> void:
	v.pv = maxi(fermata(v), v.pv - n)
	ev.append({"e": "danno", "u": v.i, "n": n, "forte": forte, "tipo": tipo, "pv": v.pv})
	if v.pv == 0:
		v.intento = {}
		ev.append({"e": "ko", "u": v.i})
	if tipo != "filo" and v.i in legati:
		_filo(ev)
		if not legati.is_empty():
			var w: Dictionary = unita[legati[0] if legati[1] == v.i else legati[1]]
			_ferisci(w, maxi(1, roundi(n * 0.5)), ev, false, "filo")

## Il filo si spezza se i due si allontanano di quattro caselle, o se uno cade.
func _filo(ev: Array[Dictionary]) -> void:
	if legati.is_empty():
		return
	var a: Dictionary = unita[legati[0]]
	var b: Dictionary = unita[legati[1]]
	if a.pv <= 0 or b.pv <= 0 or distanza(a.c, b) > 3:
		legati = []
		ev.append({"e": "scuce", "u": a.i, "v": b.i})

## L'Ago lega i due eroi più vicini fra loro.
func _cuci(ev: Array[Dictionary]) -> void:
	var h := eroi()
	var v := 99
	for i in h.size():
		for j in range(i + 1, h.size()):
			var k := distanza(h[i].c, h[j])
			if k < v:
				v = k
				legati = [h[i].i, h[j].i]
	if v > 3:
		legati = []
	else:
		ev.append({"e": "cuce", "u": legati[0], "v": legati[1]})

## I due eroi più vicini si scambiano le abilità: ognuno usa una volta quelle dell'altro, poi riprende le sue.
func _scambia(ev: Array[Dictionary]) -> void:
	var h := eroi().filter(func(u: Dictionary) -> bool: return not u.has("sue"))
	var v := 99
	var due: Array[Dictionary] = []
	for i in h.size():
		for j in range(i + 1, h.size()):
			var k := distanza(h[i].c, h[j])
			if k < v:
				v = k
				due.assign([h[i], h[j]])
	if due.is_empty():
		return
	for u in due:
		u.sue = u.abilita
	due[0].abilita = due[1].sue
	due[1].abilita = due[0].sue
	ev.append({"e": "scambia", "u": due[0].i, "v": due[1].i})

func _incrina(v: Dictionary, n: int, ev: Array[Dictionary]) -> void:
	if v.guardiamax == 0 or v.rotta:
		return
	v.guardia = maxi(0, v.guardia - n)
	ev.append({"e": "guardia", "u": v.i, "n": n, "resta": v.guardia})
	if v.guardia == 0:
		v.rotta = true
		v.intento = {}
		ev.append({"e": "rotta", "u": v.i})

func _spingi(v: Dictionary, d: Vector2i, n: int, ev: Array[Dictionary]) -> void:
	if d == Vector2i.ZERO:
		return
	if v.pesante:
		n -= 1
	var da: Vector2i = v.c
	var contro: Dictionary = {}
	var sbatte := false
	for k in n:
		var q: Vector2i = v.c + d
		if ci_sta(v, q) and (v.dim > 1 or altezza(q) - altezza(v.c) <= 1):
			v.c = q
			continue
		sbatte = true
		for x in caselle(v, q):
			if dentro(x) and contro.is_empty():
				contro = chi_in(x, v.i)
		break
	if v.c != da:
		ev.append({"e": "sposta", "u": v.i, "da": da, "a": v.c})
	if sbatte and contro.get("spine", false) and v.pv > 0:
		_ferisci(v, DANNO_SPINE, ev, true, "punta")
		if v.pv > 0:
			_incrina(v, 1, ev)
	# Chi è tirato e si ferma contro un eroe non sbatte: è arrivato
	if sbatte and v.pv > 0 and (contro.is_empty() or contro.lato == v.lato):
		_ferisci(v, URTO_CONTRO, ev, false, "urto")
		if v.pv > 0:
			_incrina(v, 1, ev)
		if not contro.is_empty() and contro.pv > 0:
			_ferisci(contro, URTO_CONTRO, ev, false, "urto")
			if contro.pv > 0:
				_incrina(contro, 1, ev)
	if v.pv > 0 and v.c != da and fuoco.has(v.c):
		_ferisci(v, DANNO_FUOCO, ev, false, "fuoco")

# --- scorrere dei turni --------------------------------------------------------

## Da chiamare quando tocca a un eroe, prima di farlo agire.
func inizia_eroe(u: Dictionary) -> Array[Dictionary]:
	var ev: Array[Dictionary] = []
	u.mosso = false
	u.fiato = mini(FIATO_MAX, u.fiato + 1)
	u.luce = false
	if ascolta == u.i:
		ascolta = -1
	for v in unita:
		if v.riparo_da == u.i:
			v.riparo = false
			v.riparo_da = -1
	_scotta(u, ev)
	_controlla(ev)
	return ev

func fine_turno(u: Dictionary) -> void:
	u.t += 1000.0 / u.vel
	turno += 1
	if u.has("sue"):
		u.abilita = u.sue
		u.erase("sue")
	_annulla = {}

## Fa agire la marea o un nemico.
func passo_automatico() -> Array[Dictionary]:
	var u := corrente()
	var ev: Array[Dictionary] = []
	if u.i < 0:
		_passa_marea(ev)
		t_marea += periodo_marea
	else:
		_scotta(u, ev)
		if u.pv > 0:
			if u.riparo_da == u.i:
				u.riparo = false
				u.riparo_da = -1
			if u.rotta:
				u.rotta = false
				u.guardia = u.guardiamax
				ev.append({"e": "riprende", "u": u.i})
			else:
				u.aperto = false
				_agisci(u, ev)
			u.fiacco = false
			u.rinviato = false
			if u.pv > 0:
				if u.capo or not u.mosse.is_empty():
					_avvicina(u, ev)
				u.inchiodato = false
				_pianifica(u)
				ev.append({"e": "intento", "u": u.i})
		fine_turno(u)
	_controlla(ev)
	return ev

func _scotta(u: Dictionary, ev: Array[Dictionary]) -> void:
	if caselle(u).any(func(c: Vector2i) -> bool: return fuoco.has(c)):
		_ferisci(u, DANNO_FUOCO, ev, false, "fuoco")

func _passa_marea(ev: Array[Dictionary]) -> void:
	fase = (fase + 1) % ciclo.size()
	_livello(int(ciclo[fase]), ev)
	for m: Dictionary in [gesso, fuoco]:
		for c: Vector2i in m.keys():
			m[c] -= 1
			if m[c] <= 0:
				m.erase(c)
	ev.append({"e": "terreno"})

func _livello(n: int, ev: Array[Dictionary]) -> void:
	ev.append({"e": "marea", "da": marea, "a": n})
	marea = n
	for m: Dictionary in [gesso, fuoco]:
		for c: Vector2i in m.keys():
			if allagata(c):
				m.erase(c)

func _controlla(ev: Array[Dictionary]) -> void:
	if esito != "":
		return
	_filo(ev)
	# i ricci da soli non sono un nemico: se restano solo loro, è finita
	if eroi().is_empty():
		esito = "persa"
	elif nemici().all(func(u: Dictionary) -> bool: return u.spine) or con_capo and not unita.any(func(u: Dictionary) -> bool: return u.capo and u.pv > fermata(u)):
		esito = "vinta"
	if esito != "":
		ev.append({"e": "fine", "esito": esito})

# --- nemici --------------------------------------------------------------------

func _preda(u: Dictionary) -> Dictionary:
	var m: Dictionary = {}
	var v := 1e9
	for h in eroi():
		var p: float = distanza(h.c, u) * 10.0 + h.pv * 0.12 - (100.0 if h.luce else 0.0)
		if p < v:
			v = p
			m = h
	return m

## Sceglie e mostra la prossima mossa. "zona" è relativa al nemico: se lo sposti, si sposta anche lei.
func _pianifica(u: Dictionary) -> void:
	var h := _preda(u)
	if h.is_empty():
		u.intento = {}
		return
	if not u.mosse.is_empty():
		_pianifica_mosse(u, h)
		return
	if not u.capo:
		u.intento = {"tipo": "insegue", "u": h.i, "nome": "Tenaglia", "pot": 1.0}
		return
	u.conta += 1
	if u.pv < u.pvmax * 0.5 and not u.furia:
		u.furia = true
		u.intento = {"tipo": "zona", "nome": "Rintocco di piena", "pot": 0.6, "celle": _intorno(1), "piena": true}
		return
	if u.conta % 3 == 0:
		u.intento = {"tipo": "zona", "nome": "Rintocco", "pot": 0.75, "celle": _intorno(2), "fiato": 1}
		return
	var d := _verso(u, h)
	if u.conta % 3 == 2:
		u.intento = {"tipo": "zona", "nome": "Ondata", "pot": 0.7, "celle": _striscia(d), "spinta": d}
	else:
		u.intento = {"tipo": "zona", "nome": "Martellata", "pot": 1.35, "celle": _davanti(d)}

## Nemici descritti nei dati: ripetono in ordine le loro "mosse"; a metà vita, una volta sola, "alla_meta".
func _pianifica_mosse(u: Dictionary, h: Dictionary) -> void:
	var m: Dictionary = u.mosse[u.conta % u.mosse.size()]
	if not u.alla_meta.is_empty() and u.pv < u.pvmax * 0.5 and not u.furia:
		u.furia = true
		m = u.alla_meta
	else:
		u.conta += 1
	var d := _verso(u, h)
	u.intento = {"tipo": "zona", "nome": m.nome, "pot": float(m.pot), "colpo": m.get("colpo", "zona"), "celle": []}
	for k: String in ["fiato", "guardia", "arriva", "carica", "scudo", "apre", "cuce", "scambia"]:
		if m.has(k):
			u.intento[k] = m[k]
	if m.has("spinta"):
		u.intento.spinta = d
	elif m.has("tira"):
		u.intento.spinta = -d
	match m.forma:
		"insegue":
			u.intento = {"tipo": "insegue", "u": h.i, "nome": m.nome, "pot": float(m.pot)}
		"croce":     # cade dove sta l'eroe adesso, se è a tiro
			var q: Vector2i = h.c
			while absi(q.x - u.c.x) + absi(q.y - u.c.y) > int(m.gittata):
				q -= _direzione(u.c, q)
			for c in croce(q):
				if c != u.c:
					u.intento.celle.append(c - u.c)
		"linea": u.intento.celle = _striscia(d, u.dim)
		"corsia":    # tre file intere: chi è di lato si salva
			for k in range(1, L):
				for s in [-1, 0, 1]:
					u.intento.celle.append(d * k + Vector2i(d.y, d.x) * s)
		"davanti": u.intento.celle = _davanti(d, u.dim)
		"scacchi":   # una casella sì e una no: basta un passo per salvarsi
			var q := caselle(u, Vector2i.ZERO)
			for y in range(-A, A + 1):
				for x in range(-L, L + 1):
					if posmod(x + y, 2) == int(m.get("pari", 0)) and Vector2i(x, y) not in q:
						u.intento.celle.append(Vector2i(x, y))
		"luce":      # riempie tutto il campo, tranne le caselle all'ombra di un gradino
			for y in A:
				for x in L:
					var c := Vector2i(x, y)
					if c not in caselle(u) and not in_ombra(c, u.c):
						u.intento.celle.append(c - u.c)
		"spazzata":  # tre caselle affiancate davanti, più larga che lunga
			for s in [-1, 0, 1]:
				u.intento.celle.append(d + Vector2i(d.y, d.x) * s)
		"intorno": u.intento.celle = _intorno(int(m.get("raggio", 1)), u.dim)

## Fra la casella e la luce, sulla stessa fila, c'è un gradino più alto di lei.
func in_ombra(c: Vector2i, da: Vector2i) -> bool:
	var x := c.x + signi(da.x - c.x)
	while x != da.x and x >= 0 and x < L:
		if altezza(Vector2i(x, c.y)) > altezza(c):
			return true
		x += signi(da.x - c.x)
	return false

func _verso(u: Dictionary, h: Dictionary) -> Vector2i:
	var m := Vector2i.LEFT
	var v := 99
	for d in DIREZIONI:
		for c in caselle(u):
			var k: int = absi(h.c.x - c.x - d.x) + absi(h.c.y - c.y - d.y)
			if k < v and (c + d) not in caselle(u):
				v = k
				m = d
	return m

func _davanti(d: Vector2i, dim := 2) -> Array[Vector2i]:
	var r: Array[Vector2i] = []
	for k in [1, 2]:
		for s in dim:
			if d.x != 0:
				r.append(Vector2i(-k if d.x < 0 else dim - 1 + k, s))
			else:
				r.append(Vector2i(s, -k if d.y < 0 else dim - 1 + k))
	return r

func _striscia(d: Vector2i, dim := 2) -> Array[Vector2i]:
	var r: Array[Vector2i] = []
	for k in range(1, L):
		for s in dim:
			if d.x != 0:
				r.append(Vector2i(-k if d.x < 0 else dim - 1 + k, s))
			else:
				r.append(Vector2i(s, -k if d.y < 0 else dim - 1 + k))
	return r

func _intorno(n: int, dim := 2) -> Array[Vector2i]:
	var r: Array[Vector2i] = []
	for y in range(-n, dim + n):
		for x in range(-n, dim + n):
			var fx := maxi(maxi(-x, x - dim + 1), 0)
			var fy := maxi(maxi(-y, y - dim + 1), 0)
			if fx + fy > 0 and fx + fy <= n:
				r.append(Vector2i(x, y))
	return r

func zona(u: Dictionary) -> Array[Vector2i]:
	var r: Array[Vector2i] = []
	for c: Vector2i in u.intento.get("celle", []):
		if dentro(u.c + c):
			r.append(u.c + c)
	return r

## Nel buio la mossa di un nemico si vede solo da vicino, o con una mano a terra.
func si_vede(u: Dictionary) -> bool:
	return not piano.get("buio", false) or ascolta >= 0 or eroi().any(func(h: Dictionary) -> bool: return distanza(h.c, u) <= 2)

func _avvicina(u: Dictionary, ev: Array[Dictionary]) -> void:
	var h := _preda(u)
	if h.is_empty():
		return
	var meglio: Vector2i = u.c
	# chi tira da lontano non viene addosso: cerca la sua distanza
	var v := absi(distanza(h.c, u) - u.vicino) * 10
	var r := raggiungibili(u)
	for c: Vector2i in r:
		var k: int = 99
		for q in caselle(u, c):
			k = mini(k, absi(q.x - h.c.x) + absi(q.y - h.c.y))
		k = absi(k - u.vicino) * 10 + r[c]
		if k < v:
			v = k
			meglio = c
	if meglio != u.c:
		ev.append({"e": "cammina", "u": u.i, "da": u.c, "a": meglio, "via": percorso(u, meglio)})
		u.c = meglio

func _agisci(u: Dictionary, ev: Array[Dictionary]) -> void:
	var n: Dictionary = u.intento
	if n.is_empty():
		return
	if n.tipo == "insegue":
		var h: Dictionary = unita[n.u]
		if h.pv <= 0:
			h = _preda(u)
		if h.is_empty():
			return
		if distanza(u.c, h) > 1:
			_avvicina_a(u, h, ev)
		if distanza(u.c, h) == 1:
			ev.append({"e": "azione", "u": u.i, "ab": "tenaglia", "c": h.c})
			_colpisci(u, h, n.pot, "punta", ev)
		return
	var z := zona(u)
	ev.append({"e": "azione", "u": u.i, "ab": n.nome, "c": u.c, "celle": z, "colpo": n.get("colpo", "zona")})
	if n.get("guardia", false):
		_ripara(u, u, ev)
	if n.get("scudo", false):   # chi gli sta accanto si ripara con lui
		for v in nemici():
			if v.i != u.i and distanza(u.c, v) <= 1:
				_ripara(v, u, ev)
	if n.get("apre", false):
		u.aperto = true
		ev.append({"e": "apre", "u": u.i})
	if n.get("cuce", false):
		_cuci(ev)
	if n.get("scambia", false):
		_scambia(ev)
	for q: Array in n.get("arriva", []):
		for c: Vector2i in [Vector2i(7, 0), Vector2i(7, 4), Vector2i(6, 0), Vector2i(6, 4), Vector2i(7, 2)]:
			if chi_in(c).is_empty():
				var g := aggiungi(q[0], c)
				g.t += u.t
				g.att *= float(q[1])
				_pianifica(g)
				ev.append({"e": "arriva", "u": g.i})
				break
	if n.get("piena", false):
		fase = ciclo.find(2)
		_livello(2, ev)
		t_marea = maxf(t_marea, u.t + periodo_marea)
		for c in [Vector2i(7, 0), Vector2i(7, 4), Vector2i(0, 0), Vector2i(0, 4)]:
			if chi_in(c).is_empty():
				var g := aggiungi("granchio", c)
				g.t += u.t
				g.att = minf(g.att, 22.0 * u.att / 27.0)
				_pianifica(g)
				ev.append({"e": "arriva", "u": g.i})
				break
	for v in unita.duplicate():
		if v.i == u.i or v.pv <= 0 or not caselle(v).any(func(c: Vector2i) -> bool: return c in z):
			continue
		_colpisci(u, v, n.pot, "urto" if v.lato == "nemici" and n.get("colpo", "zona") == "zona" else n.get("colpo", "zona"), ev)
		if n.has("fiato") and v.lato == "eroi":
			v.fiato = maxi(0, v.fiato - int(n.fiato))
		if n.has("spinta") and v.pv > 0:
			_spingi(v, n.spinta, 2, ev)
	if n.get("carica", false) and u.pv > 0:
		var da: Vector2i = u.c
		for q in z:
			if chi_in(q, u.i).is_empty():
				u.c = q
		if u.c != da:
			ev.append({"e": "sposta", "u": u.i, "da": da, "a": u.c})

func _avvicina_a(u: Dictionary, h: Dictionary, ev: Array[Dictionary]) -> void:
	var r := raggiungibili(u)
	var meglio: Vector2i = u.c
	var v := 999
	for c: Vector2i in r:
		var k: int = distanza(c, h) * 10 + r[c]
		if k < v:
			v = k
			meglio = c
	if meglio != u.c:
		ev.append({"e": "cammina", "u": u.i, "da": u.c, "a": meglio, "via": percorso(u, meglio)})
		u.c = meglio
