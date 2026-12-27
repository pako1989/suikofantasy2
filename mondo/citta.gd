class_name Citta
extends RefCounted
## Pezzi per le città all'asciutto: case a graticcio con i tetti di tegole, torre campanaria, fontana, alberi, prato, banchi.

const TRAVE := Color("6e4632")
const TETTI := [Color("6f4f9a"), Color("4d6fa8"), Color("b8584a"), Color("4f8a86"), Color("8a5a86")]
const MURI := [Color("f2e6cc"), Color("f0d8b8"), Color("e6e2d8"), Color("f4dcc0"), Color("dfe4d0")]
const FIORI := [Color("e8544c"), Color("f6c84e"), Color("f8f0e4"), Color("e88ab0"), Color("8a7ad8")]
const FOGLIA := Color("5f9a4c")

static func T(p: Vector3, r := Vector3.ZERO) -> Transform3D:
	return Costruttore.xf(p, r)

static func _prisma(c: Costruttore, d: Vector3, m: String, col: Color, t: Transform3D) -> void:
	var p := PrismMesh.new()
	p.size = d
	c.forma(p.get_mesh_arrays(), m, col, t)

## Una falda di tegole che scende verso +z: o porta al colmo, l è la larghezza, s la lunghezza della falda, a la pendenza.
static func falda(c: Costruttore, o: Transform3D, l: float, s: float, a: float, col: Color, seme := 0, fitta := true) -> void:
	var g := RandomNumberGenerator.new()
	g.seed = seme * 31 + 7
	var q := o * T(Vector3.ZERO, Vector3(a, 0, 0))
	c.scatola(Vector3(l, 0.12, s), "legno", TRAVE.darkened(0.2), q * T(Vector3(0, -0.06, s * 0.5)))
	var file := int(s / (0.42 if fitta else 0.8))
	var n := int(l / (0.46 if fitta else 1.2))
	var passo := l / n
	for i in file:
		for k in n + (i % 2):
			var x := -l * 0.5 + (k + (0.0 if i % 2 else 0.5)) * passo
			var mezza := passo * (0.5 if i % 2 and (k == 0 or k == n) else 1.0)
			if i % 2 and k == 0:
				x += passo * 0.25
			elif i % 2 and k == n:
				x -= passo * 0.25
			var t := col.lerp(Color("2a2440"), g.randf() * 0.24).lightened(g.randf() * 0.1 + 0.05 * (i % 2))
			c.scatola(Vector3(mezza * 0.94, 0.07, s / file * 1.16), "intonaco", t, q * T(Vector3(x, 0.05, (i + 0.55) * s / file), Vector3(0.09, 0, 0)))

## Finestra con i vetri a croce, le persiane e, se serve, la cassetta dei fiori.
static func finestra(c: Costruttore, o: Transform3D, w: float, h: float, accesa: bool, fiori: bool, persiana: Variant = null, seme := 0, spento := Color("7fa4bc")) -> void:
	c.scatola(Vector3(w + 0.2, h + 0.2, 0.1), "legno", TRAVE, o)
	c.scatola(Vector3(w, h, 0.1), "vetro" if accesa else "metallo", Color("ffd98e") if accesa else spento, o * T(Vector3(0, 0, 0.03)))
	c.scatola(Vector3(0.06, h, 0.1), "legno", TRAVE, o * T(Vector3(0, 0, 0.055)))
	c.scatola(Vector3(w, 0.06, 0.1), "legno", TRAVE, o * T(Vector3(0, h * 0.1, 0.055)))
	if persiana is Color:
		for s: float in [-1.0, 1.0]:
			c.scatola(Vector3(w * 0.42, h + 0.12, 0.06), "assi", persiana, o * T(Vector3(s * (w * 0.76 + 0.08), 0, 0.03)))
	if fiori:
		var b := o * T(Vector3(0, -h * 0.5 - 0.12, 0.17))
		c.scatola(Vector3(w + 0.34, 0.2, 0.28), "legno", Color("9a6240"), b)
		var n := int((w + 0.3) / 0.16)
		for k in n:
			var x := -(w + 0.2) * 0.5 + k * (w + 0.2) / (n - 1)
			c.sfera(0.1, "tela", FOGLIA.darkened(0.1 * (k % 2)), b * T(Vector3(x, 0.12, 0.02)), 6)
			if k % 2 == 0:
				c.sfera(0.085, "tela", FIORI[(k / 2 + seme) % 5], b * T(Vector3(x, 0.21, 0.07)), 6)

static func porta(c: Costruttore, o: Transform3D, col: Color, gradino := true) -> void:
	c.scatola(Vector3(1.3, 2.05, 0.16), "legno", TRAVE, o * T(Vector3(0, 1.02, 0)))
	for k in 3:
		c.scatola(Vector3(0.32, 1.86, 0.14), "assi", col.darkened(0.08 * (k % 2)), o * T(Vector3(-0.34 + k * 0.34, 0.95, 0.05)))
	for y: float in [0.5, 1.5]:
		c.scatola(Vector3(1.0, 0.09, 0.04), "metallo", Arredi.FERRO, o * T(Vector3(0, y, 0.14)))
	c.sfera(0.06, "metallo", Color("e6bd62"), o * T(Vector3(0.36, 0.95, 0.17)), 6)
	if gradino:
		c.scatola(Vector3(1.7, 0.16, 0.7), "pietra", Color("cfc8c4"), o * T(Vector3(0, 0.06, 0.35)))

## Casa a graticcio. p è il centro della base; piani conta quello a terra. o: fronte (timpano verso di noi), porta (false o x), accese, spento (vetro buio), terra (finestre al pianterreno), tetto, muro, ry, scala, sfondo (non ferma chi cammina).
static func palazzo(c: Costruttore, p: Vector3, w: float, d: float, piani: int, seme: int, o := {}) -> void:
	var tetto: Color = o.get("tetto", TETTI[seme % 5])
	var muro: Color = o.get("muro", MURI[(seme * 3 + 1) % 5])
	var accese: int = o.get("accese", 2)      # una finestra ogni quante è accesa; 0 nessuna
	var buia := accese < 1
	var luce := func(k: int) -> bool: return not buia and k % accese == 0
	var spento: Color = o.get("spento", Color("7fa4bc"))
	var b := T(p, Vector3(0, o.get("ry", 0.0), 0)).scaled_local(Vector3.ONE * float(o.get("scala", 1.0)))
	var h0 := 2.35
	c.scatola(Vector3(w, h0, d), "pietra", Color("c2b8b4").lerp(muro, 0.3), b * T(Vector3(0, h0 * 0.5, 0)))
	c.scatola(Vector3(w + 0.16, 0.5, d + 0.16), "pietra", Color("8f8894"), b * T(Vector3(0, 0.22, 0)))
	var px: Variant = o.get("porta", 0.0)
	var n := maxi(2, int(w / 1.75))
	var pw := w / n
	for k in n:
		var x := -w * 0.5 + (k + 0.5) * pw
		if px is float and absf(x - px) < 1.25:
			continue
		if o.get("cieca", false) or not o.get("terra", true):
			continue
		finestra(c, b * T(Vector3(x, 1.38, d * 0.5 + 0.04)), 0.78, 0.86, luce.call(k + seme), true, null, seme + k, spento)
	if px is float:
		porta(c, b * T(Vector3(px, 0, d * 0.5 + 0.02)), o.get("anta", tetto.lerp(Color("8a4a30"), 0.5)))
	var y := h0
	for i in piani - 1:
		var sporge := 0.22 * (i + 1)
		var hh := 1.95
		var f := d * 0.5 + sporge
		c.scatola(Vector3(w + sporge * 1.2, hh, d + sporge * 2.0), "intonaco", muro, b * T(Vector3(0, y + hh * 0.5, 0)))
		for q: float in [0.1, hh - 0.09]:
			c.scatola(Vector3(w + sporge * 1.2 + 0.1, 0.2, 0.14), "legno", TRAVE, b * T(Vector3(0, y + q, f + 0.02)))
		for k in int(w / 0.8):   # le teste dei travetti
			c.scatola(Vector3(0.16, 0.16, 0.24), "legno", TRAVE.darkened(0.15), b * T(Vector3(-w * 0.5 + 0.4 + k * 0.8, y - 0.06, f - 0.02)))
		for k in n + 1:
			var x := -w * 0.5 + k * pw
			c.scatola(Vector3(0.17, hh, 0.12), "legno", TRAVE, b * T(Vector3(clampf(x, -w * 0.5 - sporge * 0.4, w * 0.5 + sporge * 0.4), y + hh * 0.5, f + 0.02)))
			if k < n:
				var cx := x + pw * 0.5
				if (k + i + seme) % 3 != 2:
					finestra(c, b * T(Vector3(cx, y + hh * 0.54, f + 0.04)), 0.7, 0.92, luce.call(k + i * 2 + seme), (k + seme) % 2 == 0, tetto.lerp(Color("5a8a80"), 0.4) if seme % 2 else null, seme + k + i, spento)
				else:
					var l := Vector2(pw - 0.1, hh - 0.3).length()
					for s: float in [-1.0, 1.0]:
						c.scatola(Vector3(0.13, l, 0.09), "legno", TRAVE, b * T(Vector3(cx, y + hh * 0.5, f + 0.01), Vector3(0, 0, s * atan2(pw - 0.1, hh - 0.3))))
		y += hh
	var sp := 0.22 * (piani - 1)
	var W := w + sp * 1.2
	var D := d + sp * 2.0
	if o.get("fronte", false):   # il timpano guarda la piazza
		var alto := W * 0.62
		_prisma(c, Vector3(W, alto, D), "intonaco", muro, b * T(Vector3(0, y + alto * 0.5, 0)))
		c.scatola(Vector3(W, 0.2, 0.14), "legno", TRAVE, b * T(Vector3(0, y + 0.06, D * 0.5 + 0.02)))
		c.scatola(Vector3(0.18, alto * 0.94, 0.1), "legno", TRAVE, b * T(Vector3(0, y + alto * 0.47, D * 0.5 + 0.02)))
		c.scatola(Vector3(W * 0.5, 0.15, 0.1), "legno", TRAVE, b * T(Vector3(0, y + alto * 0.5, D * 0.5 + 0.02)))
		finestra(c, b * T(Vector3(0, y + alto * 0.29, D * 0.5 + 0.06)), 0.62, 0.7, not buia, false, null, 0, spento)
		var s := Vector2(W * 0.5, alto).length() + 0.5
		for q: float in [-1.0, 1.0]:
			falda(c, b * T(Vector3(0, y + alto + 0.1, 0.1), Vector3(0, q * PI / 2, 0)), D + 0.7, s, atan2(alto, W * 0.5), tetto, seme + int(q), not o.get("cieca", false))
			c.scatola(Vector3(s, 0.26, 0.12), "legno", TRAVE.lightened(0.1), b * T(Vector3(q * W * 0.27, y + alto * 0.48, D * 0.5 + 0.42), Vector3(0, 0, -q * atan2(alto, W * 0.5))))
		c.cilindro(0.13, 0.13, D + 0.8, "scafo", tetto.darkened(0.25), b * T(Vector3(0, y + alto + 0.14, 0.1), Vector3(PI / 2, 0, 0)), 8)
	else:
		var alto := D * 0.66
		var a := atan2(alto, D * 0.5)
		var s := Vector2(D * 0.5, alto).length() + 0.5
		_prisma(c, Vector3(D, alto, W), "intonaco", muro, b * T(Vector3(0, y + alto * 0.5, 0), Vector3(0, PI / 2, 0)))
		falda(c, b * T(Vector3(0, y + alto + 0.08, 0)), W + 0.8, s, a, tetto, seme, not o.get("cieca", false))
		c.scatola(Vector3(W + 0.8, 0.14, s), "intonaco", tetto.darkened(0.2), b * T(Vector3(0, y + alto + 0.08, 0), Vector3(0, PI, 0)) * T(Vector3.ZERO, Vector3(a, 0, 0)) * T(Vector3(0, 0, s * 0.5)))
		c.cilindro(0.14, 0.14, W + 0.9, "scafo", tetto.darkened(0.25), b * T(Vector3(0, y + alto + 0.14, 0), Vector3(0, 0, PI / 2)), 8)
		if o.get("abbaino", seme % 2 == 0):   # l'abbaino in mezzo alla falda
			var q := b * T(Vector3(W * (0.2 if seme % 4 else -0.2), y + alto * 0.42, D * 0.32))
			c.scatola(Vector3(1.1, 1.0, 1.2), "intonaco", muro, q)
			finestra(c, q * T(Vector3(0, 0, 0.6)), 0.56, 0.6, not buia, false, null, 0, spento)
			_prisma(c, Vector3(1.5, 0.7, 1.6), "intonaco", tetto.darkened(0.12), q * T(Vector3(0, 0.82, 0.1)))
		var f := b * T(Vector3(-W * 0.28, y + alto * 0.98, -0.2))
		c.scatola(Vector3(0.56, 1.3, 0.56), "pietra", Color("a08a88"), f)
		c.scatola(Vector3(0.72, 0.14, 0.72), "pietra", Color("7a6a70"), f * T(Vector3(0, 0.66, 0)))
	if not o.get("sfondo", false):
		c.blocca(Vector2(p.x, p.z), Vector2(w * 0.5 + 0.1, d * 0.5 + 0.2))

## Torre campanaria: pietra chiara, orologio, loggia aperta in cima e cuspide di tegole. Restituisce la quota della campana.
static func campanile(c: Costruttore, p: Vector3, w: float, h: float, tetto: Color) -> float:
	var b := T(p)
	c.scatola(Vector3(w, h, w), "pietra", Color("d8ccc0"), b * T(Vector3(0, h * 0.5, 0)))
	c.scatola(Vector3(w + 0.4, 0.8, w + 0.4), "pietra", Color("958c96"), b * T(Vector3(0, 0.35, 0)))
	for s: float in [-1.0, 1.0]:   # i cantonali
		for i in int(h / 0.55):
			c.scatola(Vector3(0.62 if i % 2 else 0.42, 0.46, 0.2), "pietra", Color("b8a8a8").lightened(0.06 * (i % 3)), b * T(Vector3(s * (w * 0.5 - 0.16), 0.9 + i * 0.55, w * 0.5)))
	for y: float in [h * 0.5, h]:
		c.scatola(Vector3(w + 0.5, 0.26, w + 0.5), "pietra", Color("a89ca0"), b * T(Vector3(0, y, 0)))
	var f := w * 0.5
	var o := b * T(Vector3(0, h * 0.72, f + 0.03), Vector3(PI / 2, 0, 0))   # l'orologio
	c.cilindro(w * 0.36, w * 0.36, 0.12, "metallo", Color("c89a4a"), o, 24)
	c.cilindro(w * 0.31, w * 0.31, 0.16, "intonaco", Color("f8f0dc"), o, 24)
	for i in 12:
		var a := i * TAU / 12.0
		c.scatola(Vector3(0.06, 0.18, 0.08), "metallo", Color("4a3a5a"), b * T(Vector3(sin(a) * w * 0.255, h * 0.72 + cos(a) * w * 0.255, f + 0.1), Vector3(0, 0, -a)))
	c.scatola(Vector3(0.06, w * 0.24, 0.05), "metallo", Color("4a3a5a"), b * T(Vector3(0, h * 0.72 + w * 0.11, f + 0.14)))
	for y: float in [h * 0.3]:
		c.scatola(Vector3(0.5, 1.1, 0.1), "metallo", Color("4a4460"), b * T(Vector3(0, y + 0.6, f + 0.02)))
	porta(c, b * T(Vector3(0, 0, f + 0.02)), Color("7a4a34"))
	for s: float in [-1.0, 1.0]:   # la loggia
		for q: float in [-1.0, 1.0]:
			c.scatola(Vector3(0.44, 2.2, 0.44), "pietra", Color("d8ccc0"), b * T(Vector3(s * (f - 0.22), h + 1.1, q * (f - 0.22))))
	c.scatola(Vector3(w + 0.3, 0.3, w + 0.3), "pietra", Color("b8a8a8"), b * T(Vector3(0, h + 2.3, 0)))
	c.cilindro(0.07, 0.07, w - 0.5, "legno", TRAVE, b * T(Vector3(0, h + 2.02, 0), Vector3(0, 0, PI / 2)), 8)
	for i in 6:   # la cuspide, a giri di tegole
		var r := (w * 0.82) * (1.0 - i / 6.0)
		c.cilindro(r * 0.86, r, 0.62, "intonaco", tetto.lightened(0.07 * (i % 2)), b * T(Vector3(0, h + 2.7 + i * 0.56, 0), Vector3(0, PI / 4, 0)), 4)
	c.cilindro(0.02, 0.06, 1.2, "metallo", Color("e6bd62"), b * T(Vector3(0, h + 6.5, 0)), 6)
	c.scatola(Vector3(0.7, 0.3, 0.04), "metallo", Color("e6bd62"), b * T(Vector3(0.3, h + 6.8, 0)))
	c.blocca(Vector2(p.x, p.z), Vector2(f + 0.15, f + 0.25))
	return p.y + h + 1.9

## La lancetta delle ore, da girare con segna_ora(). p e w sono quelli del campanile.
static func lancetta(padre: Node3D, p: Vector3, w: float, h: float) -> Node3D:
	var n := Node3D.new()
	var c := Costruttore.new()
	c.scatola(Vector3(0.1, w * 0.18, 0.05), "metallo", Color("4a3a5a"), T(Vector3(0, w * 0.075, 0)))
	c.posa(n)
	padre.add_child(n)
	n.position = p + Vector3(0, h * 0.72, w * 0.5 + 0.16)
	return n

static func segna_ora(n: Node3D, ora: int) -> void:
	n.rotation.z = -ora * TAU / 12.0

## La campana, da appendere alla quota detta da campanile(): si può far oscillare.
static func campana(padre: Node3D, p: Vector3, k := 1.0) -> Node3D:
	var n := Node3D.new()
	var c := Costruttore.new()
	var col := Color("d8a24a")
	c.cilindro(0.3 * k, 0.42 * k, 0.5 * k, "metallo", col, T(Vector3(0, -0.4 * k, 0)), 16)
	c.sfera(0.3 * k, "metallo", col, T(Vector3(0, -0.18 * k, 0)), 14)
	c.cilindro(0.42 * k, 0.68 * k, 0.36 * k, "metallo", col.darkened(0.08), T(Vector3(0, -0.8 * k, 0)), 16)
	c.anello(0.56 * k, 0.72 * k, "metallo", col.lightened(0.15), T(Vector3(0, -0.96 * k, 0)))
	c.posa(n)
	padre.add_child(n)
	n.position = p
	return n

## Lampione spento: gabbia di vetro su un palo di ferro. Con lo specchio, dentro c'è una lastra che prende la luce degli altri.
static func lampione(c: Costruttore, p: Vector3, specchio := false, riflesso := false) -> void:
	var b := T(p)
	c.cilindro(0.16, 0.24, 0.3, "metallo", Arredi.FERRO, b * T(Vector3(0, 0.15, 0)), 8)
	c.cilindro(0.06, 0.09, 2.5, "metallo", Arredi.FERRO, b * T(Vector3(0, 1.4, 0)), 8)
	c.scatola(Vector3(0.7, 0.06, 0.06), "metallo", Arredi.FERRO, b * T(Vector3(0, 2.3, 0)))
	c.cilindro(0.3, 0.2, 0.1, "metallo", Arredi.FERRO, b * T(Vector3(0, 2.68, 0), Vector3(0, PI / 4, 0)), 4)
	c.cilindro(0.3, 0.19, 0.56, "lume" if riflesso else "vetro", Color("ffdf9a") if riflesso else Color("9fc4d4"), b * T(Vector3(0, 3.0, 0), Vector3(0, PI / 4, 0)), 4)
	for i in 4:
		var v := Vector3(0.21 if i % 2 else -0.21, 0, 0.21 if i > 1 else -0.21)
		c.tratto(b * (Vector3(0, 2.7, 0) + v * 0.66), b * (Vector3(0, 3.3, 0) + v), 0.025, 0.025, "metallo", Arredi.FERRO, 4)
	if specchio:
		c.scatola(Vector3(0.3, 0.46, 0.04), "metallo", Color("f4f0dc"), b * T(Vector3(0, 3.0, 0.2), Vector3(-0.12, 0.2, 0)))
	c.cilindro(0.02, 0.4, 0.3, "metallo", Color("4a5a7a"), b * T(Vector3(0, 3.44, 0), Vector3(0, PI / 4, 0)), 4)
	c.sfera(0.07, "metallo", Color("d8a24a"), b * T(Vector3(0, 3.64, 0)), 8)
	if riflesso:
		c.alone(p + Vector3(0, 3.0, 0.3), 1.7, Color(1.0, 0.82, 0.5, 0.55))
	c.blocca_tondo(Vector2(p.x, p.z), 0.2)

static func fontana(c: Costruttore, p: Vector3, r := 1.9) -> void:
	var b := T(p)
	c.cilindro(r + 0.35, r + 0.45, 0.18, "pietra", Color("a89ca4"), b * T(Vector3(0, 0.09, 0)), 24)
	for i in 14:   # il bordo, a conci
		var a := i * TAU / 14.0
		c.scatola(Vector3(r * 0.46, 0.55, 0.34), "pietra", Color("d2c8c4").darkened(0.07 * (i % 2)), b * T(Vector3(sin(a) * r, 0.42, cos(a) * r), Vector3(0, a, 0)))
	c.cilindro(r - 0.1, r - 0.1, 0.1, "vetro", Color("4fb0cc"), b * T(Vector3(0, 0.5, 0)), 24)
	for q: Array in [[0.5, 0.86, 0.1], [1.0, 0.62, 0.03]]:
		c.anello((r - 0.1) * q[1] * q[0], (r - 0.1) * q[1] * q[0] + 0.05, "lume", Color("bfeaf0"), b * T(Vector3(0, 0.55, 0)).scaled_local(Vector3(1, 0.2, 1)))
	c.cilindro(0.22, 0.34, 1.7, "pietra", Color("d2c8c4"), b * T(Vector3(0, 0.95, 0)), 10)
	c.cilindro(0.85, 0.3, 0.32, "pietra", Color("c4b8b8"), b * T(Vector3(0, 1.85, 0)), 18)
	c.cilindro(0.74, 0.74, 0.05, "vetro", Color("6cc4d8"), b * T(Vector3(0, 2.0, 0)), 18)
	c.sfera(0.26, "metallo", Color("d8a24a"), b * T(Vector3(0, 2.3, 0)), 10)
	for i in 6:   # i fili d'acqua
		var a := i * TAU / 6.0 + 0.3
		var prima := Vector3(sin(a) * 0.8, 1.98, cos(a) * 0.8)
		for k in 4:
			var t := (k + 1) / 4.0
			var q := Vector3(sin(a) * (0.8 + t * 0.4), 1.98 - t * t * 1.44, cos(a) * (0.8 + t * 0.4))
			c.tratto(b * prima, b * q, 0.035, 0.03, "lume", Color("c8f0f4"), 4)
			prima = q
	c.blocca_tondo(Vector2(p.x, p.z), r + 0.4)

## Un albero tondo: tronco e chioma a palle, con qualche fiore.
static func albero(c: Costruttore, p: Vector3, h: float, col := FOGLIA, seme := 0, fiore: Variant = null) -> void:
	var g := RandomNumberGenerator.new()
	g.seed = seme * 17 + 3
	c.tratto(p, p + Vector3(0.1, h * 0.55, 0), 0.24, 0.16, "legno", TRAVE.darkened(0.1), 8)
	var r := h * 0.27
	c.sfera(r * 1.05, "roccia", col.darkened(0.42), T(p + Vector3(0, h * 0.68, 0)), 10)
	for i in 34:   # ciuffi piccoli sparsi su una palla: più chiari in alto
		var y := 1.0 - 1.7 * i / 33.0
		var a := i * 2.4
		var v := Vector3(cos(a) * sqrt(1.0 - y * y), y, sin(a) * sqrt(1.0 - y * y))
		if v.z < -0.55:
			continue
		var q := p + Vector3(0, h * 0.68, 0) + v * r * g.randf_range(0.92, 1.18) * Vector3(1.12, 0.95, 1.0)
		c.roccia(q, r * g.randf_range(0.3, 0.42), col.darkened(clampf(0.26 - y * 0.26, 0.0, 0.4)).lerp(Color("f0e070"), clampf(y, 0.0, 1.0) * 0.3 * g.randf()), i + seme * 40, 0.85)
		if fiore is Color and i % 2:
			for k in 2:
				c.sfera(0.085, "tela", fiore.lerp(Color.WHITE, 0.5 * k), T(q + (v + Vector3(g.randf_range(-0.5, 0.5), 0.1, 0.5)).normalized() * r * 0.36), 5)
	c.blocca_tondo(Vector2(p.x, p.z), 0.4)

static func cipresso(c: Costruttore, p: Vector3, h: float, seme := 0) -> void:
	c.cilindro(0.1, 0.14, 0.7, "legno", TRAVE, T(p + Vector3(0, 0.3, 0)), 6)
	for i in 5:
		var t := i / 5.0
		c.sfera(h * 0.17 * (1.0 - t * 0.72), "tela", Color("3f7a50").darkened(0.08 * ((i + seme) % 3)), T(p + Vector3(0, 0.6 + h * (0.12 + t * 0.82), 0)).scaled_local(Vector3(0.8, 1.9, 0.8)), 9)

## Ciuffi d'erba e fiori di prato.
static func ciuffo(c: Costruttore, p: Vector3, seme: int, fiori := true) -> void:
	var g := RandomNumberGenerator.new()
	g.seed = seme
	for i in 5:
		var a := g.randf() * TAU
		c.tratto(p, p + Vector3(cos(a) * 0.16, g.randf_range(0.2, 0.42), sin(a) * 0.1), 0.05, 0.01, "tela", Color("6fae50").darkened(g.randf() * 0.25), 3)
	if fiori:
		for i in 2:
			c.sfera(0.075, "tela", FIORI[(seme + i) % 5], T(p + Vector3(g.randf_range(-0.2, 0.2), 0.36, g.randf_range(-0.1, 0.1))), 5)

## Banco del mercato con la tenda a strisce. merce: pesce, frutta, stoffe.
static func banco(c: Costruttore, p: Vector3, col: Color, merce: String, l := 2.7) -> void:
	var b := T(p)
	c.scatola(Vector3(l, 0.86, 0.95), "assi", Color("b07c4c"), b * T(Vector3(0, 0.43, 0)))
	c.scatola(Vector3(l + 0.2, 0.1, 1.15), "legno", TRAVE.lightened(0.1), b * T(Vector3(0, 0.9, 0)))
	for s: float in [-1.0, 1.0]:
		c.scatola(Vector3(0.11, 2.4, 0.11), "legno", TRAVE, b * T(Vector3(s * l * 0.48, 1.2, 0.52)))
		c.scatola(Vector3(0.11, 2.9, 0.11), "legno", TRAVE, b * T(Vector3(s * l * 0.48, 1.45, -0.5)))
	var n := int(l / 0.33)
	for i in n:
		var cc := col if i % 2 else Color("f8efdc")
		var x := -l * 0.5 + (i + 0.5) * l / n
		c.scatola(Vector3(l / n, 0.05, 1.7), "tela", cc, b * T(Vector3(x, 2.66, 0.12), Vector3(0.34, 0, 0)))
		c.scatola(Vector3(l / n, 0.24, 0.04), "tela", cc, b * T(Vector3(x, 2.26, 0.92)))
		c.cilindro(l / n * 0.5, l / n * 0.5, 0.04, "tela", cc, b * T(Vector3(x, 2.14, 0.92), Vector3(PI / 2, 0, 0)), 10)
	for i in 12:
		var q := b * T(Vector3(-l * 0.4 + (i % 6) * l * 0.16, 1.0, -0.22 + (i / 6) * 0.44))
		match merce:
			"pesce":
				c.sfera(0.17, "metallo", [Color("9ac0d0"), Color("e08a7a"), Color("b8c8d8")][i % 3], q.scaled_local(Vector3(1.3, 0.5, 0.6)), 8)
				c.scatola(Vector3(0.12, 0.03, 0.16), "metallo", Color("7a9ab0"), q * T(Vector3(0.24, 0, 0)))
			"stoffe":
				c.cilindro(0.12, 0.12, 0.8, "tela", FIORI[i % 5].lerp(TETTI[i % 5], 0.4), q * T(Vector3(0, 0.05 + 0.1 * (i / 6), 0), Vector3(PI / 2, 0, 0)), 8)
			_:
				for k in 3:
					c.sfera(0.12, "tela", [Color("e8544c"), Color("f0a040"), Color("8ab84a"), Color("f0d050")][i % 4], q * T(Vector3((k - 1) * 0.15, 0.06 + 0.08 * (k % 2), 0)), 7)
	c.blocca(Vector2(p.x, p.z), Vector2(l * 0.5 + 0.1, 0.62))

## Casa su palafitte: assito dipinto, tetto a due falde, veranda e scaletta. p è a livello della sabbia, su è l'altezza del piano.
static func palafitta(c: Costruttore, p: Vector3, l: float, su: float, col: Color, tetto: Color, seme := 0, scala := true) -> void:
	c.zona += 1
	var o := T(p)
	var d := 2.9
	for x: float in [-l * 0.5 + 0.2, 0.0, l * 0.5 - 0.2]:
		for z: float in [-d * 0.5, d * 0.5 + 1.2]:
			c.cilindro(0.12, 0.16, su + 0.9, "legno", TRAVE, o * T(Vector3(x, su * 0.5 - 0.45, z), Vector3(0.02 * sin(x * 3.0 + seme), 0, 0.03 * cos(x + z))), 7)
			c.cilindro(0.17, 0.19, 0.5, "roccia", Color("5f7a6a"), o * T(Vector3(x, 0.2, z)), 7)
	for s: float in [-1.0, 1.0]:
		c.tratto(o * Vector3(s * (l * 0.5 - 0.2), 0.2, d * 0.5 + 1.2), o * Vector3(0, su - 0.1, d * 0.5 + 1.2), 0.06, 0.06, "legno", TRAVE)
	var n := int((l + 0.8) / 0.44)
	for i in n:
		c.scatola(Vector3((l + 0.8) / n * 0.95, 0.12, d + 1.7), "assi", Color("b08a62").darkened(fposmod(i * 0.37, 0.18)), o * T(Vector3(-(l + 0.8) * 0.5 + (i + 0.5) * (l + 0.8) / n, su, 0.65)))
	var h := 1.95
	var m := int(l / 0.5)
	for i in m:   # assi verticali, ognuna un po' diversa
		c.scatola(Vector3(l / m * 0.97, h, d), "assi", col.darkened(fposmod(i * 0.29 + seme * 0.1, 0.14)), o * T(Vector3(-l * 0.5 + (i + 0.5) * l / m, su + h * 0.5, 0)))
	_prisma(c, Vector3(d, 1.15, l - 0.1), "assi", col.darkened(0.12), o * T(Vector3(0, su + h + 0.57, 0), Vector3(0, PI / 2, 0)))
	for s: float in [0.0, PI]:
		falda(c, o * T(Vector3(0, su + h + 1.2, 0), Vector3(0, s, 0)), l + 0.6, 2.15, 0.66, tetto, seme, false)
	c.scatola(Vector3(l + 0.7, 0.16, 0.2), "legno", TRAVE, o * T(Vector3(0, su + h + 1.24, 0)))
	var f := d * 0.5
	porta(c, o * T(Vector3(-l * 0.22, su + 0.04, f)) * Transform3D(Basis.from_scale(Vector3(0.82, 0.86, 1)), Vector3.ZERO), tetto.darkened(0.15), false)
	finestra(c, o * T(Vector3(l * 0.22, su + 1.1, f + 0.03)), 0.8, 0.8, true, true, tetto, seme)
	c.luce(o * Vector3(l * 0.1, su + 1.4, f + 1.0), Color("ffcf90"), 0.8, 3.5)
	# ringhiera della veranda, con un varco per la scaletta
	for i in 7:
		var x := -l * 0.5 - 0.2 + i * (l + 0.4) / 6.0
		if scala and i == 1:
			continue
		c.scatola(Vector3(0.08, 0.7, 0.08), "legno", TRAVE.lightened(0.15), o * T(Vector3(x, su + 0.38, f + 1.35)))
	c.scatola(Vector3((l + 0.4) * 0.8, 0.08, 0.1), "legno", TRAVE.lightened(0.15), o * T(Vector3(l * 0.12, su + 0.74, f + 1.35)))
	if scala:
		var x := -l * 0.5 - 0.2 + (l + 0.4) / 6.0
		for s: float in [-0.3, 0.3]:
			c.tratto(o * Vector3(x + s, su, f + 1.45), o * Vector3(x + s, 0.0, f + 2.5), 0.06, 0.06, "legno", TRAVE)
		for i in 6:
			var k := (i + 0.5) / 6.0
			c.scatola(Vector3(0.62, 0.07, 0.24), "legno", Color("b08a62"), o * T(Vector3(x, su * (1.0 - k), f + 1.45 + 1.05 * k)))

## Mulino a vento bianco, con la porta blu. Le pale sono un nodo a parte: girano da chi le tiene.
static func mulino(c: Costruttore, padre: Node3D, p: Vector3, h := 6.2) -> Node3D:
	c.zona += 1
	var o := T(p)
	c.cilindro(1.95, 2.15, 0.5, "pietra", Color("a8a4a0"), o * T(Vector3(0, 0.2, 0)), 16)
	c.cilindro(1.35, 1.9, h, "intonaco", Color("f4ecdc"), o * T(Vector3(0, h * 0.5 + 0.3, 0)), 18)
	for y: float in [h * 0.42, h * 0.94]:
		c.cilindro(lerpf(1.94, 1.42, y / h), lerpf(1.98, 1.46, y / h), 0.22, "legno", TRAVE, o * T(Vector3(0, y + 0.3, 0)), 18)
	c.cilindro(0.12, 1.75, 1.7, "scafo", Color("4a7f9c"), o * T(Vector3(0, h + 1.15, 0)), 16)
	porta(c, o * T(Vector3(0, 0.3, 1.78), Vector3(-0.08, 0, 0)), Color("4a7f9c"))
	finestra(c, o * T(Vector3(0, h * 0.62, 1.55), Vector3(-0.08, 0, 0)), 0.7, 0.8, true, true, Color("4a7f9c"), 2)
	c.cilindro(0.16, 0.16, 1.2, "legno", TRAVE, o * T(Vector3(0, h + 0.5, 1.5), Vector3(PI / 2, 0, 0)), 9)
	var pale := Node3D.new()
	pale.position = p + Vector3(0, h + 0.5, 2.1)
	var k := Costruttore.new()
	k.cilindro(0.28, 0.28, 0.24, "legno", Color("c8593f"), T(Vector3.ZERO, Vector3(PI / 2, 0, 0)), 10)
	for i in 4:
		var q := T(Vector3.ZERO, Vector3(0, 0, i * PI / 2 + 0.3))
		k.scatola(Vector3(0.12, 3.5, 0.1), "legno", TRAVE, q * T(Vector3(0, 1.75, 0)))
		for j in 7:
			k.scatola(Vector3(0.86, 0.05, 0.05), "legno", TRAVE, q * T(Vector3(0.42, 0.8 + j * 0.42, 0.02)))
		k.scatola(Vector3(0.78, 2.5, 0.03), "tela", Color("f6ead2") if i % 2 else Color("d8705a"), q * T(Vector3(0.44, 2.05, 0.0), Vector3(0, 0.12, 0)))
	k.posa(pale)
	padre.add_child(pale)
	return pale

## Quello che resta di una casa: facciata a gradoni con i buchi delle finestre, un fianco e le macerie. Sta sullo sfondo.
static func rudere(c: Costruttore, p: Vector3, w: float, h: float, col: Color, seme := 0) -> void:
	c.zona += 1
	var g := RandomNumberGenerator.new()
	g.seed = seme * 13 + 5
	var b := T(p, Vector3(0, g.randf_range(-0.12, 0.12), 0))
	var n := int(w / 0.8)
	var file := int(h / 0.52)
	for k in n:
		var alto := file - int(absf(k - n * 0.35) * 0.9) - g.randi_range(0, 2)
		for i in alto:
			if (k == 1 and i < 4) or (k == n - 2 and i in [2, 3]) or (k == 2 and i in [5, 6]):   # porta e finestre
				continue
			c.scatola(Vector3(w / n * 0.98, 0.5, 0.42), "pietra", col.darkened(g.randf() * 0.2), b * T(Vector3(-w * 0.5 + (k + 0.5) * w / n, 0.25 + i * 0.52, 0), Vector3(0, g.randf_range(-0.03, 0.03), 0)))
	for i in int(file * 0.6):   # il fianco
		for k in 3 - i / 3:
			c.scatola(Vector3(0.42, 0.5, 0.86), "pietra", col.darkened(0.12 + g.randf() * 0.16), b * T(Vector3(-w * 0.5 + 0.2, 0.25 + i * 0.52, -0.6 - k * 0.88)))
	c.scatola(Vector3(w / n + 0.3, 0.2, 0.52), "legno", TRAVE.darkened(0.2), b * T(Vector3(-w * 0.5 + 1.5 * w / n, 2.12, 0.02)))
	for i in 5:
		c.roccia(b * Vector3(g.randf_range(-w, w) * 0.5, 0.1, g.randf_range(0.6, 1.5)), g.randf_range(0.18, 0.4), col.darkened(0.15), seme + i, 0.8)

## Un muretto basso con i vasi, da mettere davanti o di lato.
static func muretto(c: Costruttore, a: Vector2, b: Vector2, y: float, vasi := true) -> void:
	var v := b - a
	var n := maxi(1, int(v.length() / 0.8))
	var ry := atan2(-v.y, v.x)
	for i in n:
		var q := a.lerp(b, (i + 0.5) / n)
		c.scatola(Vector3(v.length() / n * 0.98, 0.7, 0.4), "pietra", Color("cabeb8").darkened(0.08 * (i % 3)), T(Vector3(q.x, y + 0.35, q.y), Vector3(0, ry, 0)))
	c.scatola(Vector3(v.length() + 0.2, 0.14, 0.56), "pietra", Color("a89ca0"), T(Vector3((a.x + b.x) * 0.5, y + 0.76, (a.y + b.y) * 0.5), Vector3(0, ry, 0)))
	for i in (int(v.length() / 2.6) if vasi else 0):
		var q := a.lerp(b, (i + 0.5) / int(v.length() / 2.6))
		c.cilindro(0.24, 0.16, 0.34, "intonaco", Color("c8704a"), T(Vector3(q.x, y + 1.0, q.y)), 10)
		for k in 4:
			c.sfera(0.15, "tela", FOGLIA.darkened(0.1 * (k % 2)), T(Vector3(q.x + cos(k * 1.6) * 0.14, y + 1.24, q.y + sin(k * 1.6) * 0.1)), 6)
			c.sfera(0.08, "tela", FIORI[(i + k) % 5], T(Vector3(q.x + cos(k * 1.6 + 0.6) * 0.18, y + 1.36, q.y + 0.1 + sin(k * 1.6) * 0.08)), 5)
	c.blocca((a + b) * 0.5, Vector2(v.length() * 0.5, 0.25), -ry)

## Portico: pilastri e archi davanti a una casa, da x a x + l.
static func portico(c: Costruttore, p: Vector3, l: float, campate: int, tetto: Color) -> void:
	var w := l / campate
	for i in campate + 1:
		var q := p + Vector3(i * w, 0, 0)
		c.scatola(Vector3(0.5, 2.0, 0.5), "pietra", Color("d8ccc0"), T(q + Vector3(0, 1.0, 0)))
		c.scatola(Vector3(0.66, 0.2, 0.66), "pietra", Color("a89ca0"), T(q + Vector3(0, 2.05, 0)))
		c.blocca_tondo(Vector2(q.x, q.z), 0.32)
	for i in campate:
		for k in 8:   # i conci dell'arco
			var a := (k + 0.5) / 8.0 * PI
			var r := w * 0.5 - 0.2
			c.scatola(Vector3(0.3, r * PI / 8.0 * 1.12, 0.46), "pietra", Color("e0d4c8").darkened(0.07 * (k % 2)), T(p + Vector3((i + 0.5) * w - cos(a) * r, 2.1 + sin(a) * r * 0.62, 0), Vector3(0, 0, -(a - PI / 2) + PI / 2)))
	c.scatola(Vector3(l + 0.6, 0.34, 0.52), "intonaco", Color("f0e0c8"), T(p + Vector3(l * 0.5, 1.98 + w * 0.36, 0)))
	falda(c, T(p + Vector3(l * 0.5, 3.3 + w * 0.2, -1.5)), l + 0.9, 2.2, 0.45, tetto, 3)
