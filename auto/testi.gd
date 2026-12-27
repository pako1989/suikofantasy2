class_name Testi
extends RefCounted
## Legge i dialoghi: dialoghi.json (la prova) e i capitoli in testo semplice.
## # id            inizia una scena
## chi: battuta     (": testo" è narrazione; "chi(umore): battuta" cambia il ritratto, vedi Dialogo.UMORI)
## ?cond cond? …    la riga vale solo se i segni sono veri (! davanti nega)
## > voce | scena | cond   scelta; voci consecutive formano un solo gruppo
## @comando …       regia, vedi Luogo._regia
## // commento

const FILE := ["res://dati/prologo.txt", "res://dati/capitolo1.txt", "res://dati/chiocciola.txt", "res://dati/capitolo2.txt", "res://dati/posta.txt", "res://dati/isola.txt", "res://dati/capitolo3.txt", "res://dati/salita.txt", "res://dati/capitolo4.txt", "res://dati/capitolo5.txt", "res://dati/iride.txt"]
static var _tutti: Dictionary = {}

static func tutti() -> Dictionary:
	if _tutti.is_empty():
		_tutti = JSON.parse_string(FileAccess.get_file_as_string("res://dati/dialoghi.json"))
		for f: String in FILE:
			_tutti.merge(leggi(FileAccess.get_file_as_string(f)), true)
	return _tutti

static func leggi(testo: String) -> Dictionary:
	var r := {}
	var scena: Array = []
	for grezza in testo.split("\n"):
		var l := grezza.strip_edges()
		if l == "" or l.begins_with("//"):
			continue
		if l.begins_with("# "):
			scena = []
			r[l.substr(2)] = scena
			continue
		var x := {}
		if l.begins_with("?"):
			var fine := l.find("? ", 1)
			x.se = l.substr(1, fine - 1)
			l = l.substr(fine + 2)
		if l.begins_with(">"):
			var p := l.substr(1).split("|")
			var v := {"t": p[0].strip_edges(), "vai": p[1].strip_edges()}
			var cond: String = x.get("se", "")
			if p.size() > 2:
				cond += " " + p[2].strip_edges()
			if cond.strip_edges() != "":
				v.se = cond.strip_edges()
			if not scena.is_empty() and scena[-1].has("scelta"):
				scena[-1].scelta.append(v)
			else:
				scena.append({"scelta": [v]})
			continue
		if l.begins_with("@"):
			var p := l.substr(1).split(" ", true, 1)
			var resto := p[1].strip_edges() if p.size() > 1 else ""
			match p[0]:
				"segna": x.segna = resto
				"fatto": x.fatto = resto
				"brodi": x.brodi = int(resto)
				"fai": x.fai = resto
				"vai": x.vai = resto
				"debito":
					var q := resto.split("|", true, 1)
					x.id = q[0].strip_edges()
					x.debito = q[1].strip_edges()
				_: x.regia = [p[0], resto]
			scena.append(x)
			continue
		var i := l.find(":")
		x.c = l.substr(0, i).strip_edges()
		x.t = l.substr(i + 1).strip_edges()
		var u: int = x.c.find("(")
		if u > 0:
			x.u = x.c.substr(u + 1).trim_suffix(")")
			x.c = x.c.substr(0, u)
		scena.append(x)
	return r
