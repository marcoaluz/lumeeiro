shader_type spatial;
// Lumeeiro em âmbar: a luz do peito e a da lanterna já vêm medidas por vértice (quanto âmbar elas atravessam até a superfície); aqui elas ganham cor, bolhas e brilho
#ifndef LUME_NRM
#define LUME_NRM
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
#endif
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN (base negativa estoura em algumas placas)
#include "heroi_comum.gdshaderinc"
uniform sampler2D ruido : filter_linear_mipmap, repeat_enable; uniform sampler2D musgo_c : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float acende = 0.0; uniform float floresce = 0.0; uniform float relogio = 0.0;
varying vec3 v_p; varying vec3 v_n;
void vertex() { v_p = VERTEX; v_n = NORMAL; }
vec3 h3(vec3 p) { p = vec3(dot(p, vec3(127.1, 311.7, 74.7)), dot(p, vec3(269.5, 183.3, 246.1)), dot(p, vec3(113.5, 271.9, 124.6))); return fract(sin(p) * 43758.5453); }
// bolhas presas na resina: anel claro, miolo escuro e um pingo de luz. x = brilho, y = sombra
vec2 bolha(vec3 p, vec3 vd, float cel) { vec3 q = p / cel, i = floor(q); vec3 h = h3(i); vec3 c = i + 0.3 + 0.4 * h; float r = 0.05 + 0.20 * h.z * h.x; vec3 l = q - c; float t = dot(l, vd); float d = length(l - vd * t) / r; float tem = step(0.52, h.y); return tem * vec2(smoothstep(1.05, 0.90, d) * smoothstep(0.60, 0.95, d) + 1.3 * smoothstep(0.30, 0.05, length(l - vd * t - vec3(-0.35, 0.4, 0.2) * r) / r), smoothstep(1.0, 0.8, d)); }
void fragment() {
	vec3 n = nrm(v_n); vec3 w = pesos(n); float cav, rg; vec3 nr = relevo(v_p * 0.42, n, w, 0.16, cav, rg); mat3 m = mat3(VIEW_MATRIX) * mat3(MODEL_MATRIX); NORMAL = nrm(m * nr); float c = clamp(dot(NORMAL, VIEW), 0.0, 1.0); vec3 vd = nrm(transpose(m) * VIEW); float fino = COLOR.b, ao = COLOR.g;
	// por dentro: nuvens da resina, lâminas de fratura e bolhas em duas camadas
	vec3 rf = refract(-vd, n, 0.645); vec3 p1 = v_p + rf * 0.22, p2 = v_p + rf * 0.62; float nu = texture(ruido, p1.xy * 0.13 + p1.z * 0.09).r * 0.6 + texture(ruido, p2.zy * 0.21 + p2.x * 0.12).g * 0.4; vec2 b = bolha(p1, vd, 0.55) + 0.6 * bolha(p2 + 7.3, vd, 0.95) + 0.5 * bolha(p1 * 1.7 + 3.1, vd, 0.42); vec4 fr_ = tri(racha_tex, p2 * 0.085, w); float lam = (1.0 - smoothstep(0.02, 0.20, fr_.r)) * smoothstep(0.45, 0.75, fr_.g) * (0.3 + 0.7 * potz(clamp(dot(nrm(h3(floor(p2 * 0.8)) - 0.5), vd), 0.0, 1.0), 3.0));
	float onda = smoothstep(UV.y * 0.85, UV.y * 0.85 + 0.22, acende * 1.10); float bate = 0.93 + 0.07 * sin(relogio * 1.5 - UV.y * 4.0) ; float peito = COLOR.r * onda * bate; float mao = UV.x * smoothstep(0.55, 0.95, acende) * (0.95 + 0.05 * sin(relogio * 5.1));
	float turvo = 0.62 + 0.76 * nu; vec3 l1 = vec3(pow(max(peito, 0.00001), 1.60), pow(max(peito, 0.00001), 2.70), pow(max(peito, 0.00001), 4.50)) * vec3(2.9, 1.9, 0.90); vec3 l2 = vec3(pow(max(mao, 0.00001), 0.95), pow(max(mao, 0.00001), 1.45), pow(max(mao, 0.00001), 2.4)) * vec3(1.3, 0.62, 0.20); vec3 dentro = (l1 * 1.05 + l2 * 0.75) * turvo * (1.0 + 0.9 * b.x - 0.35 * b.y + 0.9 * lam) * (0.50 + 0.50 * c) * mix(0.35, 1.0, ao);
	// o âmbar sem luz própria: mel escuro, claro onde é fino, a mata refratada dentro
	vec3 mel = mix(vec3(0.115, 0.026, 0.0025), vec3(0.72, 0.27, 0.032), smoothstep(0.05, 0.85, fino)) * (0.7 + 0.6 * nu); mel = mix(mel, mel * vec3(1.5, 1.3, 1.0) + 0.01, clamp(b.x * 0.5 + lam * 0.5, 0.0, 1.0)); vec3 rw = mat3(INV_VIEW_MATRIX) * reflect(-VIEW, NORMAL); vec3 rt = mat3(MODEL_MATRIX) * rf; float fr = 0.045 + 0.75 * potz(1.0 - c, 5.0);
	vec3 traz = mata_em_volta(nrm(rt), 0.42) * mix(vec3(0.20, 0.035, 0.002), vec3(0.95, 0.46, 0.10), fino) * (0.35 + 0.65 * fino) * (1.0 + 1.2 * b.x + lam);
	float mus = 0.0; vec3 mc = vec3(0.0); if (floresce > 0.01) { mc = texture(musgo_c, v_p.xz * 0.22 + v_p.y * 0.1).rgb; mus = smoothstep(0.62, 0.95, n.y + 0.5 * (nu - 0.5) + 0.35 * (mc.g - 0.3)) * smoothstep(0.75, 0.35, ao + 0.25 * nu) * floresce; }
	ALBEDO = mix(mel, mc, mus); METALLIC = 0.0; ROUGHNESS = mix(0.13 + 0.16 * rg + 0.10 * (1.0 - cav), 0.85, mus); SPECULAR = 0.55; CLEARCOAT = 0.9 * (1.0 - mus); CLEARCOAT_ROUGHNESS = 0.05; AO = ao; AO_LIGHT_AFFECT = 0.45; BACKLIGHT = vec3(0.95, 0.40, 0.055) * fino * (0.55 + 0.45 * nu) * (1.0 - mus);
	EMISSION = (dentro + traz * mix(0.55, 1.0, ao)) * (1.0 - 0.85 * mus) + mata_em_volta(rw, 0.10 + 0.2 * rg) * fr * ao * (1.0 - mus) + vec3(1.0, 0.42, 0.06) * 0.16 * potz(1.0 - c, 2.5) * fino * (0.4 + 0.6 * acende) + vec3(0.62, 0.17, 0.012) * fino * onda * (0.10 + 0.22 * nu) * bate;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
