shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform vec4 tinta : source_color = vec4(1.0);
uniform float pieno = 0.25;
uniform float tratteggio = 0.0;
uniform float battito = 0.0;
void fragment() {
	vec2 q = abs(UV - 0.5) * 2.0;
	float m = max(q.x, q.y);
	float orlo = step(0.8, m) * step(m, 0.94);
	if (tratteggio > 0.5) orlo *= step(0.5, fract((UV.x + UV.y) * 4.0 + TIME * 0.5));
	float a = max(orlo, pieno * step(m, 0.94));
	ALBEDO = tinta.rgb;
	ALPHA = a * tinta.a * (1.0 - battito * (0.5 + 0.5 * sin(TIME * 5.0)) * 0.55);
}
