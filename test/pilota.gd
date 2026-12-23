class_name Pilota
extends RefCounted
## Giocatore automatico: guarda un turno avanti e sceglie la mossa migliore. Serve alle prove.

static func scegli(s: Scontro, u: Dictionary) -> Dictionary:
	var pericolo := {}
	for v in s.nemici():
		for c in s.zona(v):
			pericolo[c] = pericolo.get(c, 0.0) + v.att * v.intento.pot * 0.7
	var top := {"p": -1e9}
	for c: Vector2i in s.raggiungibili(u):
		var base: float = -pericolo.get(c, 0.0) - s.raggiungibili(u)[c] * 0.2 - (4.0 if s.allagata(c) else 0.0)
		var vicino := 99
		for v in s.nemici():
			vicino = mini(vicino, s.distanza(c, v))
		_prova(top, {"p": base - vicino * 1.5, "c": c, "ab": "", "b": c})
		for id: String in u.abilita:
			if not s.puo_usare(u, id):
				continue
			for b in s.bersagli(u, id, c):
				var k := s.copia()
				var w: Dictionary = k.unita[u.i]
				w.c = c
				if id == "brodo":
					var chi := k.chi_in(b)
					if chi.pv < chi.pvmax * 0.45:
						_prova(top, {"p": base + 45.0, "c": c, "ab": id, "b": b})
					continue
				if id == "cambio":
					var amico := k.chi_in(b)
					_prova(top, {"p": base + (pericolo.get(b, 0.0) - pericolo.get(c, 0.0)) * 0.5 - 2.0 + (4.0 if amico.pv < amico.pvmax * 0.4 else 0.0), "c": c, "ab": id, "b": b})
					continue
				if id == "ritmo":   # vale quanto manca al turno dell'amico
					var am := k.chi_in(b)
					_prova(top, {"p": base + clampf((am.t - u.t) * am.vel / 1000.0, 0.0, 1.0) * am.att * 0.9 - 4.0, "c": c, "ab": id, "b": b})
					continue
				if id == "clausola" or id == "rinvio":
					var n := 0
					var chi3 := k.chi_in(b)
					for q in s.zona(chi3):
						if not s.chi_in(q).is_empty() and s.chi_in(q).lato == "eroi":
							n += 1
					_prova(top, {"p": base + (6.0 + n * 9.0 if id == "clausola" else 8.0 + n * 6.0), "c": c, "ab": id, "b": b})
					continue
				if id == "luce":
					_prova(top, {"p": base + (14.0 if u.pv > u.pvmax * 0.5 else 0.0), "c": c, "ab": id, "b": b})
					continue
				if id == "gesso":
					var n := 0
					for q in s.croce(b):
						var chi2 := k.chi_in(q)
						if not chi2.is_empty() and chi2.lato == "eroi" and not s.gesso.has(q):
							n += 1
					_prova(top, {"p": base + n * 7.0, "c": c, "ab": id, "b": b})
					continue
				var p := 0.0
				for e in k.usa(w, id, b):
					if e.e == "danno":
						p += e.n * (1.0 if k.unita[e.u].lato == "nemici" else -1.6)
					elif e.e == "guardia":
						p += e.n * 6.0
					elif e.e == "rotta":
						p += 30.0
					elif e.e == "ko":
						p += 20.0
				_prova(top, {"p": base + p - int(s.ab(id, u).costo) * 3.0, "c": c, "ab": id, "b": b})
	return top

static func _prova(top: Dictionary, x: Dictionary) -> void:
	if x.p > top.p:
		top.merge(x, true)
