shader_type spatial;
render_mode cull_back, depth_draw_never, shadows_disabled;
// La UV porta la profondità del fondo in metri: niente lettura dello schermo, va bene sul telefono.
uniform vec3 basso : source_color = vec3(0.16, 0.55, 0.56);
uniform vec3 fondo : source_color = vec3(0.05, 0.2, 0.33);
uniform vec3 cielo : source_color = vec3(1.0, 0.62, 0.38);
uniform vec3 schiuma : source_color = vec3(1.0, 0.95, 0.86);
uniform sampler2D rumore : repeat_enable, filter_linear_mipmap;
uniform float quota = 0.0;
uniform float agitata = 1.0;
varying vec3 mondo;
varying float terra;
void vertex() {
	mondo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	terra = UV.x;
	VERTEX.y += sin(mondo.x * 0.8 + TIME * 1.1) * cos(mondo.z * 0.7 + TIME * 0.8) * 0.025 * agitata;
}
void fragment() {
	vec2 p = floor(mondo.xz * 25.0) / 25.0;
	float a = texture(rumore, p * 0.07 + vec2(TIME * 0.012, TIME * 0.008)).r;
	float b = texture(rumore, p * 0.13 - vec2(TIME * 0.015, -TIME * 0.01)).r;
	float prof = terra + quota + (a - 0.5) * 0.12;
	if (prof < 0.0) discard;
	vec3 n = normalize(vec3((a - 0.5) * 0.9, 1.0, (b - 0.5) * 0.9));
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	vec3 c = mix(basso, fondo, smoothstep(0.05, 1.6, prof));
	float rete = 1.0 - smoothstep(0.0, 0.05, abs(a - b));
	c += rete * 0.07 * (1.0 - smoothstep(0.3, 2.0, prof));
	float riva = smoothstep(0.11, 0.03, prof) + step(0.93, sin(prof * 22.0 - TIME * 1.6 + a * 5.0) * 0.5 + 0.5) * smoothstep(0.24, 0.08, prof) * 0.7;
	c = mix(c, cielo, clamp(fres * 0.85, 0.0, 0.8));
	ALBEDO = mix(c, schiuma, clamp(riva, 0.0, 0.85));
	EMISSION = c * 0.1 + cielo * fres * 0.18;
	ROUGHNESS = 0.18;
	SPECULAR = 0.6;
	ALPHA = clamp(0.55 + prof * 0.45 + riva * 0.3 + fres * 0.3, 0.0, 0.96);
}
