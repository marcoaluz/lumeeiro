shader_type spatial;
#ifndef LUME_NRM
#define LUME_NRM
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
#endif
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN (base negativa estoura em algumas placas)
#include "heroi_comum.gdshaderinc"
#include "heroi_luz.gdshaderinc"
uniform sampler2D ruido : filter_linear_mipmap, repeat_enable;
uniform float forma = 0.0; uniform float luz = 1.0; uniform float lume = 1.0; uniform float nova = 0.0; uniform float dano = 0.0; uniform float pulso = 0.0; uniform float racha = 0.0;
varying vec3 v_p; varying vec3 v_n;
void vertex() { v_p = VERTEX; v_n = NORMAL; float inc = luz * 0.02 + nova * 0.10; VERTEX += NORMAL * inc * smoothstep(0.35, 0.7, UV.x) * 0.12 * (1.0 + 0.5 * sin(pulso)); }
bool colado(vec3 v, vec2 px) { return fract(52.9829189 * fract(dot(px, vec2(0.06711056, 0.00583715)))) < smoothstep(1.7, 0.7, length(v)); } // rente à câmera some em pontilhado: nunca tapa a tela
void fragment() {
	if (!IN_SHADOW_PASS && colado(VERTEX, FRAGCOORD.xy)) discard;
	float seg = UV.x * 7.0, s = fract(seg), id = floor(seg); float topo = cos(UV.y * TAU); vec3 n = nrm(v_n); vec3 w = pesos(n); float cav, rg; vec3 nr = relevo(v_p * 4.2, n, w, 0.55, cav, rg); mat3 m = mat3(VIEW_MATRIX) * mat3(MODEL_MATRIX); NORMAL = nrm(m * nr); float c = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float vidro = clamp(smoothstep(1.95, 2.45, seg) + smoothstep(0.12, -0.30, topo) * smoothstep(0.9, 1.9, seg), 0.0, 1.0) * smoothstep(0.985, 0.90, UV.x); // âmbar nos últimos anéis e em todo o ventre
	float junta = 1.0 - smoothstep(0.02, 0.13, min(s, 1.0 - s)); float placa = 1.0 - vidro;
	vec2 q = vec2(UV.x * 2.2, UV.y * 3.0); float n1 = texture(ruido, q + vec2(TIME * 0.018, 0.0)).r, n2 = texture(ruido, q * 2.3 - vec2(TIME * 0.026, 0.01)).g; float gran = texture(ruido, v_p.xz * 9.0 + v_p.y * 5.0).b;
	float corpo = potz(c, 1.15); float nucleo = smoothstep(0.34, 1.00, corpo * (0.75 + 0.5 * n1) + 0.18 * n2); float onda = 0.86 + 0.14 * sin(pulso - UV.x * 7.0);
	vec3 ambar = mix(vec3(0.70, 0.065, 0.0), vec3(1.0, 0.30, 0.012), smoothstep(0.05, 0.6, corpo)); ambar = mix(ambar, vec3(1.0, 0.56, 0.085), nucleo * 0.8);
	float dens = mix(0.22, 1.0, smoothstep(0.0, 0.45, s)) * (0.90 + 0.20 * gran) * mix(1.0, 0.42, junta); float acesa = luz * onda * (0.30 + 0.70 * lume);
	vec3 e = ambar * acesa * vidro * dens * (0.95 + 2.7 * nucleo); e += vec3(1.0, 0.26, 0.01) * placa * junta * acesa * 0.9 * smoothstep(0.02, 0.15, UV.x); e += vec3(1.0, 0.62, 0.22) * nova * vidro * 4.0; e += vec3(0.30, 0.55, 0.20) * vidro * (1.0 - luz) * 0.012;
	if (forma > 0.001) { // lanterna evoluída: filamentos no fundo do vidro e miolo de ouro claro
		vec3 vd = transpose(m) * VIEW; vec3 fundo = v_p - vd * 0.035 / max(c, 0.35); vec4 fi = tri(racha_tex, fundo * 2.3 + vec3(0.0, 0.0, TIME * 0.006), w); float ve = potz(1.0 - fi.r, 2.0) + 0.5 * potz(1.0 - fi.b, 3.0); float on = 0.55 + 0.45 * sin(pulso * 1.3 - UV.x * 16.0 + fi.g * 6.0);
		e *= 1.0 - 0.22 * forma * (1.0 - nucleo); e += (vec3(1.0, 0.62, 0.20) * ve * on * 1.5 + vec3(1.0, 0.62, 0.20) * nucleo * 0.5) * forma * acesa * vidro * (1.0 - 0.6 * junta); }
	float t = 0.42 + 0.35 * s; vec3 f = cor_pelicula(c, t); float rug = mix(0.26 + 0.2 * rg, 0.20, vidro); vec3 rw = mat3(INV_VIEW_MATRIX) * reflect(-VIEW, NORMAL); vec3 cera = mix(vec3(0.13, 0.040, 0.004), vec3(0.27, 0.105, 0.012), gran);
	ALBEDO = mix(f * 0.55, cera, vidro); METALLIC = 0.9 * placa * (1.0 - junta); ROUGHNESS = rug; AO = COLOR.g; AO_LIGHT_AFFECT = 0.7; CLEARCOAT = 0.7; CLEARCOAT_ROUGHNESS = 0.09;
	EMISSION = e + mata_em_volta(rw, rug) * mix(f * 0.8, vec3(0.02 + 0.35 * potz(1.0 - c, 4.0)), vidro) * COLOR.g + vec3(1.0, 0.7, 0.4) * dano * potz(1.0 - c, 2.0);
	EMISSION = clareia(EMISSION, v_p * 1.05, w, c);
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
