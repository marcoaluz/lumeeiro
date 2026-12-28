shader_type canvas_item;
// Três fundos falsos para provar a leitura das telas: 0 mata escura, 1 amanhecer, 2 combate em âmbar.
uniform int tipo = 0; uniform float asp = 1.7778;
float r2(vec2 q) { return fract(sin(dot(q, vec2(127.1, 311.7))) * 43758.5453); }
float ru(vec2 q) { vec2 i = floor(q); vec2 f = fract(q); f = f * f * (3.0 - 2.0 * f); return mix(mix(r2(i), r2(i + vec2(1.0, 0.0)), f.x), mix(r2(i + vec2(0.0, 1.0)), r2(i + vec2(1.0)), f.x), f.y); }
float fb(vec2 q) { return ru(q) * 0.5 + ru(q * 2.1) * 0.27 + ru(q * 4.3) * 0.15 + ru(q * 9.0) * 0.08; }
void fragment() {
	vec2 q = vec2(UV.x * asp, UV.y); vec3 c;
	vec3 ceu = tipo == 1 ? mix(vec3(1.0, 0.90, 0.68), vec3(0.72, 0.80, 0.66), UV.y) : (tipo == 2 ? vec3(0.05, 0.055, 0.03) : vec3(0.018, 0.055, 0.052)); c = ceu * (0.7 + 0.6 * fb(q * 2.0));
	for (int k = 0; k < 4; k++) { // troncos
		float f = float(k); float x = q.x * (1.6 + f * 0.5) + f * 5.3 + 0.05 * sin(q.y * 4.0 + f); float d = abs(fract(x) - 0.5 + (r2(vec2(floor(x), f)) - 0.5) * 0.5); float w = 0.06 + 0.10 * r2(vec2(floor(x), f + 3.0)); float m = smoothstep(w + 0.03 / (f + 1.0), w, d); vec3 t = ceu * (tipo == 1 ? 0.72 - f * 0.17 : 0.8 - f * 0.18) * (0.6 + 0.7 * fb(vec2(q.x * 22.0, q.y * 5.0) + f)); c = mix(c, t, m * 0.85);
	}
	float chao = smoothstep(0.68, 0.98, UV.y + 0.12 * fb(q * 5.0)); c = mix(c, (tipo == 1 ? vec3(0.34, 0.40, 0.20) : vec3(0.012, 0.03, 0.022)) * (0.4 + 1.2 * fb(q * 30.0)), chao);
	for (int i = 0; i < 26; i++) { vec2 p = vec2(r2(vec2(float(i), 1.0)) * asp, r2(vec2(float(i), 2.0))); float r = 0.008 + 0.03 * r2(vec2(float(i), 3.0)); float b = smoothstep(r, r * 0.86, distance(q, p)); c += b * 0.16 * (tipo == 1 ? vec3(0.4, 0.34, 0.2) : (i % 5 == 0 ? vec3(1.0, 0.6, 0.2) : vec3(0.15, 0.55, 0.45))); }
	if (tipo == 2) { float d = distance(q, vec2(asp * 0.5, 0.56)); c += vec3(1.0, 0.56, 0.17) * (0.10 / (0.05 + d * d * 2.4)) * (0.45 + 0.8 * fb(q * 6.0)) * 0.55; for (int i = 0; i < 40; i++) { vec2 p = vec2(asp * 0.5, 0.56) + (vec2(r2(vec2(float(i), 8.0)), r2(vec2(float(i), 9.0))) - 0.5) * vec2(1.3, 0.8); c += vec3(1.0, 0.7, 0.3) * 0.000018 / (0.000008 + dot(q - p, q - p)); } }
	if (tipo == 1) c += vec3(0.5, 0.36, 0.14) * smoothstep(0.55, 0.0, abs(fract((q.x + q.y * 0.6) * 1.7) - 0.5)) * (1.0 - UV.y) * 0.5;
	vec2 h = (q - vec2(asp * 0.5, 0.60)) * 9.0; float bes = smoothstep(1.0, 0.94, length(h / vec2(0.42, 0.62))); c = mix(c, vec3(0.03, 0.16, 0.11) + vec3(0.25, 0.5, 0.35) * smoothstep(0.4, -0.5, h.y), bes); if (tipo != 1) c += vec3(1.0, 0.6, 0.2) * 0.05 / (0.06 + dot(h - vec2(0.0, 0.8), h - vec2(0.0, 0.8)));
	COLOR = vec4(c, 1.0);
}
