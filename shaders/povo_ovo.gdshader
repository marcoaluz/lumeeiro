shader_type spatial;
render_mode cull_disabled;
// ovo de âmbar leitoso: racha com luz (k até 0,5), abre em seis pétalas e perde o alto (0,5 a 1). Lá dentro, a sombra do filhote se mexe
#ifndef LUME_NRM
#define LUME_NRM
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
#endif
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN (base negativa estoura em algumas placas)
#include "heroi_comum.gdshaderinc"
uniform sampler2D ruido : filter_linear_mipmap, repeat_enable; uniform float k = 0.0; uniform float luz = 0.0; uniform float relogio = 0.0; const float PET = 6.0;
varying vec3 v_p; varying vec3 v_n; varying float v_u;
void vertex() {
	v_p = VERTEX; v_n = NORMAL; float ab = smoothstep(0.5, 1.0, k); float u = UV.x; v_u = u; // u: 0 embaixo, 1 no alto
	if (ab > 0.0) { float id = floor(UV.y * PET); float a = (id + 0.5) / PET * TAU; vec3 fora = vec3(sin(a), 0.0, cos(a)); float base = 0.42; float t = max(u - base, 0.0) / (1.0 - base); vec3 dob = vec3(fora.x * 0.40, 0.12 + 1.2 * 0.40, fora.z * 0.40); float an = ab * (0.95 + 0.25 * sin(id * 2.7)) * smoothstep(0.0, 0.35, t) * (0.6 + 0.6 * t); vec3 l = VERTEX - dob; float r = dot(l, fora), y = l.y; vec3 lat = l - fora * r - vec3(0.0, y, 0.0); float s = sin(an), c = cos(an); if (t > 0.0) { VERTEX = dob + lat * (1.0 - 0.15 * ab) + fora * (r * c + y * s) + vec3(0.0, y * c - r * s, 0.0); vec3 n = NORMAL; float nr = dot(n, fora), ny = n.y; NORMAL = n - fora * nr - vec3(0.0, ny, 0.0) + fora * (nr * c + ny * s) + vec3(0.0, ny * c - nr * s, 0.0); } }
	VERTEX += vec3(sin(relogio * 31.0), 0.0, cos(relogio * 27.0)) * 0.006 * smoothstep(0.1, 0.5, k) * step(k, 0.5) * v_u * step(0.6, fract(relogio * 0.7));
}
float vulto(vec3 o, vec3 d, vec3 c, float r) { vec3 l = c - o; float t = max(dot(l, d), 0.0); return smoothstep(r * 1.45, r * 0.75, length(l - d * t)); }
void fragment() {
	float ab = smoothstep(0.5, 1.0, k); float g = texture(ruido, vec2(UV.y * 3.0, UV.x * 2.0)).g; if (ab > 0.0) { float some = smoothstep(0.40, 1.0, ab) * 0.62; if (v_u > 1.02 - some + (g - 0.5) * 0.16) discard; float gomo = abs(fract(UV.y * PET) - 0.5) * 2.0; if (v_u > 0.44 && gomo > 1.0 - 0.10 * ab * smoothstep(0.44, 0.8, v_u) - 0.03 * g) discard; }
	vec3 n = nrm(v_n), w = pesos(n); float cav, rg; vec3 nr = relevo(v_p * 1.3, n, w, 0.14, cav, rg); vec3 N = FRONT_FACING ? NORMAL : -NORMAL; NORMAL = nrm(N + mat3(VIEW_MATRIX) * mat3(MODEL_MATRIX) * (nr - n)); float c = clamp(dot(NORMAL, VIEW), 0.0, 1.0); vec3 rw = mat3(INV_VIEW_MATRIX) * reflect(-VIEW, NORMAL);
	// rachas: linhas finas por toda a casca e as seis costuras das pétalas
	vec4 r = tri(racha_tex, v_p * 0.55, w); float q = smoothstep(0.02, 0.5, k); float vem = smoothstep(r.g - 0.10, r.g + 0.10, q * 1.15); float ra = (1.0 - smoothstep(0.02, 0.12 + 0.10 * q, r.r)) * vem; float cost = (1.0 - smoothstep(0.0, 0.035, 0.5 - abs(fract(UV.y * PET + 0.05 * (g - 0.5)) - 0.5))) * smoothstep(0.35, 0.55, v_u) * smoothstep(0.55, 1.0, q); ra = max(ra, cost);
	// o filhote encolhido lá dentro: cabeça, corpo, chifrinho e pernas, mexendo
	vec3 o = v_p, d = -nrm((inverse(MODEL_MATRIX) * INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz); float t = relogio; vec3 cen = vec3(0.03 * sin(t * 1.3), 0.02 * sin(t * 2.1), 0.03 * cos(t * 1.1)); float chuta = potz(max(sin(t * 0.9), 0.0), 8.0) * 0.06; float vu = max(vulto(o, d, vec3(0.02, 0.66, -0.06) + cen * 1.6, 0.175), vulto(o, d, vec3(-0.02, 0.42, 0.05) + cen, 0.19)); vu = max(vu, vulto(o, d, vec3(0.05, 0.86, -0.12) + cen * 2.0, 0.045)); for (int i = 0; i < 4; i++) { float a = float(i) * 1.6 + 0.6 * sin(t * 1.7 + float(i)); vu = max(vu, 0.85 * vulto(o, d, vec3(cos(a) * (0.20 + chuta), 0.42 + 0.08 * sin(t * 2.3 + float(i) * 2.0), sin(a) * (0.20 + chuta)) + cen, 0.042)); } vu *= (1.0 - ab) * smoothstep(0.03, 0.35, luz);
	float nuv = texture(ruido, v_p.xy * 0.8 + v_p.z * 0.6).r; vec3 leite = mix(vec3(0.62, 0.36, 0.13), vec3(0.88, 0.70, 0.42), nuv); leite = mix(leite, vec3(0.45, 0.17, 0.03), smoothstep(0.35, 0.0, v_u) * 0.6); if (!FRONT_FACING) leite *= vec3(0.95, 0.75, 0.50);
	float dentro = luz * (0.92 + 0.08 * sin(t * 2.2)); vec3 brilha = mix(vec3(1.0, 0.24, 0.020), vec3(1.0, 0.44, 0.085), potz(c, 1.5) * (0.6 + 0.5 * nuv)) * dentro * (0.16 + 0.62 * potz(c, 1.2)) * mix(1.0, 0.06, vu); brilha *= 1.0 - 0.75 * ab;
	leite *= mix(0.62, 0.34, vu); ALBEDO = mix(leite, leite * 0.4, ra); ROUGHNESS = 0.26 + 0.2 * rg; SPECULAR = 0.5; CLEARCOAT = 0.7; CLEARCOAT_ROUGHNESS = 0.10; AO = COLOR.g; AO_LIGHT_AFFECT = 0.5; BACKLIGHT = leite * 0.35; float escapa = step(k, 0.999) * (1.0 - 0.7 * ab);
	EMISSION = brilha + vec3(1.0, 0.66, 0.24) * ra * (0.4 + 1.9 * q) * (0.35 + 0.65 * luz) * escapa + vec3(1.0, 0.40, 0.07) * (1.0 - r.r) * vem * 0.22 * q * escapa + mata_em_volta(rw, 0.15) * (0.05 + 0.5 * potz(1.0 - c, 4.0)) + leite * vec3(0.05, 0.07, 0.07) + (FRONT_FACING ? vec3(0.0) : vec3(1.0, 0.45, 0.10) * luz * ab * 0.30);
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
