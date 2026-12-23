shader_type sky;
uniform vec3 alto : source_color = vec3(0.2, 0.25, 0.5);
uniform vec3 mezzo : source_color = vec3(0.86, 0.45, 0.42);
uniform vec3 basso : source_color = vec3(1.0, 0.76, 0.42);
uniform vec3 sole_col : source_color = vec3(1.0, 0.9, 0.65);
uniform vec3 sole = vec3(-0.5, 0.12, -1.0);
uniform float stelle = 0.3;
uniform sampler2D rumore : repeat_enable, filter_linear;
void sky() {
	vec3 d = EYEDIR;
	float h = max(d.y, 0.0);
	vec3 c = mix(basso, mezzo, smoothstep(0.0, 0.2, h));
	c = mix(c, alto, smoothstep(0.14, 0.6, h));
	float s = max(dot(d, normalize(sole)), 0.0);
	c += sole_col * (pow(s, 12.0) * 0.35 + pow(s, 900.0) * 3.0);
	if (h > 0.01) {
		vec2 p = d.xz / (h + 0.12);
		float n = texture(rumore, p * vec2(0.035, 0.11) + TIME * 0.0006).r * 0.65 + texture(rumore, p * vec2(0.1, 0.27) - TIME * 0.0004).r * 0.35;
		float nube = smoothstep(0.5, 0.68, n) * smoothstep(0.01, 0.1, h);
		c = mix(c, mix(mezzo * 0.75, sole_col, smoothstep(0.62, 0.5, n) * 0.7 + pow(s, 4.0) * 0.4), nube * 0.7);
		vec2 g = floor(d.xz / (d.y + 0.5) * 160.0);
		float r = fract(sin(dot(g, vec2(12.9898, 78.233))) * 43758.5453);
		c += step(0.9965, r) * stelle * smoothstep(0.15, 0.5, h) * (0.6 + 0.4 * sin(TIME * 2.0 + r * 900.0));
	}
	COLOR = c;
}
