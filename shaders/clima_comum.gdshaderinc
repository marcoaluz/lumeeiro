// Copa da mata como um plano horizontal furado, a COPA_Y de altura: a mesma conta serve à sombra, ao céu, à poeira e aos feixes.
#define COPA_Y 88.0
#define COPA_TAM 190.0
uniform sampler2D copa_tex : filter_linear_mipmap, repeat_enable;
uniform sampler2D urutau_tex : filter_linear_mipmap, repeat_disable;
uniform float copa_corte = 0.36;                 // folhas com posto acima do corte somem: quanto menor, mais luz
uniform vec4 copa_abertas[8];                    // xz do furo no plano da copa, raio, força (clareiras e início)
uniform vec4 copa_ave = vec4(0.0, 0.0, 1.0, 0.0);  // xz do Urutau no plano da copa, envergadura/2, presença
uniform vec2 copa_ave_dir = vec2(0.0, 1.0);
uniform float copa_t = 0.0;
float copa_posto(vec2 q, float lod) {
	vec2 b = vec2(sin(copa_t * 0.31 + q.y * 0.05), cos(copa_t * 0.27 + q.x * 0.043)) * 0.55;
	return textureLod(copa_tex, (q + b) / COPA_TAM, lod).r;
}
float copa_corte_em(vec2 q) {
	float c = copa_corte;
	for (int i = 0; i < 6; i++) { vec4 a = copa_abertas[i]; if (a.w > 0.0) { float d = distance(q, a.xy) / a.z; c = min(c, mix(copa_corte, copa_corte * mix(0.24, 1.0, smoothstep(0.45, 1.35, d)), a.w)); } }
	return c;
}
float copa_ave_em(vec2 q) {
	if (copa_ave.w <= 0.001) return 0.0;
	vec2 d = (q - copa_ave.xy) / copa_ave.z; vec2 l = vec2(dot(d, vec2(-copa_ave_dir.y, copa_ave_dir.x)), -dot(d, copa_ave_dir));
	if (max(abs(l.x), abs(l.y)) > 1.0) return 0.0;
	return textureLod(urutau_tex, l * 0.5 + 0.5, 0.0).r * copa_ave.w;
}
vec2 copa_ponto(vec3 p, vec3 l) { return p.xz + l.xz * max(COPA_Y - p.y, 0.0) / max(l.y, 0.05); }
// 1 = o luar chega neste ponto; versão macia, sem os troncos
float copa_luz(vec3 p, vec3 l, float lod) { vec2 q = copa_ponto(p, l); float c = copa_corte_em(q); return smoothstep(c - 0.05, c + 0.05, copa_posto(q, lod)) * (1.0 - copa_ave_em(q)); }
