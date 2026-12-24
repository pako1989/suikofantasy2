shader_type spatial;
render_mode skip_vertex_transform, cull_disabled, specular_disabled, shadows_disabled;
// Personaggi in pixel dentro il mondo 3D: sempre rivolti alla camera, illuminati dalle luci della scena.
uniform sampler2D foglio : source_color, filter_nearest, repeat_disable;
uniform vec4 riquadro = vec4(0.0, 0.0, 1.0, 1.0);
uniform float specchio = 0.0;
uniform vec4 lampo : source_color = vec4(1.0, 1.0, 1.0, 0.0);
uniform vec4 tinta : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform vec4 bordo : source_color = vec4(1.0, 0.85, 0.4, 0.0);
uniform vec2 passo = vec2(0.001);
uniform float acqua = -100.0;
uniform float opaco = 1.0;
varying float quota;
void vertex() {
	vec3 dx = normalize(vec3(MAIN_CAM_INV_VIEW_MATRIX[0].x, 0.0, MAIN_CAM_INV_VIEW_MATRIX[0].z));
	vec3 o = MODEL_MATRIX[3].xyz;
	float sx = length(MODEL_MATRIX[0].xyz), sy = length(MODEL_MATRIX[1].xyz);
	vec3 p = o + dx * VERTEX.x * sx * mix(1.0, -1.0, specchio) + vec3(0.0, VERTEX.y * sy, 0.0);
	quota = p.y;
	VERTEX = (VIEW_MATRIX * vec4(p, 1.0)).xyz;
	NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz + vec3(0.0, 0.0, 1.0));
	POSITION = PROJECTION_MATRIX * vec4(VERTEX, 1.0);
}
void fragment() {
	vec2 u = riquadro.xy + UV * riquadro.zw;
	vec4 c = texture(foglio, u);
	float vicino = 0.0;
	if (c.a < 0.5 && bordo.a > 0.0) {
		vec2 a = riquadro.xy, b = riquadro.xy + riquadro.zw;
		vicino = max(max(texture(foglio, clamp(u + vec2(passo.x, 0.0), a, b)).a, texture(foglio, clamp(u - vec2(passo.x, 0.0), a, b)).a), max(texture(foglio, clamp(u + vec2(0.0, passo.y), a, b)).a, texture(foglio, clamp(u - vec2(0.0, passo.y), a, b)).a));
	}
	if (c.a < 0.5 && vicino < 0.5) discard;
	if (c.a < 0.5) { ALBEDO = vec3(0.0); EMISSION = bordo.rgb * bordo.a * 1.6; }
	else {
		vec3 k = c.rgb;
		if (tinta.a < 1.0) k = mix(vec3(dot(k, vec3(0.3, 0.6, 0.1))) * tinta.rgb * 1.7, k, tinta.a);   // un'eco: quasi un solo colore
		if (quota < acqua) k = mix(k, vec3(0.05, 0.22, 0.28), 0.62);
		ALBEDO = mix(k, lampo.rgb, lampo.a);
		EMISSION = lampo.rgb * lampo.a * 0.8 + k * 0.05;
	}
	ROUGHNESS = 1.0;
	// dissolvenza a retino, senza trasparenza vera
	if (opaco < 1.0 && fract(dot(floor(FRAGCOORD.xy), vec2(0.5, 0.25)) + fract(FRAGCOORD.y * 0.125)) > opaco) discard;
}
void light() {
	float d = clamp(dot(NORMAL, LIGHT) * 0.35 + 0.65, 0.0, 1.0);
	DIFFUSE_LIGHT += d * ATTENUATION * LIGHT_COLOR / PI;
}
