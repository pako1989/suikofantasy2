class_name Arredi
extends RefCounted
## Oggetti del mondo costruiti con il Costruttore.

const LEGNO := Color("a8794f")
const TRAVE := Color("6b4c3a")
const FERRO := Color("55515f")
const MURO := Color("e6dabf")
const PIETRA := Color("a3a4ad")
const LUME := Color("ffcf82")
const CORDA := Color("cdb588")
const ROSSO := Color("c25a44")
const BLU := Color("4a7f9c")
const VERDE := Color("66917a")
const OCRA := Color("c8964c")

static func T(p: Vector3, r := Vector3.ZERO) -> Transform3D:
	return Costruttore.xf(p, r)

static func casa(c: Costruttore, x: float, z: float, y: float, col: Color, l: float, w: float, h: float, muro: float, ry: float, porta := true, accesa := true) -> void:
	c.zona += 1
	var o := T(Vector3(x, y, z), Vector3(0, ry, 0))
	var a := l * 0.72
	var d := w * 0.74
	var f := d * 0.5
	var p := func(x1: float, y1: float, z1: float, r := Vector3.ZERO) -> Transform3D: return o * T(Vector3(x1, y1, z1), r)
	c.scatola(Vector3(a + 0.3, 0.7, d + 0.3), "pietra", PIETRA, p.call(0, 0.15, 0))
	c.scatola(Vector3(a, muro, d), "intonaco", MURO, p.call(0, 0.4 + muro * 0.5, 0))
	for s: float in [-1.0, 1.0]:
		for z1: float in [-f, f]:
			c.scatola(Vector3(0.2, muro, 0.2), "legno", TRAVE, p.call(s * a * 0.5, 0.4 + muro * 0.5, z1))
	for i in range(1, 5):
		c.scatola(Vector3(0.11, muro, 0.08), "legno", TRAVE, p.call(-a * 0.5 + a * i / 5.0, 0.4 + muro * 0.5, f + 0.02))
	c.scatola(Vector3(l * 0.86, 0.18, 0.2), "legno", TRAVE, p.call(0, muro + 0.36, f + 0.12))
	# travetti del tetto
	for i in 7:
		c.scatola(Vector3(0.12, 0.12, 0.5), "legno", TRAVE.darkened(0.15), p.call(-l * 0.36 + l * 0.12 * i, muro + 0.24, f + 0.2))
	c.scafo(l, w + 0.7, h, 1.0, col, p.call(0, muro + 0.32, 0))
	c.scatola(Vector3(l * 0.46, 0.24, 0.22), "legno", TRAVE, p.call(0, muro + 0.33 + h, 0))
	# fasce di metallo e corda sullo scafo
	c.scatola(Vector3(l * 0.98, 0.07, 0.07), "tela", CORDA, p.call(0, muro + 0.42, (w + 0.7) * 0.5))
	if porta:
		c.scatola(Vector3(1.1, 1.72, 0.12), "legno", TRAVE, p.call(0, 1.22, f + 0.04))
		c.scatola(Vector3(0.86, 1.55, 0.12), "assi", Color("96603a"), p.call(0, 1.16, f + 0.08))
		c.anello(0.12, 0.17, "metallo", Color("e6bd62"), p.call(0, 1.62, f + 0.15, Vector3(PI / 2, 0, 0)))
		c.sfera(0.05, "metallo", Color("e6bd62"), p.call(0.3, 1.1, f + 0.17), 6)
		c.scatola(Vector3(1.5, 0.22, 0.8), "pietra", PIETRA, p.call(0, 0.14, f + 0.5))
		c.scatola(Vector3(1.5, 0.08, 0.9), "tela", col.lightened(0.2), p.call(0, 2.2, f + 0.45, Vector3(0.3, 0, 0)))
	var vetro := Color("ffc56e") if accesa else Color("3a4560")
	for s: float in [-1.0, 1.0]:
		var x1 := s * a * 0.32
		c.scatola(Vector3(0.84, 0.88, 0.1), "legno", TRAVE, p.call(x1, 1.36, f + 0.04))
		c.scatola(Vector3(0.64, 0.68, 0.1), "vetro" if accesa else "tela", vetro, p.call(x1, 1.36, f + 0.07))
		c.scatola(Vector3(0.06, 0.68, 0.1), "legno", TRAVE, p.call(x1, 1.36, f + 0.1))
		c.scatola(Vector3(0.64, 0.06, 0.1), "legno", TRAVE, p.call(x1, 1.36, f + 0.1))
		c.scatola(Vector3(0.95, 0.2, 0.3), "legno", LEGNO, p.call(x1, 0.86, f + 0.18))
		for k in 5:
			c.sfera(0.09, "tela", [Color("e2604e"), Color("f2c452"), Color("6fa35c"), Color("f4ead6"), Color("6fa35c")][k], p.call(x1 - 0.34 + k * 0.17, 1.02, f + 0.22), 6)
		for q: float in [-1.0, 1.0]:
			c.scatola(Vector3(0.2, 0.84, 0.06), "assi", col.darkened(0.1), p.call(x1 + q * 0.54, 1.36, f + 0.07))
	# oblò
	for s: float in [-0.22, 0.22]:
		var k := 0.42
		var oz := (w + 0.7) * 0.5 * 0.955
		c.anello(0.22, 0.36, "metallo", Color("dcae55"), p.call(s * l, muro + 0.32 + h * k, oz, Vector3(PI / 2 - 0.32, 0, 0)))
		if accesa:
			c.alone(p.call(s * l, muro + 0.32 + h * k, oz + 0.15).origin, 1.7, Color(1.0, 0.68, 0.32, 0.35))
		c.cilindro(0.25, 0.25, 0.1, "vetro" if accesa else "tela", vetro, p.call(s * l, muro + 0.32 + h * k, oz, Vector3(PI / 2 - 0.32, 0, 0)), 14)
	c.cilindro(0.16, 0.2, 1.2, "metallo", FERRO, p.call(l * 0.22, muro + h + 0.6, -0.4), 8)
	c.cilindro(0.02, 0.32, 0.26, "metallo", FERRO, p.call(l * 0.22, muro + h + 1.3, -0.4), 8)
	if accesa:
		c.luce(p.call(0, 1.7, f + 1.3).origin, Color("ffb45e"), 1.6, 5.0)
	c.blocca(Vector2(x, z), Vector2(a * 0.5 + 0.2, f + 0.25), ry)

static func lampione(c: Costruttore, x: float, z: float, y: float, h := 2.5, forza := 2.4) -> void:
	c.cilindro(0.07, 0.11, h, "legno", TRAVE, T(Vector3(x, y + h * 0.5, z)), 7)
	c.scatola(Vector3(0.55, 0.08, 0.08), "legno", TRAVE, T(Vector3(x + 0.2, y + h - 0.05, z)))
	c.tratto(Vector3(x, y + h - 0.4, z), Vector3(x + 0.3, y + h - 0.08, z), 0.03, 0.03, "legno", TRAVE)
	lanterna(c, Vector3(x + 0.42, y + h - 0.4, z))
	c.luce(Vector3(x + 0.42, y + h - 0.45, z + 0.25), Color("ffb25a"), forza, 6.5)
	c.blocca_tondo(Vector2(x, z), 0.12)

static func lanterna(c: Costruttore, p: Vector3) -> void:
	c.alone(p + Vector3(0, 0, 0.1), 2.6)
	c.cilindro(0.12, 0.14, 0.3, "lume", LUME, T(p), 6)
	c.cilindro(0.03, 0.22, 0.18, "metallo", FERRO, T(p + Vector3(0, 0.24, 0)), 6)
	c.cilindro(0.17, 0.17, 0.05, "metallo", FERRO, T(p - Vector3(0, 0.17, 0)), 6)
	for i in 4:
		var a := i * PI / 2 + 0.4
		c.scatola(Vector3(0.025, 0.3, 0.025), "metallo", FERRO, T(p + Vector3(cos(a) * 0.15, 0, sin(a) * 0.15)))

static func festone(c: Costruttore, a: Vector3, b: Vector3, n: int, cala: float, lumi := true) -> void:
	var f := func(t: float) -> Vector3: return a.lerp(b, t) - Vector3(0, sin(PI * t) * cala, 0)
	for i in n:
		var p: Vector3 = f.call(float(i) / n)
		var q: Vector3 = f.call(float(i + 1) / n)
		c.tratto(p, q, 0.022, 0.022, "tela", CORDA, 4)
		if lumi and i % 2 == 1:
			c.sfera(0.12, "lume", LUME, T(q - Vector3(0, 0.17, 0)), 8)
			c.alone(q - Vector3(0, 0.17, -0.1), 1.1)
		elif i % 2 == 0 and i > 0:
			c.scatola(Vector3(0.28, 0.32, 0.02), "tela", [ROSSO, Color("f1e6cc"), BLU][i / 2 % 3], T((p + q) * 0.5 - Vector3(0, 0.18, 0), Vector3(0, atan2(-(b - a).z, (b - a).x), 0)))

static func barile(c: Costruttore, x: float, z: float, y: float) -> void:
	c.cilindro(0.3, 0.36, 0.4, "assi", LEGNO, T(Vector3(x, y + 0.62, z)), 12)
	c.cilindro(0.36, 0.3, 0.42, "assi", LEGNO, T(Vector3(x, y + 0.21, z)), 12)
	for h: float in [0.14, 0.42, 0.7]:
		c.cilindro(0.355, 0.355, 0.05, "metallo", FERRO, T(Vector3(x, y + h, z)), 12)
	c.blocca_tondo(Vector2(x, z), 0.36)

static func cassa(c: Costruttore, x: float, z: float, y: float, l := 0.8, ry := 0.0) -> void:
	c.scatola(Vector3(l, l * 0.85, l), "assi", LEGNO.lightened(0.08), T(Vector3(x, y + l * 0.42, z), Vector3(0, ry, 0)))
	for s: float in [-1.0, 1.0]:
		for q: float in [-1.0, 1.0]:
			c.scatola(Vector3(0.09, l * 0.9, 0.09), "legno", TRAVE, T(Vector3(x, y + l * 0.44, z), Vector3(0, ry, 0)) * T(Vector3(s * l * 0.48, 0, q * l * 0.48)))
	c.blocca(Vector2(x, z), Vector2(l, l) * 0.5, ry)

static func corallo(c: Costruttore, x: float, z: float, y: float, s: float, col: Color, seme := 1, luce := false) -> void:
	var g := RandomNumberGenerator.new()
	g.seed = seme * 71 + 5
	for i in 8:
		var a := g.randf() * TAU
		var t := 0.2 + g.randf() * 0.5
		var h := (0.6 + g.randf() * 1.0) * s
		var p := Vector3(x + cos(a) * 0.3 * s, y - 0.05, z + sin(a) * 0.25 * s)
		var q := p + Vector3(cos(a) * sin(t), cos(t), sin(a) * sin(t)) * h
		var cc := col.lightened(g.randf() * 0.2) if i % 3 else col.darkened(0.2)
		c.tratto(p, q, 0.12 * s, 0.06 * s, "roccia", cc, 6)
		c.sfera(0.12 * s, "biolume" if luce else "roccia", cc, T(q), 6)
		if i % 2:
			var m := p.lerp(q, 0.55)
			var r := m + Vector3(cos(a + 1.4) * 0.4, 0.5, sin(a + 1.4) * 0.4) * h * 0.6
			c.tratto(m, r, 0.07 * s, 0.04 * s, "roccia", cc, 5)
			c.sfera(0.08 * s, "biolume" if luce else "roccia", cc, T(r), 6)
	c.blocca_tondo(Vector2(x, z), 0.4 * s)

static func alga(c: Costruttore, x: float, z: float, y: float, h: float, col: Color, seme := 1) -> void:
	var g := RandomNumberGenerator.new()
	g.seed = seme
	for i in 5:
		var p := Vector3(x + g.randf_range(-0.25, 0.25), y, z + g.randf_range(-0.2, 0.2))
		var a := g.randf() * TAU
		for k in 4:
			var q := p + Vector3(cos(a) * 0.1 * k, h * 0.25, sin(a) * 0.08)
			c.scatola(Vector3(0.12 - k * 0.022, h * 0.27, 0.02), "tela", col.darkened(0.3 - k * 0.1), Transform3D(Basis(Quaternion(Vector3.UP, (q - p).normalized())) * Basis(Vector3.UP, a * 0.2), (p + q) * 0.5))
			p = q

static func bancarella(c: Costruttore, x: float, z: float, y: float) -> void:
	c.scatola(Vector3(2.5, 0.9, 0.9), "assi", LEGNO, T(Vector3(x, y + 0.45, z)))
	c.scatola(Vector3(2.7, 0.1, 1.1), "legno", TRAVE, T(Vector3(x, y + 0.93, z)))
	for s: float in [-1.0, 1.0]:
		c.scatola(Vector3(0.12, 2.5, 0.12), "legno", TRAVE, T(Vector3(x + s * 1.25, y + 1.25, z + 0.4)))
		c.scatola(Vector3(0.12, 2.8, 0.12), "legno", TRAVE, T(Vector3(x + s * 1.25, y + 1.4, z - 0.5)))
	for i in 8:
		var cc := Color("d5553f") if i % 2 == 0 else Color("f3e8d0")
		c.scatola(Vector3(0.36, 0.05, 1.7), "tela", cc, T(Vector3(x - 1.26 + i * 0.36, y + 2.55, z + 0.15), Vector3(0.3, 0, 0)))
		c.sfera(0.18, "tela", cc, T(Vector3(x - 1.26 + i * 0.36, y + 2.29, z + 0.97)), 8)
	for i in 14:
		var pane := Vector3(x - 1.05 + (i % 7) * 0.35, y + 1.05, z - 0.2 + (i / 7) * 0.4)
		c.forma(_uovo(), "sabbia", Color("cf8f46").lightened((i % 3) * 0.12), T(pane, Vector3(0, i * 0.7, 0)))
	lanterna(c, Vector3(x + 0.9, y + 2.0, z + 0.3))
	c.luce(Vector3(x, y + 2.0, z + 0.8), Color("ffbd6a"), 1.8, 5.0)
	c.blocca(Vector2(x, z), Vector2(1.4, 0.6))

static func _uovo() -> Array:
	var s := SphereMesh.new()
	s.radius = 0.15
	s.height = 0.22
	s.radial_segments = 8
	s.rings = 4
	return s.get_mesh_arrays()

static func barca(c: Costruttore, x: float, z: float, y: float, ry: float) -> void:
	var o := T(Vector3(x, y + 1.35, z), Vector3(0.14, ry, 0.08))
	c.scafo(6.2, 2.5, 1.35, -1.0, ROSSO, o)
	c.scatola(Vector3(4.6, 0.08, 1.7), "assi", LEGNO, o * T(Vector3(0, -0.4, 0)))
	for s: float in [-1.4, 0.2, 1.6]:
		c.scatola(Vector3(0.35, 0.1, 2.2 - absf(s) * 0.3), "legno", TRAVE, o * T(Vector3(s, 0.02, 0)))
	c.cilindro(0.08, 0.12, 5.0, "legno", TRAVE, o * T(Vector3(0.4, 1.9, 0)), 8)
	c.scatola(Vector3(2.8, 0.1, 0.1), "legno", TRAVE, o * T(Vector3(0.2, 3.6, 0)))
	c.scatola(Vector3(2.4, 1.9, 0.04), "tela", Color("f0e6d0"), o * T(Vector3(0.2, 2.6, 0.02)))
	c.scatola(Vector3(2.4, 0.35, 0.05), "tela", ROSSO, o * T(Vector3(0.2, 2.3, 0.02)))
	for s: float in [-1.4, 1.4]:
		c.tratto(Vector3(x + s, y, z + 1.6), Vector3(x + s, y + 1.2, z + 0.5), 0.07, 0.07, "legno", TRAVE)
	c.blocca(Vector2(x, z), Vector2(2.9, 1.1), ry)

## La barca di Beppe: piccola, dritta sui suoi puntelli, con troppe mani di vernice.
static func barchetta(c: Costruttore, p: Vector3, ry: float, puntelli := true) -> void:
	var o := T(p + Vector3(0, 1.25, 0), Vector3(0.05, ry, 0.03))
	c.scafo(4.6, 2.0, 1.1, -1.0, Color("5fb0a8"), o)
	c.scatola(Vector3(3.3, 0.07, 1.3), "assi", LEGNO, o * T(Vector3(0, -0.3, 0)))
	for s: float in [-0.9, 0.7]:
		c.scatola(Vector3(0.32, 0.09, 1.6), "legno", TRAVE, o * T(Vector3(s, 0.0, 0)))
	c.scatola(Vector3(1.9, 0.34, 0.05), "assi", Color("f4e6c8"), o * T(Vector3(0, -0.24, 0.99), Vector3(-0.16, 0, 0)))
	if not puntelli:
		return
	for s: float in [-1.1, 1.1]:
		for z: float in [-1.0, 1.0]:
			c.tratto(p + Vector3(s, 0, z * 1.35), p + Vector3(s, 0.95, z * 0.7), 0.06, 0.06, "legno", TRAVE)

static func nome_barca(padre: Node3D, p: Vector3, ry: float) -> Label3D:
	var l := Label3D.new()
	l.font_size = 46
	l.pixel_size = 0.006
	l.outline_size = 0
	l.modulate = Color("8a3a34")
	l.transform = T(p + Vector3(0, 1.25, 0), Vector3(0.05, ry, 0.03)) * T(Vector3(0, -0.24, 1.045), Vector3(-0.16, 0, 0))
	padre.add_child(l)
	return l

static func passerella(c: Costruttore, a: Vector2, b: Vector2, y: float, larga := 1.7) -> Dictionary:
	var d := b - a
	var n := int(d.length() / 0.62)
	var an := atan2(-d.y, d.x)
	for i in n + 1:
		var p := a.lerp(b, float(i) / n)
		c.scatola(Vector3(0.55, 0.1, larga), "legno", LEGNO.darkened(fposmod(i * 0.37, 0.18)), T(Vector3(p.x, y - 0.05, p.y), Vector3(0, an + (fposmod(i * 0.73, 1.0) - 0.5) * 0.06, 0)))
		if i % 3 == 0:
			for s: float in [-1.0, 1.0]:
				var q := p + d.normalized().orthogonal() * s * larga * 0.5
				c.cilindro(0.07, 0.08, 1.4, "legno", TRAVE, T(Vector3(q.x, y - 0.45, q.y)), 6)
	var r := Rect2(a, Vector2.ZERO).expand(b).grow_individual(0.3, 0.3, 0.3, 0.3)
	if absf(d.x) > absf(d.y):
		r = Rect2(minf(a.x, b.x) - 0.3, a.y - larga * 0.5, absf(d.x) + 0.6, larga)
	else:
		r = Rect2(a.x - larga * 0.5, minf(a.y, b.y) - 0.3, larga, absf(d.y) + 0.6)
	return {"r": r, "y": y}

static func faro(c: Costruttore, p: Vector3) -> void:
	c.zona += 1
	var g := RandomNumberGenerator.new()
	g.seed = 8
	for i in 14:
		c.roccia(p + Vector3(g.randf_range(-5, 5), g.randf_range(-1.0, 1.0), g.randf_range(-2, 3)), g.randf_range(1.8, 3.4), Color("8d8794"), i)
	c.cilindro(1.25, 2.0, 9.5, "pietra", Color("efe7d6"), T(p + Vector3(0, 6, 0)), 18)
	c.cilindro(1.63, 1.74, 1.5, "pietra", ROSSO, T(p + Vector3(0, 5, 0)), 18)
	c.cilindro(1.4, 1.5, 1.3, "pietra", ROSSO, T(p + Vector3(0, 8.3, 0)), 18)
	c.cilindro(1.85, 1.7, 0.3, "metallo", FERRO, T(p + Vector3(0, 10.8, 0)), 18)
	c.cilindro(0.95, 0.95, 1.5, "lume", LUME, T(p + Vector3(0, 11.7, 0)), 12)
	c.cilindro(0.1, 1.5, 1.2, "scafo", BLU, T(p + Vector3(0, 13, 0)), 14)
	c.alone(p + Vector3(0, 11.7, 1.5), 13.0, Color(1.0, 0.75, 0.4, 0.8))

static func fascio(padre: Node3D, p: Vector3) -> Node3D:
	var perno := Node3D.new()
	perno.position = p
	padre.add_child(perno)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.vertex_color_use_as_albedo = true
	m.disable_fog = true
	for s: float in [1.0, -1.0]:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for k in 10:   # coni uno dentro l'altro: il bordo sfuma
			var r := 0.5 * (k + 1)
			for i in 16:
				var a := i * TAU / 16
				var b := (i + 1) * TAU / 16
				st.set_color(Color(1, 0.82, 0.5, 0.022))
				st.add_vertex(Vector3.ZERO)
				st.set_color(Color(1, 0.7, 0.4, 0))
				st.add_vertex(Vector3(s * 60, sin(a) * r, cos(a) * r))
				st.add_vertex(Vector3(s * 60, sin(b) * r, cos(b) * r))
		var mi := MeshInstance3D.new()
		mi.mesh = st.commit()
		mi.material_override = m
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		perno.add_child(mi)
	return perno

static func polvere(padre: Node3D, area: Vector3, centro: Vector3, col: Color, n := 40, taglia := 0.05) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = n
	p.lifetime = 7.0
	p.preprocess = 7.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = area
	p.position = centro
	p.gravity = Vector3.ZERO
	p.direction = Vector3(1, 0.4, 0)
	p.spread = 60.0
	p.initial_velocity_min = 0.1
	p.initial_velocity_max = 0.35
	var q := QuadMesh.new()
	q.size = Vector2(taglia, taglia)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.vertex_color_use_as_albedo = true
	q.material = m
	p.mesh = q
	p.color = col
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.3, 0.7, 1.0])
	g.colors = PackedColorArray([Color(1, 1, 1, 0), Color.WHITE, Color.WHITE, Color(1, 1, 1, 0)])
	p.color_ramp = g
	padre.add_child(p)
	return p

## Palo della Compagnia sulla secca, con il lume spento.
static func palo_secca(c: Costruttore, x: float, z: float, y: float, seme := 0) -> void:
	var pende := Vector3(sin(seme * 1.7) * 0.07, 0, cos(seme * 2.3) * 0.08)
	var o := T(Vector3(x, y, z), pende)
	c.cilindro(0.1, 0.16, 4.2, "legno", TRAVE, o * T(Vector3(0, 1.9, 0)), 8)
	c.cilindro(0.17, 0.19, 0.7, "roccia", Color("5f7a6a"), o * T(Vector3(0, 0.3, 0)), 8)
	c.scatola(Vector3(0.9, 0.09, 0.09), "legno", TRAVE, o * T(Vector3(0.3, 3.75, 0)))
	c.cilindro(0.13, 0.15, 0.34, "tela", Color("39405a"), o * T(Vector3(0.65, 3.4, 0)), 6)
	c.cilindro(0.03, 0.24, 0.18, "metallo", FERRO, o * T(Vector3(0.65, 3.66, 0)), 6)
	c.scatola(Vector3(0.6, 0.36, 0.05), "assi", ROSSO, o * T(Vector3(0, 2.3, 0.13)))
	c.blocca_tondo(Vector2(x, z), 0.2)

static func carro(c: Costruttore, x: float, z: float, y: float, ry: float) -> void:
	var o := T(Vector3(x, y, z), Vector3(0, ry, 0))
	c.scatola(Vector3(3.0, 0.14, 1.5), "assi", LEGNO, o * T(Vector3(0, 0.75, 0)))
	for s: float in [-1.0, 1.0]:
		c.scatola(Vector3(3.0, 0.4, 0.08), "assi", ROSSO, o * T(Vector3(0, 1.0, s * 0.74)))
		c.tratto(o * Vector3(1.4, 0.7, s * 0.4), o * Vector3(3.0, 0.45, s * 0.4), 0.05, 0.05, "legno", TRAVE)
		for q: float in [-0.9, 0.9]:
			c.anello(0.42, 0.52, "legno", TRAVE, o * T(Vector3(q, 0.5, s * 0.88), Vector3(PI / 2, 0, 0)))
			for k in 3:
				c.scatola(Vector3(0.9, 0.06, 0.05), "legno", LEGNO, o * T(Vector3(q, 0.5, s * 0.88), Vector3(0, 0, k * PI / 3)))
	# letti, sedie, un baule: la roba di qualcuno
	c.scatola(Vector3(1.3, 0.5, 1.0), "tela", Color("e8dcc0"), o * T(Vector3(-0.6, 1.1, 0)))
	c.scatola(Vector3(1.3, 0.16, 1.02), "tela", BLU, o * T(Vector3(-0.6, 1.4, 0)))
	c.scatola(Vector3(0.8, 0.6, 0.8), "assi", Color("8f5f46"), o * T(Vector3(0.7, 1.12, 0)))
	sedia(c, o * T(Vector3(0.6, 1.42, 0), Vector3(0.3, 0.5, PI * 0.9)))
	c.blocca(Vector2(x, z), Vector2(1.6, 0.95), ry)

static func sedia(c: Costruttore, o: Transform3D) -> void:
	c.scatola(Vector3(0.5, 0.08, 0.5), "legno", LEGNO, o * T(Vector3(0, 0.5, 0)))
	c.scatola(Vector3(0.5, 0.55, 0.06), "legno", TRAVE, o * T(Vector3(0, 0.85, -0.22)))
	for a: float in [-0.2, 0.2]:
		for b: float in [-0.2, 0.2]:
			c.scatola(Vector3(0.06, 0.5, 0.06), "legno", TRAVE, o * T(Vector3(a, 0.25, b)))

## Ceralacca della Compagnia, appesa a una porta.
static func sigillo(c: Costruttore, p: Vector3, ry := 0.0) -> void:
	var o := T(p, Vector3(0, ry, 0))
	c.scatola(Vector3(0.6, 0.78, 0.03), "tela", Color("f4ead2"), o)
	c.scatola(Vector3(1.3, 0.12, 0.04), "tela", Color("c23a3a"), o * T(Vector3(0, 0.05, -0.02), Vector3(0, 0, 0.5)))
	c.scatola(Vector3(1.3, 0.12, 0.04), "tela", Color("c23a3a"), o * T(Vector3(0, 0.05, -0.02), Vector3(0, 0, -0.5)))
	c.cilindro(0.16, 0.16, 0.06, "biolume", Color("c8302c"), o * T(Vector3(0, -0.2, 0.04), Vector3(PI / 2, 0, 0)), 12)

## Casa-torre di Lanterna Prima: pietra chiara, tetto a cono o a terrazza, finestre sempre accese.
static func torre(c: Costruttore, p: Vector3, w: float, h: float, col: Color, ry := 0.0, seme := 0, davanti := true, accesa := true) -> void:
	var k := clampf(w / 4.2, 0.55, 1.2)
	Citta.palazzo(c, p, w / k, w * 0.85 / k, clampi(roundi((h / k - 2.35) / 1.95) + 1, 2, 4), seme, {
		"ry": ry, "scala": k, "sfondo": true, "muro": col, "tetto": [ROSSO, BLU, VERDE, OCRA][seme % 4], "porta": 0.0 if davanti else false,
		"cieca": not davanti, "fronte": seme % 3 == 1, "accese": 1 if accesa else 0, "spento": Color("2a3454")})

## Lampione di città: colonna di ferro e globo.
static func globo(c: Costruttore, x: float, z: float, y: float, luce := true) -> void:
	c.cilindro(0.06, 0.1, 2.7, "metallo", FERRO, T(Vector3(x, y + 1.35, z)), 8)
	c.cilindro(0.18, 0.24, 0.2, "metallo", FERRO, T(Vector3(x, y + 0.1, z)), 8)
	c.sfera(0.25, "lume", Color("fff0c8"), T(Vector3(x, y + 2.9, z)), 10)
	c.alone(Vector3(x, y + 2.9, z + 0.2), 3.0, Color(1, 0.86, 0.6, 0.5))
	if luce:
		c.luce(Vector3(x, y + 2.8, z + 0.4), Color("ffe0a8"), 1.7, 6.0)
	c.blocca_tondo(Vector2(x, z), 0.16)

## Nave senza luci, lontana: una sagoma.
static func nave_muta(c: Costruttore, p: Vector3, l := 9.0, ry := 0.0) -> void:
	var o := T(p, Vector3(0, ry, 0))
	var scuro := Color("171a34")
	c.scafo(l, l * 0.3, l * 0.28, -1.0, scuro, o * T(Vector3(0, l * 0.22, 0)))
	for i in 3:
		var x := (i - 1) * l * 0.26
		var h := l * (0.95 if i == 1 else 0.76)
		c.cilindro(l * 0.006, l * 0.012, h, "legno", scuro, o * T(Vector3(x, l * 0.2 + h * 0.5, 0)), 6)
		for k in 3:
			var a := l * (0.24 - k * 0.05)
			c.scatola(Vector3(a, h * 0.2, 0.05), "tela", scuro.lightened(0.05 + 0.03 * k), o * T(Vector3(x, l * 0.36 + h * 0.23 * k, 0.1)))

## Colonna antica della Via Sommersa: rocchi di pietra chiara, corallo alla base. spezzata = senza capitello.
static func colonna(c: Costruttore, p: Vector3, h: float, seme := 0, spezzata := false) -> void:
	var col := Color("b8c8c4")
	c.scatola(Vector3(1.7, 0.5, 1.7), "pietra", col.darkened(0.18), T(p + Vector3(0, 0.2, 0), Vector3(0, seme * 0.3, 0)))
	var n := maxi(2, int(h / 1.1))
	for i in n:
		var r := 0.62 - 0.1 * i / n
		var storta := Vector3(sin(seme * 2.1 + i) * 0.03, seme + i, cos(seme * 1.3 + i) * 0.03)
		c.cilindro(r, r + 0.03, h / n - 0.05, "pietra", col.darkened(fposmod(i * 0.37 + seme * 0.21, 0.16)), T(p + Vector3(0, 0.45 + h / n * (i + 0.5), 0), storta), 12)
	if spezzata:
		c.roccia(p + Vector3(0.05, h + 0.45, 0), 0.6, col.darkened(0.1), seme, 0.7)
		c.cilindro(0.58, 0.6, 1.2, "pietra", col.darkened(0.12), T(p + Vector3(1.8, 0.45, 0.7), Vector3(PI / 2, 0.8, 0)), 12)
	else:
		c.scatola(Vector3(1.5, 0.35, 1.5), "pietra", col, T(p + Vector3(0, h + 0.6, 0), Vector3(0, seme * 0.3, 0)))
		c.scatola(Vector3(1.9, 0.22, 1.9), "pietra", col.lightened(0.08), T(p + Vector3(0, h + 0.88, 0), Vector3(0, seme * 0.3, 0)))
	for i in 5:
		var a := i * 1.3 + seme
		c.sfera(0.16 + 0.05 * (i % 3), "roccia", [Color("ea7f6c"), Color("4f9e84"), Color("d8b070")][i % 3], T(p + Vector3(cos(a) * 0.7, 0.5 + (i % 3) * 0.35, sin(a) * 0.7)), 7)

## Uno scafo grande spezzato in due, di traverso sulla roccia. Le metà stanno a sinistra e a destra di p.
static func relitto_spezzato(c: Costruttore, p: Vector3, ry := 0.0) -> void:
	c.zona += 1
	var o := T(p, Vector3(0, ry, 0))
	var scuro := Color("4a5068")
	c.scafo(13.0, 6.0, 5.0, -1.0, scuro, o * T(Vector3(-6.4, 4.4, 0), Vector3(0.24, 0.1, 0.13)))
	c.scafo(11.0, 5.6, 4.8, -1.0, scuro.lightened(0.05), o * T(Vector3(7.2, 3.9, -0.6), Vector3(0.3, -0.16, -0.2)))
	# costole e assi nel punto della rottura
	for i in 7:
		var a := -1.2 + i * 0.4
		c.tratto(o * Vector3(-0.6 + i * 0.2, 0.2, 1.6 - i * 0.2), o * Vector3(-0.3 + i * 0.24, 2.4 + sin(i * 1.7) * 0.9, 2.2 - i * 0.3), 0.13, 0.08, "legno", TRAVE.darkened(0.2), 6)
		c.scatola(Vector3(1.5, 0.08, 0.3), "assi", LEGNO.darkened(0.35), o * T(Vector3(a * 1.8, 0.12 + 0.05 * i, 2.4 + sin(i * 2.3) * 0.5), Vector3(0.1, i * 0.9, 0.06)))
	c.cilindro(0.18, 0.3, 9.0, "legno", TRAVE.darkened(0.2), o * T(Vector3(-5.6, 7.6, -0.4), Vector3(0.1, 0, 0.42)), 8)
	c.scatola(Vector3(4.2, 0.18, 0.18), "legno", TRAVE.darkened(0.2), o * T(Vector3(-7.4, 9.6, -0.3), Vector3(0.1, 0, 0.42)))
	c.scatola(Vector3(3.0, 2.6, 0.05), "tela", Color("7c86a0"), o * T(Vector3(-6.9, 8.0, -0.2), Vector3(0.12, 0, 0.38)))

## Carro coperto della Compagnia con i barili di olio di pietra.
static func carro_olio(c: Costruttore, x: float, z: float, y: float, ry: float) -> void:
	var o := T(Vector3(x, y, z), Vector3(0, ry, 0))
	c.scatola(Vector3(3.2, 0.16, 1.6), "assi", LEGNO.darkened(0.15), o * T(Vector3(0, 0.75, 0)))
	for s: float in [-1.0, 1.0]:
		for q: float in [-1.0, 1.0]:
			c.anello(0.42, 0.53, "legno", TRAVE, o * T(Vector3(q, 0.5, s * 0.9), Vector3(PI / 2, 0, 0)))
			c.scatola(Vector3(0.9, 0.07, 0.05), "legno", LEGNO, o * T(Vector3(q, 0.5, s * 0.9), Vector3(0, 0, 0.6 * q)))
			c.scatola(Vector3(0.07, 0.9, 0.05), "legno", LEGNO, o * T(Vector3(q, 0.5, s * 0.9), Vector3(0, 0, 0.6 * q)))
	for i in 3:
		c.cilindro(0.4, 0.4, 0.95, "metallo", Color("6a5a48"), o * T(Vector3(-1.0 + i * 1.0, 1.3, 0.15)), 12)
		c.cilindro(0.41, 0.41, 0.08, "metallo", Color("d0a040"), o * T(Vector3(-1.0 + i * 1.0, 1.3, 0.15)), 12)
	for i in 4:
		c.anello(0.92, 1.0, "legno", TRAVE, o * T(Vector3(-1.45 + i * 0.97, 1.35, -0.1), Vector3(0, 0, PI / 2)))
	c.scatola(Vector3(3.1, 0.06, 1.3), "tela", Color("c8a850"), o * T(Vector3(0, 2.2, -0.4), Vector3(-0.35, 0, 0)))
	c.blocca(Vector2(x, z), Vector2(1.7, 1.0), ry)

## Tenda delle Genti della Marea: un cono di tela a spicchi, con il palo che esce in cima.
static func tenda(c: Costruttore, p: Vector3, r: float, h: float, col: Color) -> void:
	var chiaro := Color("f2e6c8")
	for i in 8:
		var a := i * TAU / 8.0
		var b := a + TAU / 8.0
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for q: Vector3 in [Vector3(cos(a) * r, 0, sin(a) * r), Vector3(0, h, 0), Vector3(cos(b) * r, 0, sin(b) * r)]:
			st.set_uv(Vector2(q.x, q.y))
			st.add_vertex(q)
		st.generate_normals()
		st.index()
		if i == 1:   # l'apertura, verso chi guarda
			c.forma(st.commit_to_arrays(), "tela", Color("3a2c34"), T(p))
			continue
		c.forma(st.commit_to_arrays(), "tela", col if i % 2 == 0 else chiaro, T(p))
	for i in 3:
		var a := i * 2.1 + 0.3
		c.tratto(p + Vector3(0, h - 0.15, 0), p + Vector3(cos(a) * 0.35, h + 0.6, sin(a) * 0.35), 0.045, 0.03, "legno", TRAVE, 5)
	c.anello(r * 0.96, r * 1.06, "tela", CORDA, T(p + Vector3(0, 0.05, 0)))

## La parete dell'officina: lamiere, scaffali e la sagoma di ogni attrezzo. Alcune sono piccole, da bambino.
static func parete_officina(c: Costruttore, z: float, mezza: float, g: RandomNumberGenerator) -> void:
	c.zona += 1
	var n := int(mezza)
	for i in n:
		c.scatola(Vector3(1.96, 7.0, 0.5), "metallo", Color("4a5668").darkened(fposmod(i * 0.37, 0.2)), T(Vector3(-mezza + 1.0 + i * 2.0, 2.4, z)))
		c.cilindro(0.08, 0.08, 7.0, "metallo", Color("6a7688"), T(Vector3(-mezza + i * 2.0, 2.4, z + 0.3)), 6)
	c.zona += 1
	for i in 26:
		var p := Vector3(-mezza + 0.8 + i * (mezza * 2.0 - 1.6) / 25.0, 1.3 + (i * 7 % 5) * 0.72, z + 0.3)
		var k := 0.5 if i % 5 == 0 else 1.0
		c.scatola(Vector3(0.16, 0.9, 0.04) * k, "metallo", Color("1c2230"), T(p, Vector3(0, 0, g.randf_range(-0.2, 0.2))))
		if i % 3:
			c.scatola(Vector3(0.44, 0.2, 0.05) * k, "metallo", Color("1c2230"), T(p + Vector3(0, 0.42 * k, 0)))
		if i % 4 == 1:
			c.scatola(Vector3(0.12, 0.84, 0.08), "legno", LEGNO, T(p + Vector3(0, 0, 0.06)))
			c.scatola(Vector3(0.4, 0.18, 0.1), "metallo", Color("b8c4cc"), T(p + Vector3(0, 0.42, 0.06)))

## L'argano alto come una casa, con il filo d'oro che scende dal soffitto.
static func argano(c: Costruttore, p: Vector3, filo := true) -> void:
	for s: float in [-1.0, 1.0]:
		c.tratto(p + Vector3(s * 2.0, 0, 0.8), p + Vector3(s * 1.5, 4.6, 0), 0.2, 0.14, "metallo", Color("7a6a58"))
		c.tratto(p + Vector3(s * 2.0, 0, -0.8), p + Vector3(s * 1.5, 4.6, 0), 0.2, 0.14, "metallo", Color("7a6a58"))
		c.cilindro(1.7, 1.7, 0.24, "metallo", Color("a07a48"), T(p + Vector3(s * 1.1, 3.0, 0), Vector3(0, 0, PI / 2)), 18)
		for i in 6:
			var a := i * TAU / 6
			c.tratto(p + Vector3(s * 1.3, 3.0, 0), p + Vector3(s * 1.3, 3.0 + sin(a) * 1.6, cos(a) * 1.6), 0.08, 0.08, "metallo", Color("c8a060"), 5)
	c.cilindro(0.8, 0.8, 2.2, "metallo", Color("5a4a40"), T(p + Vector3(0, 3.0, 0), Vector3(0, 0, PI / 2)), 14)
	if filo:
		for i in 7:
			c.anello(0.8, 0.9, "lume", Color("ffd97a"), T(p + Vector3(-0.8 + i * 0.26, 3.0, 0), Vector3(0, 0, PI / 2)))
		c.tratto(p + Vector3(0, 3.2, 0.8), p + Vector3(0.8, 14.0, 0.4), 0.05, 0.05, "lume", Color("ffd97a"), 5)
		c.alone(p + Vector3(0, 3.2, 1.2), 5.0, Color(1, 0.85, 0.5, 0.45))


## Uno scaffale di cassetti e registri, alto fino al soffitto. p è il centro della base.
static func scaffale(c: Costruttore, p: Vector3, l: float, h: float, g: RandomNumberGenerator, ry := 0.0) -> void:
	var o := T(p, Vector3(0, ry, 0))
	c.scatola(Vector3(l, h, 0.3), "legno", Color("4a3230"), o * T(Vector3(0, h * 0.5, -0.4)))
	var righe := int(h / 0.78)
	var colonne := int(l / 1.5)
	for y in righe + 1:
		c.scatola(Vector3(l, 0.08, 0.8), "legno", Color("7a5238"), o * T(Vector3(0, y * 0.78, 0)))
	for x in colonne + 1:
		c.scatola(Vector3(0.1, h, 0.82), "legno", Color("6a4430"), o * T(Vector3(-l * 0.5 + x * l / colonne, h * 0.5, 0)))
	for y in righe:
		for x in colonne:
			var q := Vector3(-l * 0.5 + (x + 0.5) * l / colonne, y * 0.78 + 0.4, 0.1)
			if g.randf() < 0.5:   # due cassetti, con l'etichetta
				for s: float in [-0.34, 0.34]:
					c.scatola(Vector3(0.62, 0.6, 0.5), "assi", Color("a8744a").darkened(g.randf() * 0.2), o * T(q + Vector3(s, 0, 0.02 + 0.2 * float(g.randf() < 0.12))))
					c.scatola(Vector3(0.3, 0.13, 0.03), "tela", Color("f4ead2"), o * T(q + Vector3(s, 0.08, 0.3)))
					c.sfera(0.045, "metallo", Color("e0b44c"), o * T(q + Vector3(s, -0.12, 0.3)), 5)
			else:                # registri in fila
				var w := -0.62
				while w < 0.55:
					var d := g.randf_range(0.1, 0.2)
					c.scatola(Vector3(d, g.randf_range(0.46, 0.64), 0.5), "tela", [Color("8a3a3e"), Color("3f5a70"), Color("6a6a4a"), Color("b8924a"), Color("e8dcc0")][g.randi() % 5], o * T(q + Vector3(w + d * 0.5, -0.06, 0)))
					w += d + 0.01

## La cucitura d'oro in mezzo al cielo: punti lunghi, uno sopra l'altro, dal mare in su.
static func cucitura(c: Costruttore, p: Vector3, h: float) -> void:
	var z := c.zona
	c.zona += 1
	var n := int(h / 2.6)
	for i in n:
		var y := i * 2.6
		var x := sin(i * 0.7) * 1.1
		c.tratto(p + Vector3(x - 1.1, y, 0), p + Vector3(x + 1.1, y + 1.5, 0), 0.13, 0.13, "lume", Color("ffd97a"), 5)
		c.tratto(p + Vector3(x, y - 0.5, -0.1), p + Vector3(sin((i + 1) * 0.7) * 1.1, y + 2.1, -0.1), 0.05, 0.05, "lume", Color("fff0b8"), 4)
		if i % 2 == 0:
			c.alone(p + Vector3(x, y + 0.8, 0.5), 9.0, Color(1.0, 0.84, 0.45, 0.3))
	c.zona = z

## A sinistra le navi bianche con il faro, a destra le grigie di Ostro, dietro le nere.
static func tre_flotte(c: Costruttore, y := -1.6, k := 1.0) -> void:
	var z := c.zona
	var bianco := Color("f4f0e4")
	for i in 5:
		c.zona = z + 1
		var p := Vector3(-13.0 - i * 5.2 * k, y, (-15.0 - i * 3.0) * k)
		c.scafo(5.2, 2.2, 2.0, -1.0, bianco, T(p + Vector3(0, 0.9, 0), Vector3(0, 0.3, 0)))
		c.cilindro(0.36, 0.56, 4.4, "intonaco", bianco, T(p + Vector3(0, 3.4, 0)), 10)
		c.cilindro(0.46, 0.46, 0.7, "lume", Color("fff4d0"), T(p + Vector3(0, 5.8, 0)), 10)
		c.cilindro(0.0, 0.6, 0.7, "metallo", ROSSO, T(p + Vector3(0, 6.5, 0)), 10)
		c.alone(p + Vector3(0, 5.8, 1.0), 7.0, Color(1.0, 0.95, 0.8, 0.7))
		c.zona = z + 2
		p = Vector3(13.0 + i * 5.4 * k, y, (-15.0 - i * 3.0) * k)
		c.scafo(6.4, 2.4, 2.2, -1.0, Color("7a8698"), T(p + Vector3(0, 0.9, 0), Vector3(0, -0.3, 0)))
		c.scatola(Vector3(5.6, 0.2, 0.2), "legno", Color("c8d0dc"), T(p + Vector3(0, 1.9, 1.0), Vector3(0, -0.3, 0)))
		for j in 3:
			c.cilindro(0.16, 0.2, 1.0, "metallo", Color("2a2e3a"), T(p + Vector3(-1.6 + j * 1.6, 1.3, 1.4 + (j - 1) * 0.4), Vector3(PI / 2 - 0.1, 0, 0)), 8)
		c.cilindro(0.1, 0.16, 7.0, "legno", TRAVE, T(p + Vector3(0, 5.0, 0)), 7)
		c.scatola(Vector3(3.6, 2.8, 0.06), "tela", Color("aeb8c8"), T(p + Vector3(0, 5.4, 0.1), Vector3(0, -0.3, 0)))
		c.scatola(Vector3(1.0, 1.0, 0.07), "tela", Color("3a5a70"), T(p + Vector3(0, 5.6, 0.16), Vector3(0, -0.3, 0)))
	c.zona = z + 3
	for i in 9:
		nave_muta(c, Vector3(-22.0 + i * 5.5, y - 0.2, -42.0 - (i * 5 % 3) * 4.0), 8.0, 0.3 - i * 0.07)
	c.zona = z + 4

## Il mare tenuto fermo ai lati di una strada: strisce d'acqua sempre più chiare verso l'alto, con qualche pesce.
static func pareti_acqua(c: Costruttore, mezza: float, h: float, z: float) -> void:
	var zona := c.zona
	var basso := Color("0f4a62")
	var alto := Color("4fb4ba")
	var strisce := 26
	for k in strisce:
		var t := float(k) / strisce
		var y := t * h - 0.6 + h * 0.5 / strisce
		var onda := sin(k * 0.55) * 0.3
		var col := basso.lerp(alto, pow(t, 1.3)).lightened(0.025 * sin(k * 1.9)).darkened(0.2)
		c.zona = zona + 1
		c.scatola(Vector3(mezza * 2.4, h / strisce + 0.03, 0.4), "vetro", col, T(Vector3(0, y, z + onda)))
		for s: float in [-1.0, 1.0]:
			c.zona = zona + (2 if s < 0 else 3)
			c.scatola(Vector3(0.4, h / strisce + 0.03, 24.0), "vetro", col.darkened(0.06), T(Vector3(s * (mezza + onda), y, z + 11.0)))
	c.zona = zona + 5
	for i in 9:   # lame di luce che scendono dall'alto
		var x := -mezza + (i + 0.5) * mezza * 2.0 / 9
		c.alone(Vector3(x, h * (0.45 + 0.06 * (i % 3)), z + 1.5), h * 0.55, Color(0.7, 1.0, 0.95, 0.1))
	c.zona = zona + 4
	for i in 11:   # pesci fermi a guardare
		var x := -mezza * 0.9 + i * mezza * 0.18
		var y := 5.0 + (i * 7 % 5) * h * 0.1
		var s := 0.3 + 0.12 * (i % 3)
		c.sfera(s, "tela", Color("0c3448"), T(Vector3(x, y, z + 1.0)) * Transform3D(Basis.from_scale(Vector3(1.7, 0.7, 0.4)), Vector3.ZERO), 8)
		c.cilindro(0.0, s * 0.6, s, "tela", Color("0c3448"), T(Vector3(x - s * 1.8, y, z + 1.0), Vector3(0, 0, -PI / 2)) , 4)
	c.zona = zona

## La stanza tonda in cima a un faro (o in fondo): mezzo giro di conci di pietra e finestre strette.
static func tamburo(c: Costruttore, p: Vector3, r: float, h: float, g: RandomNumberGenerator, chiaro := Color("8a86a8")) -> void:
	var zona := c.zona
	var n := 26
	for i in n:
		c.zona = zona + 1 + i / 9
		var a := -PI * 0.06 + i * PI * 1.12 / (n - 1)
		var q := p + Vector3(-cos(a) * r, 0, -sin(a) * r)
		var ry := PI / 2 - a
		var finestra := i % 5 == 2
		var file := int(h / 0.9)
		for k in file:
			if finestra and k in [3, 4, 5]:
				continue
			c.scatola(Vector3(r * PI * 1.14 / n, 0.88, 0.6), "pietra", chiaro.darkened(g.randf() * 0.2), T(q + Vector3(0, 0.45 + k * 0.9, 0), Vector3(0, ry, 0)))
		if finestra:
			c.scatola(Vector3(r * PI * 1.1 / n, 2.7, 0.1), "vetro", Color("5a78b8"), T(q + Vector3(0, 4.05, 0), Vector3(0, ry, 0)))
			c.alone(q * Vector3(0.94, 1, 0.94) + Vector3(0, 4.05, 0), 3.0, Color(0.55, 0.7, 1.0, 0.35))
	c.zona = zona

## Due fili grossi come tronchi che scendono da una parte e dall'altra e si toccano in p.
static func due_fili(c: Costruttore, p: Vector3, h: float) -> void:
	for s: float in [-1.0, 1.0]:
		c.zona += 1
		var vivo := Color("fff2cc") if s < 0 else Color("b9a6ff")
		for k in 5:
			var a := p
			for i in 15:
				var t := (i + 1) / 15.0
				var giro := t * 15.0 + k * TAU / 5
				var largo := 0.1 + 0.5 * minf(t * 4.0, 1.0)
				var b := p + Vector3(s * (pow(t, 0.8) * h * 0.95) + cos(giro) * largo * 0.5, pow(t, 1.5) * h + sin(giro) * largo, cos(giro) * largo - t * 4.0)
				c.tratto(a, b, 0.13, 0.13, "lume" if k % 2 == 0 else "tela", vivo.darkened(0.08 * k), 5)
				a = b
		for i in 6:
			var t := (i + 1) / 7.0
			c.alone(p + Vector3(s * pow(t, 0.8) * h * 0.95, pow(t, 1.5) * h, -t * 4.0 + 0.5), 3.6, Color(vivo, 0.32))
	c.alone(p, 4.0, Color(1.0, 0.92, 0.8, 0.6))

## Il mare lontano, in piedi come un muro.
static func mare_in_piedi(padre: Node3D, chiaro := Color("6cc4cc"), scuro := Color("1a5f8c"), schiuma := Color("e8fbf4")) -> void:
	var g := GradientTexture2D.new()
	g.gradient = Gradient.new()
	g.gradient.offsets = PackedFloat32Array([0.0, 0.05, 0.12, 1.0])
	g.gradient.colors = PackedColorArray([Color(1, 1, 1, 0), schiuma, chiaro, scuro])
	g.fill_to = Vector2(0, 1)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_texture = g
	m.disable_fog = true
	for i in 9:
		var q := MeshInstance3D.new()
		var k := QuadMesh.new()
		k.size = Vector2(26, 19.0 + (i * 5 % 4) * 0.7)
		q.mesh = k
		q.material_override = m
		q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		q.position = Vector3(-88 + i * 23.0, 5.0, -58.0 - (i % 2) * 2.0)
		q.rotation.y = 0.12 * (1 if i % 2 else -1)
		padre.add_child(q)

## Un'àncora grande. o porta al centro del fusto, k è l'altezza.
static func ancora(c: Costruttore, o: Transform3D, k: float, col := Color("7a4a38"), ceppo := true) -> void:
	c.cilindro(0.045 * k, 0.06 * k, k, "metallo", col, o, 8)
	c.anello(0.07 * k, 0.11 * k, "metallo", col.darkened(0.2), o * T(Vector3(0, 0.57 * k, 0), Vector3(PI / 2, 0, 0)))
	if ceppo:
		c.scatola(Vector3(0.62 * k, 0.07 * k, 0.07 * k), "legno", TRAVE.lightened(0.1), o * T(Vector3(0, 0.36 * k, 0), Vector3(0, PI / 2, 0)))
	var prima := Vector3(0, -0.5 * k, 0)
	for s: float in [-1.0, 1.0]:
		prima = Vector3(0, -0.5 * k, 0)
		for i in 4:
			var a := (i + 1) * 0.34
			var q := Vector3(s * sin(a) * 0.46 * k, -0.5 * k + (1.0 - cos(a)) * 0.46 * k, 0)
			c.tratto(o * prima, o * q, (0.06 - i * 0.006) * k, (0.054 - i * 0.006) * k, "metallo", col.lightened(0.03 * i), 7)
			prima = q
		c.scatola(Vector3(0.17 * k, 0.045 * k, 0.15 * k), "metallo", col.lightened(0.08), o * T(prima, Vector3(0, 0, s * 0.95)))

## Catena posata fra due punti: anelli uno dritto e uno di piatto.
static func catena(c: Costruttore, a: Vector3, b: Vector3, r := 0.16, col := Color("6a5048")) -> void:
	var n := maxi(1, int(a.distance_to(b) / (r * 1.5)))
	var g := atan2(-(b.z - a.z), b.x - a.x)
	for i in n + 1:
		c.anello(r * 0.55, r, "metallo", col.darkened(0.12 * (i % 3)), T(a.lerp(b, float(i) / n), Vector3(PI / 2 * (i % 2) * 0.8, g, 0)))

## Tavola di legno con le mani incise dalle carovane.
static func tavola_segni(c: Costruttore, x: float, z: float, y: float, ry := 0.0) -> void:
	var o := T(Vector3(x, y, z), Vector3(0, ry, 0.06))
	for s: float in [-0.42, 0.42]:
		c.cilindro(0.05, 0.07, 1.5, "legno", TRAVE, o * T(Vector3(s, 0.7, -0.04)), 6)
	c.scatola(Vector3(1.15, 0.72, 0.09), "assi", Color("7f9a78"), o * T(Vector3(0, 1.05, 0)))
	for q: Array in [[-0.28, 0.0], [0.24, 0.05]]:   # due mani aperte
		var m := o * T(Vector3(q[0], 1.02 + q[1], 0.06))
		c.scatola(Vector3(0.15, 0.16, 0.02), "tela", Color("f0e4c0"), m)
		for i in 4:
			c.scatola(Vector3(0.028, 0.15, 0.02), "tela", Color("f0e4c0"), m * T(Vector3(-0.058 + i * 0.039, 0.14, 0), Vector3(0, 0, 0.12 - i * 0.08)))
		c.scatola(Vector3(0.03, 0.12, 0.02), "tela", Color("f0e4c0"), m * T(Vector3(0.1, 0.03, 0), Vector3(0, 0, -0.8)))
