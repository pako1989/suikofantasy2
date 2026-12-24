extends SceneTree
## godot --headless --path . --script res://test/prove.gd [-- ir_]   (con un nome: solo le partite che cominciano così)

var ok := 0
var no := 0

func _initialize() -> void:
	for t: String in ["t_dati", "t_acqua", "t_arpione", "t_urto", "t_fulmine", "t_fuoco", "t_guardia", "t_zona_si_sposta", "t_luce", "t_gesso", "t_ordine", "t_annulla", "t_anteprima", "t_nuove", "t_capitolo2", "t_capitolo3", "t_capitolo4", "t_capitolo5", "t_iride", "t_partite"]:
		if call(t) != true:
			no += 1
			printerr("ROTTA ", t)
	print("Prove: %d riuscite, %d fallite" % [ok, no])
	quit(1 if no > 0 else 0)

func e(a, b, che: String) -> void:
	if a == b:
		ok += 1
	else:
		no += 1
		printerr("FALLITA %s: atteso %s, avuto %s" % [che, b, a])

func campo(altezze: Array, chi: Array) -> Scontro:
	var s := Scontro.new()
	s.dati = Scontro.carica_dati()
	for r: String in altezze:
		for c in r:
			s.alt.append(int(c))
	s.ciclo = [0, 1, 2, 1]
	for u: Array in chi:
		s.aggiungi(u[0], Vector2i(u[1], u[2]))
	return s

func piatto(chi: Array) -> Scontro:
	return campo(["00000000", "00000000", "00000000", "00000000", "00000000"], chi)

func t_dati() -> bool:
	var s := Scontro.crea("campana")
	e(s.alt.size(), 40, "campo 8x5")
	for u in s.unita:
		e(s.caselle(u).all(func(c: Vector2i) -> bool: return s.dentro(c) and s.chi_in(c, u.i).is_empty()), true, "posto libero per " + u.nome)
		for a: String in u.abilita:
			e(s.dati.abilita.has(a), true, "abilità " + a)
	return true

func t_acqua() -> bool:
	var s := piatto([["nora", 3, 2], ["granchio", 7, 0]])
	e(s.raggiungibili(s.unita[0]).size(), 23, "passi all'asciutto")
	s.marea = 1
	e(s.raggiungibili(s.unita[0]).size(), 5, "nell'acqua si va piano")
	e(s.raggiungibili(s.unita[1]).size() > 5, true, "il granchio nell'acqua no")
	return true

func t_arpione() -> bool:
	var s := piatto([["nora", 1, 2], ["granchio", 5, 2], ["granchio", 3, 4]])
	e(Vector2i(5, 2) in s.bersagli(s.unita[0], "arpione"), true, "in linea")
	e(Vector2i(3, 4) in s.bersagli(s.unita[0], "arpione"), false, "fuori linea")
	s.usa(s.unita[0], "arpione", Vector2i(5, 2))
	e(s.unita[1].c, Vector2i(3, 2), "tirato di 2")
	s.usa(s.unita[0], "arpione", Vector2i(3, 2))
	e(s.unita[1].c, Vector2i(2, 2), "si ferma davanti a Nora")
	var g := piatto([["nora", 1, 1], ["paguro", 4, 1]])
	g.usa(g.unita[0], "arpione", Vector2i(4, 1))
	e(g.unita[1].c, Vector2i(3, 1), "il paguro è pesante: 1 casella")
	return true

func t_urto() -> bool:
	var s := piatto([["nora", 5, 2], ["granchio", 6, 2], ["granchio", 0, 0]])
	var ev := s.usa(s.unita[0], "spallata", Vector2i(6, 2))
	e(s.unita[1].c, Vector2i(7, 2), "spinto fino al bordo")
	e(ev.filter(func(x: Dictionary) -> bool: return x.e == "danno").size(), 2, "colpo più urto")
	e(s.unita[1].rotta, true, "debolezza e urto rompono la guardia da 2")
	return true

func t_fulmine() -> bool:
	var s := piatto([["lina", 0, 0], ["granchio", 3, 0], ["granchio", 4, 0], ["nora", 3, 1], ["ulisse", 0, 4]])
	var a := s.danno(s.unita[0], s.unita[1], 1.15, "fulmine")
	s.marea = 1
	e(s.danno(s.unita[0], s.unita[1], 1.15, "fulmine") > a * 1.4, true, "l'acqua conduce")
	s.usa(s.unita[0], "bottiglia", Vector2i(3, 0))
	e(s.unita[2].pv < 60, true, "passa al granchio vicino")
	e(s.unita[3].pv < 130, true, "passa anche a Nora")
	e(s.unita[4].pv, 160, "non a chi è lontano")
	return true

func t_fuoco() -> bool:
	var s := piatto([["ulisse", 2, 2], ["paguro", 4, 2]])
	var a := s.danno(s.unita[0], s.unita[1], 1.45, "fuoco")
	s.usa(s.unita[0], "fiamma", Vector2i(4, 2))
	e(s.fuoco.has(Vector2i(4, 2)), true, "la casella brucia")
	var ev: Array[Dictionary] = []
	s._livello(1, ev)
	e(s.fuoco.is_empty(), true, "l'acqua spegne")
	e(s.danno(s.unita[0], s.unita[1], 1.45, "fuoco") < a * 0.6, true, "nell'acqua vale la metà")
	return true

func t_guardia() -> bool:
	var s := piatto([["ulisse", 3, 2], ["paguro", 4, 2]])
	s._pianifica(s.unita[1])
	for i in 5:
		s.usa(s.unita[0], "lanterna", Vector2i(4, 2))
	e(s.unita[1].rotta, true, "5 colpi giusti rompono la guardia")
	e(s.unita[1].intento.is_empty(), true, "e la mossa salta")
	s.unita[1].t = 0.0
	var pv: int = s.unita[0].pv
	s.passo_automatico()
	e(s.unita[0].pv, pv, "turno perso")
	e(s.unita[1].guardia, 5, "guardia rifatta")
	return true

func t_zona_si_sposta() -> bool:
	var s := piatto([["nora", 0, 2], ["paguro", 4, 2]])
	s._pianifica(s.unita[1])
	var z := s.zona(s.unita[1])
	s.usa(s.unita[0], "arpione", Vector2i(4, 2))
	e(s.zona(s.unita[1])[0], z[0] + Vector2i.LEFT, "la zona segue il paguro")
	return true

func t_luce() -> bool:
	var s := piatto([["ulisse", 1, 2], ["nora", 5, 2], ["lina", 1, 1], ["granchio", 6, 2]])
	s._pianifica(s.unita[3])
	e(s.unita[3].intento.u, 1, "mira la più vicina")
	s.usa(s.unita[0], "luce", Vector2i(1, 2))
	e(s.unita[3].intento.u, 0, "attirato da Ulisse")
	e([s.unita[2].riparo, s.unita[1].riparo], [true, false], "ripara chi è accanto")
	s.inizia_eroe(s.unita[0])
	e(s.unita[2].riparo, false, "finisce al turno di Ulisse")
	return true

func t_gesso() -> bool:
	var s := piatto([["lina", 1, 1], ["granchio", 6, 2]])
	var a := s.danno(s.unita[1], s.unita[0], 1.0, "punta")
	s.usa(s.unita[0], "gesso", Vector2i(1, 1))
	e(s.gesso.size(), 5, "croce di 5 caselle")
	e(s.danno(s.unita[1], s.unita[0], 1.0, "punta") < a, true, "il gesso ripara")
	var ev: Array[Dictionary] = []
	s._livello(1, ev)
	e(s.gesso.size(), 0, "l'acqua lava il gesso")
	return true

func t_ordine() -> bool:
	var s := Scontro.crea("campana")
	var previsto := s.ordine(6)
	var vero: Array[int] = []
	for i in 6:
		var u := s.corrente()
		vero.append(u.i)
		if u.i < 0:
			s.t_marea += s.periodo_marea
		else:
			s.fine_turno(u)
	e(vero, previsto, "la striscia dei turni dice il vero")
	e(-1 in s.ordine(8), true, "la marea è nell'ordine")
	return true

func t_annulla() -> bool:
	var s := piatto([["nora", 1, 1], ["granchio", 6, 2]])
	e(s.muovi(s.unita[0], Vector2i(7, 4)).is_empty(), true, "troppo lontano")
	s.muovi(s.unita[0], Vector2i(3, 1))
	e(s.annulla_mossa(s.unita[0]), true, "si può ripensare")
	e(s.unita[0].c, Vector2i(1, 1), "torna indietro")
	return true

func t_anteprima() -> bool:
	var s := piatto([["nora", 1, 2], ["granchio", 4, 2]])
	var a := s.anteprima(s.unita[0], "arpione", Vector2i(4, 2))
	e([s.unita[1].pv, s.unita[1].c, s.unita[0].fiato], [60, Vector2i(4, 2), 2], "l'anteprima non cambia nulla")
	s.usa(s.unita[0], "arpione", Vector2i(4, 2))
	e(60 - s.unita[1].pv, a.danni[1], "danno annunciato uguale a quello vero")
	e(s.unita[1].c, a.arrivo[1], "arrivo annunciato uguale a quello vero")
	return true

func t_nuove() -> bool:
	var s := piatto([["rocco", 1, 2], ["lina", 4, 2], ["esattore", 5, 2]])
	s.usa(s.unita[0], "cambio", Vector2i(4, 2))
	e([s.unita[0].c, s.unita[1].c, s.unita[1].riparo], [Vector2i(4, 2), Vector2i(1, 2), true], "cambio di posto")
	s.inizia_eroe(s.unita[0])
	e(s.unita[1].riparo, false, "il riparo di Rocco dura fino al suo turno")
	s = piatto([["sandro", 3, 2], ["esattore", 5, 2]])
	var a := s.danno(s.unita[1], s.unita[0], 1.0, "punta")
	s.usa(s.unita[0], "clausola", Vector2i(5, 2))
	e(s.danno(s.unita[1], s.unita[0], 1.0, "punta") < a * 0.7, true, "la clausola toglie forza")
	e(s.bersagli(s.unita[0], "clausola").is_empty(), true, "una clausola alla volta")
	var t: float = s.unita[1].t
	s.usa(s.unita[0], "rinvio", Vector2i(5, 2))
	e(s.unita[1].t > t, true, "il rinvio sposta il turno")
	s = piatto([["nora", 1, 2], ["razza", 6, 2]])
	s.unita[1].t = 0.0
	s._pianifica(s.unita[1])
	s.passo_automatico()
	e([s.unita[0].pv < 130, s.unita[1].c != Vector2i(6, 2)], [true, true], "la razza carica e attraversa il campo")
	s = Scontro.crea("campana", 1, false, ["nora"], func(_id: String) -> Dictionary: return {"pv": 1.15, "att": 1.0, "dif": 1.0, "vel": 0.8, "mov": 1, "fiato": 2, "tipo": "fulmine"})
	e([s.unita[0].pvmax, s.unita[0].mov, s.unita[0].fiato, s.ab("fiocina", s.unita[0]).tipo, s.ab("arpione", s.unita[0]).tipo], [150, 4, 4, "fulmine", "punta"], "le perle cambiano l'eroe")
	return true

func t_capitolo2() -> bool:
	var s := piatto([["iride", 1, 2], ["nora", 1, 1], ["murena", 4, 2], ["riccio", 7, 2]])
	s.usa(s.unita[0], "onda", Vector2i(4, 2))
	e(s.unita[2].c, Vector2i(6, 2), "l'onda spinge da lontano")
	var pv: int = s.unita[2].pv
	var intero: int = s.unita[3].pv
	s.unita[0].c = Vector2i(3, 2)
	pv = s.unita[2].pv
	var ev := s.usa(s.unita[0], "onda", Vector2i(6, 2))
	e([ev.any(func(x: Dictionary) -> bool: return x.e == "danno" and x.n == Scontro.DANNO_SPINE), s.unita[3].pv < intero], [true, true], "chi finisce sul riccio si punge")
	s.t_marea = 500.0
	s.unita[0].t = 10.0
	s.unita[1].t = 90.0
	s.unita[0].fiato = 5
	s.usa(s.unita[0], "ritmo", Vector2i(1, 1))
	s.fine_turno(s.unita[0])
	e(s.corrente().i, 1, "chi riceve il ritmo agisce subito dopo")
	s = piatto([["nora", 1, 2], ["murena", 5, 2]])
	s._pianifica(s.unita[1])
	s.unita[1].t = 0.0
	s.passo_automatico()
	e(s.unita[0].c, Vector2i(3, 2), "la murena risucchia")
	s = piatto([["nora", 1, 2], ["murena", 2, 2], ["riccio", 7, 2]])
	s.unita[1].pv = 1
	s.usa(s.unita[0], "fiocina", Vector2i(2, 2))
	e(s.esito, "vinta", "restano solo i ricci: è finita")
	s = Scontro.crea("via2", 1, false, ["nora", "lina", "ulisse", "rocco"])
	e(s.unita[3].tipo, "iride", "chi non può mancare c'è")
	return true

func t_capitolo3() -> bool:
	var s := piatto([["cala", 1, 2], ["nora", 3, 1], ["sfilaccio", 4, 2]])
	var v: Dictionary = s.unita[2]
	s.usa(s.unita[0], "piede", Vector2i(4, 2))
	e([v.inchiodato, s.raggiungibili(v).size()], [true, 1], "inchiodato, non si sposta")
	s.unita[0].c = Vector2i(2, 2)
	s.unita[0].fiato = 5
	v.pv = 130
	var ev := s.usa(s.unita[0], "due_mani", Vector2i(4, 2))
	e(ev.any(func(x: Dictionary) -> bool: return x.e == "insieme"), true, "Nora vicina colpisce insieme")
	s.unita[1].c = Vector2i(0, 0)
	s.unita[0].fiato = 5
	v.pv = 130
	ev = s.usa(s.unita[0], "due_mani", Vector2i(4, 2))
	e(ev.any(func(x: Dictionary) -> bool: return x.e == "insieme"), false, "da lontano no")
	s = piatto([["cala", 1, 2], ["groviglio", 5, 1]])
	var chiuso: int = s.danno(s.unita[0], s.unita[1], 1.0, "punta")
	s.unita[1].aperto = true
	e(s.danno(s.unita[0], s.unita[1], 1.0, "punta") >= chiuso * 2 - 2, true, "a cuore aperto il colpo raddoppia")
	return true

func t_capitolo4() -> bool:
	var s := piatto([["nora", 1, 2], ["cala", 2, 2], ["ago", 5, 1]])
	var ev: Array[Dictionary] = []
	s._cuci(ev)
	e(s.legati, [0, 1], "l'Ago lega i due più vicini")
	var prima: int = s.unita[1].pv
	s._ferisci(s.unita[0], 20, ev)
	e(prima - s.unita[1].pv, 10, "chi è cucito sente metà del colpo")
	s.unita[1].c = Vector2i(5, 4)
	s._ferisci(s.unita[0], 20, ev)
	e([s.legati.is_empty(), prima - s.unita[1].pv], [true, 10], "lontani il filo si spezza")
	s = Scontro.crea("echi", 1, false, ["nora", "lina", "ulisse", "rocco"])
	e(s.nemici().map(func(u: Dictionary) -> String: return u.tipo), ["eco_nora", "eco_lina", "eco_ulisse", "eco_cala"], "le eco copiano la squadra")
	s = Scontro.crea("contabile")
	var z: Array = s.zona(s.nemici()[0])
	e(z.has(Vector2i(2, 2)) != z.has(Vector2i(3, 2)), true, "a scacchi: un passo di lato salva")
	return true

func t_capitolo5() -> bool:
	var s := piatto([["nora", 1, 2], ["cala", 2, 2], ["rocco", 6, 4], ["telaio", 5, 1]])
	var ev: Array[Dictionary] = []
	var di_nora: Array = s.unita[0].abilita
	var di_cala: Array = s.unita[1].abilita
	s._scambia(ev)
	e([s.unita[0].abilita, s.unita[1].abilita], [di_cala, di_nora], "i due più vicini si scambiano le mani")
	s._scambia(ev)
	e(s.unita[0].abilita, di_cala, "chi ha già le mani di un altro non le scambia di nuovo")
	s.fine_turno(s.unita[0])
	e([s.unita[0].abilita, s.unita[1].abilita], [di_nora, di_nora], "dopo un turno ognuno riprende le sue")
	s = campo(["00100000", "00000000", "00000000", "00000000", "00000000"], [["nora", 1, 0], ["lampada", 6, 1]])
	e([s.in_ombra(Vector2i(1, 0), Vector2i(6, 1)), s.in_ombra(Vector2i(3, 0), Vector2i(6, 1)), s.in_ombra(Vector2i(1, 1), Vector2i(6, 1))], [true, false, false], "un gradino fa ombra solo dietro di sé")
	s = Scontro.crea("telaio")
	var t: Dictionary = s.nemici()[0]
	s._ferisci(t, 99999, ev)
	s._controlla(ev)
	e([t.pv, s.esito], [s.fermata(t), "vinta"], "il telaio si ferma, non si rompe")
	e(s.fermata(t) > 0, true, "al telaio resta un po' di vita")
	return true

## La strada di Iride: il buio, la mano a terra e il corno.
func t_iride() -> bool:
	var s := Scontro.crea("ir_buio1", 1, false, ["iride15", "tazio", "nerina", "ottavio"])
	var rana: Dictionary = s.unita.filter(func(u: Dictionary) -> bool: return u.tipo == "rana")[0]
	e(s.si_vede(rana), false, "da lontano, al buio, non si vede")
	s.unita[1].c = rana.c + Vector2i(-2, 0)
	e(s.si_vede(rana), true, "da due caselle sì")
	s.unita[1].c = Vector2i(0, 0)
	s.unita[2].c = Vector2i(2, 3)
	s.usa(s.unita[0], "ascolto", s.unita[0].c)
	e(s.si_vede(rana), true, "con la mano a terra si vede tutto")
	e([s.unita[0].riparo, s.unita[2].riparo, s.unita[1].riparo], [true, true, false], "ripara chi è entro due caselle")
	e(s.copia().si_vede(rana), true, "anche nell'anteprima")
	s.inizia_eroe(s.unita[0])
	e([s.si_vede(rana), s.unita[2].riparo], [false, false], "finisce al suo turno dopo")
	e(Scontro.crea("ir_canne1").si_vede(Scontro.crea("ir_canne1").nemici()[0]), true, "di giorno si vede sempre")
	var a := Scontro.crea("ir_testuggine", 1, false, ["iride15", "tazio", "nerina", "ottavio"])
	var t := a.nemici()[0]
	a._ferisci(t, 99999, [] as Array[Dictionary])
	e(t.pv, ceili(t.pvmax * 0.3), "la testuggine non si uccide")
	a._controlla([] as Array[Dictionary])
	e(a.esito, "vinta", "stanca è già abbastanza")
	return true

func t_partite() -> bool:
	var tre := ["nora", "lina", "ulisse"]
	var casi := [["campana", tre, 0, 3, false], ["campana", tre, 0, 0, false], ["campana", tre, 0, 3, true], ["secca1", tre, 1, 0, false], ["secca2", tre + ["rocco"], 2, 0, false]]
	for sq: Array in [tre + ["rocco"], ["nora", "lina", "rocco", "sandro"], ["nora", "ulisse", "rocco", "sandro"]]:
		casi.append_array([["esattori", sq, 3, 1, false], ["tecla", sq, 4, 1, false], ["tecla", sq, 4, 1, true]])
	for sq: Array in [["nora", "lina", "ulisse", "rocco"], ["nora", "sandro", "rocco", "iride"], ["nora", "lina", "ulisse", "iride"]]:
		casi.append_array([["via1", sq.filter(func(x: String) -> bool: return x != "iride"), 5, 2, false], ["via2", sq, 6, 2, false], ["ronda", sq, 7, 2, false], ["ronda_l", sq, 7, 2, false], ["faro", sq, 8, 2, false]])
	for sq: Array in [["nora", "lina", "ulisse", "rocco"], ["nora", "sandro", "rocco", "iride"], ["nora", "lina", "ulisse", "iride"]]:
		casi.append_array([["varco", sq, 9, 2, false], ["cantina", sq, 10, 2, false], ["provini", sq, 11, 2, false], ["undici", sq, 12, 2, false], ["ponte_letta", sq, 13, 2, false], ["ponte_bruciata", sq, 13, 2, false], ["ponte_firmata", sq, 13, 2, false]])
	for sq: Array in [["nora", "lina", "ulisse", "rocco"], ["nora", "sandro", "rocco", "iride"], ["nora", "lina", "ulisse", "iride"]]:
		casi.append_array([["contabile", sq, 15, 2, false], ["insonni", sq, 16, 2, false], ["echi", sq, 17, 2, false], ["ago", sq, 18, 2, false], ["ago_pieno", sq, 18, 2, false]])
	for sq: Array in [["nora", "lina", "ulisse", "rocco"], ["nora", "sandro", "rocco", "iride"], ["nora", "lina", "ulisse", "iride"]]:
		casi.append_array([["punti", sq, 20, 2, false], ["rocchetti", sq, 21, 2, false], ["lampada", sq, 22, 2, false], ["lampada_dura", sq, 22, 2, false], ["telaio", sq, 23, 2, false]])
	var ir := ["iride15", "tazio", "nerina", "ottavio"]
	casi.append_array([["ir_ancore1", ir.slice(0, 3), 3, 1, false], ["ir_ancore1", ir.slice(0, 3), 3, 0, true], ["ir_canne1", ir, 4, 1, false], ["ir_oche1", ir, 5, 1, false], ["ir_oche1", ir, 5, 0, true], ["ir_buio1", ir, 5, 2, false], ["ir_corsa1", ir, 6, 1, false], ["ir_testuggine", ir, 7, 2, false], ["ir_testuggine", ir, 7, 0, true]])
	var solo: PackedStringArray = OS.get_cmdline_user_args()
	for k: Array in casi:
		if not solo.is_empty() and not k[0].begins_with(solo[0]):
			continue
		var lv: int = k[2]
		var s := Scontro.crea(k[0], k[3], k[4], k[1], func(_id: String) -> Dictionary: return {"pv": 1.0 + 0.08 * lv, "att": 1.0 + 0.06 * lv, "dif": 1.0 + 0.05 * lv, "vel": 0.0, "mov": 0, "fiato": 0, "tipo": ""})
		var giri := 0
		var usate := {}
		while s.esito == "" and giri < 300:
			giri += 1
			var u := s.corrente()
			if u.lato != "eroi":
				s.passo_automatico()
				continue
			s.inizia_eroe(u)
			if u.pv > 0 and s.esito == "":
				var m := Pilota.scegli(s, u)
				s.muovi(u, m.c)
				if m.ab != "":
					usate[m.ab] = usate.get(m.ab, 0) + 1
					s.usa(u, m.ab, m.b)
			s.fine_turno(u)
		print("  %s: %s in %d turni, vita %s, abilità %s" % [k[0], s.esito, s.turno, s.unita.map(func(x: Dictionary) -> int: return x.pv), usate])
		e(s.esito != "", true, "la battaglia finisce")
		e(s.esito, "vinta", "vincibile: %s con %s" % [k[0], k[1]])
	return true
