shader_type spatial;
render_mode cull_back;
#ifndef LUME_NRM
#define LUME_NRM
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
#endif
// O mar de copas visto de cima: cada célula é a cabeça arredondada de uma árvore; ao longe viram colinas na névoa do amanhecer.
uniform sampler2D ruido_t : repeat_enable, filter_linear_mipmap;
varying vec3 w; varying float topo; varying float tom;
vec2 h2(vec2 p) { vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973)); q += dot(q, q.yzx + 33.33); return fract((q.xx + q.yz) * q.zy); }
vec3 copas(vec2 p) { // altura, quão perto do topo da árvore, tom da árvore
	float a = 0.0, k = 0.0, t = 0.0; vec2 c = p / 25.0; vec2 i = floor(c);
	for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) { vec2 g = i + vec2(float(x), float(y)); vec2 r = h2(g); vec2 o = g + 0.2 + 0.6 * r; float d = length(c - o) / (0.62 + 0.40 * r.y); float h = sqrt(max(0.0, 1.0 - d * d)) * (9.0 + 11.0 * r.x) + 3.0 * r.y; if (h > a) { a = h; k = 1.0 - d; t = r.x * 0.6 + r.y * 0.4; } }
	float mor = textureLod(ruido_t, p * 0.0011, 0.0).r * 46.0 * smoothstep(120.0, 700.0, length(p));
	float fo = textureLod(ruido_t, p * 0.045, 0.0).g * 3.4 + textureLod(ruido_t, p * 0.16, 0.0).b * 1.3;
	return vec3(a + mor + fo, k, t);
}
void vertex() {
	vec2 p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz; vec3 c = copas(p); float e = 1.6; float ax = copas(p + vec2(e, 0.0)).x, az = copas(p + vec2(0.0, e)).x;
	VERTEX.y += c.x; topo = c.y; tom = c.z; NORMAL = nrm(vec3(c.x - ax, e, c.x - az)); w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	float rb = length(w.xz); if (rb < 42.0 + 7.0 * texture(ruido_t, w.xz * 0.02).r) discard; // a passagem junto da Árvore-Mãe
	vec4 a = texture(ruido_t, w.xz * 0.11 + w.y * 0.03); vec4 b = texture(ruido_t, w.xz * 0.37 + w.y * 0.09); vec4 d = texture(ruido_t, w.xz * 1.15 + w.y * 0.31); float fo = a.g * 0.42 + b.r * 0.33 + d.g * 0.25;
	vec3 c = mix(vec3(0.045, 0.105, 0.032), vec3(0.12, 0.20, 0.045), tom); c = mix(c, vec3(0.30, 0.20, 0.05), step(0.90, tom) * 0.7); c = mix(c, vec3(0.34, 0.18, 0.30), step(tom, 0.10) * 0.55);
	c *= mix(0.25, 1.35, smoothstep(0.30, 0.72, fo)) * mix(0.45, 1.1, smoothstep(0.0, 0.5, topo));
	ALBEDO = c; ROUGHNESS = 0.78; SPECULAR = 0.25; BACKLIGHT = c * 1.2; vec3 n = NORMAL + (VIEW_MATRIX * vec4((a.b - 0.5) * 1.5, 0.0, (b.g - 0.5) * 1.2 + (d.b - 0.5) * 1.6, 0.0)).xyz; NORMAL = nrm(n); AO = mix(0.35, 1.0, smoothstep(0.0, 0.6, topo) * smoothstep(0.2, 0.6, fo));
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
