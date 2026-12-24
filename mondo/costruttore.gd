class_name Costruttore
extends RefCounted
## Costruisce il mondo da pezzi semplici e li fonde per materiale e zona: poche chiamate di disegno sul telefono.
## Il colore sta nei vertici, le trame sono in scala di grigi.

const DENSITA := 1.0 / 2.56
const LUMINOSI := {"lume": 1.75, "vetro": 1.25, "brace": 1.7, "biolume": 1.5}
static var _materiali: Dictionary = {}
static var _rumore: NoiseTexture2D

var zona := 0
var secchi: Dictionary = {}      # [materiale, zona] -> arrays
var luci: Array[Dictionary] = []
var aloni: Array[Dictionary] = []   # bagliori intorno alle lampade: {p, s, col}
var ostacoli: Array[Dictionary] = []   # {c:Vector2, m:Vector2 (mezze misure), a:angolo} oppure {c, r}

static func rumore() -> NoiseTexture2D:
	if _rumore == null:
		_rumore = NoiseTexture2D.new()
		_rumore.width = 256
		_rumore.height = 256
		_rumore.seamless = true
		var n := FastNoiseLite.new()
		n.seed = 4
		n.frequency = 0.02
		n.fractal_octaves = 4
		_rumore.noise = n
	return _rumore

static func materiale(m: String) -> Material:
	if _materiali.has(m):
		return _materiali[m]
	var s := StandardMaterial3D.new()
	s.vertex_color_use_as_albedo = true
	s.vertex_color_is_srgb = true
	s.roughness = 0.92
	# con i riflessi accesi il renderer mobile a volte perde quasi tutta la luce del sole (Godot 4.8)
	s.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	if LUMINOSI.has(m):
		s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		var e: float = LUMINOSI[m]
		s.albedo_color = Color(e, e, e)
	else:
		s.albedo_texture = load("res://arte/trame/%s.png" % m)
		s.normal_enabled = true
		s.normal_texture = load("res://arte/trame/%s_n.png" % m)
		s.normal_scale = 0.8
		s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
		if m == "scafo" or m == "tela":
			s.cull_mode = BaseMaterial3D.CULL_DISABLED
		if m == "metallo":
			s.roughness = 0.45
			s.metallic = 0.5
	_materiali[m] = s
	return s

var spento := false        # una città che dorme: lumi e vetri diventano superfici qualsiasi

func _secchio(m: String) -> Dictionary:
	var k := [m, zona]
	if not secchi.has(k):
		secchi[k] = {"v": PackedVector3Array(), "n": PackedVector3Array(), "u": PackedVector2Array(), "c": PackedColorArray(), "i": PackedInt32Array()}
	return secchi[k]

## Aggiunge una forma. scala_uv = false tiene le UV della forma (scafi).
func forma(a: Array, m: String, col: Color, t: Transform3D, ricalca := true) -> void:
	if spento and m in ["lume", "vetro"]:
		m = "metallo"
		col = col.lerp(Color("3a4680"), 0.8).darkened(0.25)
	var s := _secchio(m)
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var n: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	var uv: PackedVector2Array = a[Mesh.ARRAY_TEX_UV]
	var base: int = s.v.size()
	var nb := t.basis.inverse().transposed()
	var sc := t.basis.get_scale()
	var fuori := Vector2(hash(t.origin.x) % 97, hash(t.origin.z) % 89) * 0.02
	for i in v.size():
		s.v.append(t * v[i])
		s.n.append((nb * n[i]).normalized())
		var p := v[i] * sc
		if ricalca:
			var q := n[i].abs()
			if q.y >= q.x and q.y >= q.z:
				s.u.append((Vector2(p.x, p.z) + fuori) * DENSITA)
			elif q.x >= q.z:
				s.u.append((Vector2(p.z, -p.y) + fuori) * DENSITA)
			else:
				s.u.append((Vector2(p.x, -p.y) + fuori) * DENSITA)
		else:
			s.u.append(uv[i])
		s.c.append(col)
	for i: int in a[Mesh.ARRAY_INDEX]:
		s.i.append(base + i)

static func xf(p: Vector3, r := Vector3.ZERO) -> Transform3D:
	return Transform3D(Basis.from_euler(r), p)

func scatola(d: Vector3, m: String, col: Color, t: Transform3D) -> void:
	var b := BoxMesh.new()
	b.size = d
	forma(b.get_mesh_arrays(), m, col, t)

func cilindro(r1: float, r2: float, h: float, m: String, col: Color, t: Transform3D, lati := 10) -> void:
	var c := CylinderMesh.new()
	c.top_radius = r1
	c.bottom_radius = r2
	c.height = h
	c.radial_segments = lati
	c.rings = 1
	forma(c.get_mesh_arrays(), m, col, t)

func sfera(r: float, m: String, col: Color, t: Transform3D, lati := 10) -> void:
	var c := SphereMesh.new()
	c.radius = r
	c.height = r * 2.0
	c.radial_segments = lati
	c.rings = lati / 2
	forma(c.get_mesh_arrays(), m, col, t)

func anello(r1: float, r2: float, m: String, col: Color, t: Transform3D) -> void:
	var c := TorusMesh.new()
	c.inner_radius = r1
	c.outer_radius = r2
	c.rings = 18
	c.ring_segments = 6
	forma(c.get_mesh_arrays(), m, col, t)

## Tubo fra due punti (corde, rami).
func tratto(a: Vector3, b: Vector3, r1: float, r2: float, m: String, col: Color, lati := 6) -> void:
	var d := b - a
	if d.length() < 0.001:
		return
	cilindro(r2, r1, d.length(), m, col, Transform3D(Basis(Quaternion(Vector3.UP, d.normalized())), (a + b) * 0.5), lati)

func roccia(p: Vector3, r: float, col: Color, seme := 0, schiaccia := 0.7) -> void:
	var c := SphereMesh.new()
	c.radius = 1.0
	c.height = 2.0
	c.radial_segments = 9
	c.rings = 5
	var a := c.get_mesh_arrays()
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var g := RandomNumberGenerator.new()
	g.seed = hash(p) + seme
	var pieghe: Array[Vector4] = []
	for i in 9:
		var d := Vector3(g.randf_range(-1, 1), g.randf_range(-0.6, 1), g.randf_range(-1, 1)).normalized()
		pieghe.append(Vector4(d.x, d.y, d.z, g.randf_range(0.62, 0.9)))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	for i: int in a[Mesh.ARRAY_INDEX]:
		var q := v[i]
		for f in pieghe:
			var d := Vector3(f.x, f.y, f.z)
			var k := q.dot(d) - f.w
			if k > 0.0:
				q -= d * k
		st.add_vertex(q)
	st.generate_normals()
	st.index()
	var b := st.commit_to_arrays()
	b[Mesh.ARRAY_TEX_UV] = PackedVector2Array()
	(b[Mesh.ARRAY_TEX_UV] as PackedVector2Array).resize((b[Mesh.ARRAY_VERTEX] as PackedVector3Array).size())
	forma(b, "roccia", col, Transform3D(Basis.from_euler(Vector3(0, g.randf() * TAU, 0)).scaled(Vector3(r, r * schiaccia, r)), p))

## Guscio di nave. su = 1 rovesciato (tetto), -1 diritto (barca).
func scafo(l: float, w: float, h: float, su: float, col: Color, t: Transform3D) -> void:
	var nu := 24
	var nv := 14
	var v := PackedVector3Array()
	var u := PackedVector2Array()
	var ix := PackedInt32Array()
	for i in nu + 1:
		for j in nv + 1:
			var f := float(i) / nu
			var a := PI * j / nv
			var e := absf(2.0 * f - 1.0)
			var k := pow(1.0 - pow(e, 2.3), 0.8) + 0.015
			var c := cos(a)
			var s := maxf(sin(a), 0.0)
			var y := su * pow(s, 0.62) * h * (1.0 - 0.3 * pow(e, 3.0))
			if su < 0:
				y += (f - 0.5) * (f - 0.5) * h * 1.1
			v.append(Vector3((f - 0.5) * l * (1.0 + (0.1 if su > 0 else 0.06) * s), y, signf(c) * pow(absf(c), 0.8) * w * 0.5 * k))
			u.append(Vector2(f * l * DENSITA, float(j) / nv * 2.6))
	for i in nu:
		for j in nv:
			var q := i * (nv + 1) + j
			if su > 0:
				ix.append_array([q, q + 1, q + nv + 1, q + 1, q + nv + 2, q + nv + 1])
			else:
				ix.append_array([q, q + nv + 1, q + 1, q + 1, q + nv + 1, q + nv + 2])
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in v.size():
		st.set_uv(u[i])
		st.add_vertex(v[i])
	for i in ix:
		st.add_index(i)
	st.generate_normals()
	forma(st.commit_to_arrays(), "scafo", col, t, false)

func luce(p: Vector3, col := Color("ffb860"), forza := 2.2, raggio := 6.0) -> void:
	if spento:
		return
	luci.append({"p": p, "col": col, "f": forza, "r": raggio})

func blocca(c: Vector2, mezze: Vector2, angolo := 0.0) -> void:
	ostacoli.append({"c": c, "m": mezze, "a": angolo})

func blocca_tondo(c: Vector2, r: float) -> void:
	ostacoli.append({"c": c, "r": r})

## Crea i nodi sotto "padre".
func posa(padre: Node3D, ombre := true) -> void:
	for k: Array in secchi:
		var s: Dictionary = secchi[k]
		var a := []
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = s.v
		a[Mesh.ARRAY_NORMAL] = s.n
		a[Mesh.ARRAY_TEX_UV] = s.u
		a[Mesh.ARRAY_COLOR] = s.c
		a[Mesh.ARRAY_INDEX] = s.i
		var st := SurfaceTool.new()
		st.create_from_arrays(a)
		if not LUMINOSI.has(k[0]):
			st.generate_tangents()
		var mi := MeshInstance3D.new()
		mi.mesh = st.commit()
		mi.material_override = materiale(k[0])
		mi.name = "%s_%d" % k
		if LUMINOSI.has(k[0]) or not ombre:
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		padre.add_child(mi)
	for q in luci:
		var o := OmniLight3D.new()
		o.position = q.p
		o.light_color = q.col
		o.light_energy = q.f
		o.omni_range = q.r
		o.omni_attenuation = 1.4
		o.light_specular = 0.2
		o.add_to_group("lumi")
		o.set_meta("forza", q.f)
		padre.add_child(o)
	_posa_aloni(padre)
	secchi.clear()

func alone(p: Vector3, s: float, col := Color(1.0, 0.68, 0.32, 0.5)) -> void:
	if spento:
		return
	aloni.append({"p": p, "s": s, "col": col})

func _posa_aloni(padre: Node3D) -> void:
	if aloni.is_empty():
		return
	var g := GradientTexture2D.new()
	g.width = 64
	g.height = 64
	g.fill = GradientTexture2D.FILL_RADIAL
	g.fill_from = Vector2(0.5, 0.5)
	g.fill_to = Vector2(0.5, 0.0)
	g.gradient = Gradient.new()
	g.gradient.offsets = PackedFloat32Array([0.0, 0.25, 0.6, 1.0])
	g.gradient.colors = PackedColorArray([Color.WHITE, Color(0.55, 0.55, 0.55), Color(0.13, 0.13, 0.13), Color.BLACK])
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.billboard_keep_scale = true
	m.vertex_color_use_as_albedo = true
	m.albedo_texture = g
	m.disable_fog = true
	var q := QuadMesh.new()
	q.material = m
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = q
	mm.instance_count = aloni.size()
	for i in aloni.size():
		mm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * aloni[i].s), aloni[i].p))
		mm.set_instance_color(i, aloni[i].col)
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	padre.add_child(n)
	aloni.clear()

# --- terreno e acqua -----------------------------------------------------------

## Assi fitti al centro e radi lontano: un solo reticolo fino all'orizzonte.
static func assi(da: float, a: float, passo: float, lontano: float) -> PackedFloat32Array:
	var r: Array[float] = []
	var x := da
	while x <= a + 0.001:
		r.append(x)
		x += passo
	var p := passo
	x = r[-1]
	while x < a + lontano:
		p *= 1.7
		x += p
		r.append(x)
	p = passo
	x = da
	while x > da - lontano:
		p *= 1.7
		x -= p
		r.push_front(x)
	return PackedFloat32Array(r)

static func distesa(padre: Node3D, xs: PackedFloat32Array, zs: PackedFloat32Array, quota: Callable, colore: Callable, mat: String, pezzi := 4) -> void:
	var nx := ceili(float(xs.size() - 1) / pezzi)
	var nz := ceili(float(zs.size() - 1) / pezzi)
	for pz in pezzi:
		for px in pezzi:
			var x0 := px * nx
			var z0 := pz * nz
			var x1 := mini(x0 + nx, xs.size() - 1)
			var z1 := mini(z0 + nz, zs.size() - 1)
			if x1 <= x0 or z1 <= z0:
				continue
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			for j in range(z0, z1 + 1):
				for i in range(x0, x1 + 1):
					var x := xs[i]
					var z := zs[j]
					var y: float = quota.call(x, z)
					st.set_uv(Vector2(x, z) * DENSITA)
					if mat == "":
						st.set_uv(Vector2(-y, 0))
						st.set_normal(Vector3.UP)
						st.add_vertex(Vector3(x, 0, z))
					else:
						st.set_color(colore.call(x, z, y))
						var e := 0.15
						st.set_normal(Vector3(quota.call(x - e, z) - quota.call(x + e, z), 2.0 * e, quota.call(x, z - e) - quota.call(x, z + e)).normalized())
						st.add_vertex(Vector3(x, y, z))
			var w := x1 - x0 + 1
			for j in z1 - z0:
				for i in x1 - x0:
					var q := j * w + i
					for k in [q, q + 1, q + w, q + 1, q + w + 1, q + w]:
						st.add_index(k)
			var mi := MeshInstance3D.new()
			if mat != "":
				st.generate_tangents()
				mi.material_override = materiale(mat)
			mi.mesh = st.commit()
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			padre.add_child(mi)

static func acqua(padre: Node3D, xs: PackedFloat32Array, zs: PackedFloat32Array, quota: Callable, pezzi := 2) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://shader/acqua.gdshader")
	m.set_shader_parameter("rumore", rumore())
	var n := Node3D.new()
	n.name = "Acqua"
	padre.add_child(n)
	distesa(n, xs, zs, quota, Callable(), "", pezzi)
	for c: MeshInstance3D in n.get_children():
		c.material_override = m
	return m

static func ambiente(padre: Node3D, o: Dictionary) -> WorldEnvironment:
	var sm := ShaderMaterial.new()
	sm.shader = load("res://shader/cielo.gdshader")
	sm.set_shader_parameter("rumore", rumore())
	for k: String in ["alto", "mezzo", "basso", "sole_col", "sole", "stelle"]:
		if o.has(k):
			sm.set_shader_parameter(k, o[k])
	var e := Environment.new()
	e.background_mode = Environment.BG_SKY
	e.sky = Sky.new()
	e.sky.sky_material = sm
	e.sky.radiance_size = Sky.RADIANCE_SIZE_64
	e.sky.process_mode = Sky.PROCESS_MODE_QUALITY
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = o.ambiente
	e.ambient_light_energy = o.get("forza_ambiente", 0.6)
	e.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	e.tonemap_exposure = o.get("esposizione", 1.0)
	e.tonemap_white = 4.0
	# il renderer di riserva (OpenGL) somma le luci in modo più forte
	if RenderingServer.get_current_rendering_method() == "gl_compatibility":
		e.tonemap_exposure *= 0.72
	e.glow_enabled = true
	e.glow_intensity = 0.9
	e.glow_bloom = 0.06
	e.glow_hdr_threshold = 0.95
	e.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	for i in 7:
		e.set_glow_level(i, [0.0, 0.4, 0.9, 1.0, 0.7, 0.3, 0.0][i])
	e.fog_enabled = true
	e.fog_mode = Environment.FOG_MODE_DEPTH
	e.fog_light_color = o.nebbia
	e.fog_density = o.get("densita", 0.7)
	e.fog_depth_begin = o.get("da", 26.0)
	e.fog_depth_end = o.get("a", 110.0)
	e.fog_sky_affect = 0.0
	e.adjustment_enabled = true
	e.adjustment_saturation = 1.12
	e.adjustment_contrast = 1.05
	var w := WorldEnvironment.new()
	w.environment = e
	padre.add_child(w)
	var s := DirectionalLight3D.new()
	s.name = "Sole"
	s.light_color = o.luce
	s.light_energy = o.get("forza", 1.4)
	s.rotation_degrees = o.get("angolo", Vector3(-34, 38, 0))
	s.shadow_enabled = true
	s.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	s.directional_shadow_max_distance = 48.0
	s.shadow_blur = 1.4
	s.shadow_opacity = 0.85
	padre.add_child(s)
	return w
