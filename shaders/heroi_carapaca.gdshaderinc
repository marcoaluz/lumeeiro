// casca do Lumeeiro: serve ao corpo (heroi_carapaca) e às peças da evolução (heroi_forma, com FORMA definido)
#ifndef LUME_NRM
#define LUME_NRM
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
#endif
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN (base negativa estoura em algumas placas)
#include "heroi_comum.gdshaderinc"
#include "heroi_luz.gdshaderinc"
uniform float racha = 0.0; uniform float dano = 0.0; uniform float luz = 1.0; uniform float nova = 0.0; uniform bool elitro = false; uniform float escala_poros = 2.5;
uniform sampler2D gravura : filter_linear_mipmap_anisotropic, repeat_enable; uniform int risco = 0; uniform float sol = 0.0; uniform float base_ouro = 0.0; uniform float fresca = 0.0; uniform float fio = 0.0; uniform float corta_chifre = 0.0; uniform float banho = 0.0; uniform vec3 tinta = vec3(1.0); uniform float tinta_k = 0.0; // cor do estilo de luta
uniform float rei = 0.0; // o Besouro Rei: o ouro sai do peito e toma o corpo inteiro
varying vec3 v_p; varying vec3 v_n;
#ifdef FORMA
// peça da evolução: CUSTOM0.xyz leva de volta à forma de nascença (escondida na casca), CUSTOM0.w é a hora de crescer, CUSTOM1.xyz a normal de lá
uniform float cresce = 1.0;
void vertex() { float k = clamp((cresce - CUSTOM0.w * 0.62) / 0.38, 0.0, 1.0); float s = k * k * (3.0 - 2.0 * k); s += 0.10 * sin(k * PI) * (1.0 - k); v_p = VERTEX; v_n = nrm(mix(CUSTOM1.xyz, NORMAL, clamp(s, 0.0, 1.0))); VERTEX += CUSTOM0.xyz * (1.0 - s); NORMAL = v_n; }
#else
void vertex() { v_p = VERTEX; v_n = NORMAL; }
#endif
const vec3 OURO = vec3(1.0, 0.60, 0.20);
// gravuras: 1 élitro (pela UV), 2 dorso (de cima), 3 arabesco pelos três lados, 4 faixas de membro. x = distância à linha (0,5 na beira), y = ordem em que acende
vec2 traco(vec3 p, vec3 n, vec3 w, vec2 uv) {
	if (risco == 1) return vec2(texture(gravura, uv).r, uv.x);
	if (risco == 2) { vec2 q = vec2(abs(p.x) / 0.36, (p.z + 0.36) / 0.5); float g = texture(gravura, q).g; return vec2(mix(0.0, g, smoothstep(0.10, 0.30, n.y) * step(q.x, 0.99) * step(0.02, q.y) * step(q.y, 0.98)), length(q - vec2(0.0, 0.43))); }
	if (risco == 4) { vec2 q = vec2(atan(p.z, p.x) * 0.1591549, p.y * 4.6); return vec2(texture(gravura, q).a, fract(-p.y * 4.0)); }
	vec3 q = vec3(abs(p.x), p.y, p.z) * 2.7; return vec2(texture(gravura, q.zy + 0.13).b * w.x + texture(gravura, q.xz + 0.31).b * w.y + texture(gravura, q.xy + 0.57).b * w.z, clamp(length(p) * 1.6, 0.0, 1.0));
}
bool colado(vec3 v, vec2 px) { return fract(52.9829189 * fract(dot(px, vec2(0.06711056, 0.00583715)))) < smoothstep(1.7, 0.7, length(v)); } // rente à câmera some em pontilhado: nunca tapa a tela
void fragment() {
	if (!IN_SHADOW_PASS && colado(VERTEX, FRAGCOORD.xy)) discard;
	if (corta_chifre > 0.5 && dot(v_p - vec3(0.0, 0.108, -0.312), vec3(0.0, 0.62, -0.785)) > 0.0) discard; // o chifre novo toma o lugar do velho
	vec3 n = nrm(v_n); vec3 w = pesos(n); float cav, rg; vec3 q = v_p * escala_poros; float dentro = elitro ? UV2.x : 0.0;
	vec3 nr = relevo(q, n, w, mix(0.70, 0.35, COLOR.b), cav, rg); float ao = COLOR.g * mix(cav, 1.0, 0.25); float couro = COLOR.b; float t = COLOR.r + 0.09 + (rg - 0.5) * 0.03;
	if (elitro && dentro < 0.5) { // carreiras de pontos ao longo das estrias
		vec2 e = vec2(UV.x * 46.0, (UV.y - 0.036) / 0.098); float k = floor(e.y); vec2 d = vec2(fract(e.x + k * 0.5) - 0.5, (fract(e.y) - 0.5) * 2.6); float r = length(d), aa = fwidth(UV.x * 46.0); float cova = smoothstep(0.34, 0.12, r) * step(0.0, k) * step(k, 7.0) * smoothstep(0.03, 0.10, UV.x) * smoothstep(0.96, 0.86, UV.x) * clamp(1.4 - aa * 2.0, 0.0, 1.0);
		vec2 inc = d / max(r, 0.001) * smoothstep(0.0, 0.2, r) * cova; nr = nrm(nr + 0.55 * (vec3(0.0, 0.0, 1.0) * inc.x + nrm(cross(n, vec3(0.0, 0.0, 1.0)) + 0.0001) * inc.y)); ao *= 1.0 - 0.55 * cova; t += 0.14 * cova; }
	float brasa = 0.0;
	if (racha > 0.01) { vec4 c = tri(racha_tex, q * 0.42, w); float s = smoothstep(c.g - 0.05, c.g + 0.12, racha * 1.05); float g = 1.0 - smoothstep(0.03, 0.13 + 0.10 * s, c.r); float fi = (1.0 - smoothstep(0.05, 0.22, c.b)) * smoothstep(0.55, 1.0, racha); float r = max(g, fi * 0.7) * s; ao *= 1.0 - 0.85 * r; couro = mix(couro, 1.0, r); brasa = smoothstep(0.55, 1.0, r) * (0.25 + 0.75 * luz) * (1.0 - couro * 0.0); t -= 0.10 * s * smoothstep(0.5, 0.2, c.r); }
	mat3 m = mat3(VIEW_MATRIX) * mat3(MODEL_MATRIX); NORMAL = nrm(m * nr); vec3 nl = nrm(m * n); float c = clamp(dot(nrm(mix(NORMAL, nl, 0.82)), VIEW), 0.0, 1.0);
	vec3 f = cor_pelicula(c, t); vec3 cou = mix(vec3(0.020, 0.014, 0.011), vec3(0.15, 0.062, 0.020), dentro); float ouro = smoothstep(0.58, 0.85, COLOR.a) * 0.35; f = mix(f, vec3(0.95, 0.60, 0.30), ouro * (1.0 - couro));
	if (tinta_k > 0.001) { float lz = dot(f, vec3(0.3, 0.5, 0.2)); f = mix(f, tinta * (lz * 1.9 + 0.06) + vec3(lz) * 0.10, 0.92 * tinta_k * (1.0 - couro)); }
	float ouro_l = 0.0, ouro_o = 0.0, eb = 0.0, metal = 0.0; // metal: quanto deste ponto é ouro
	float rk = rei > 0.001 ? smoothstep(0.0, 0.30, rei * 1.35 - clamp(length(v_p) * 1.5, 0.0, 1.0) - 0.05 * (rg - 0.5)) : 0.0;
	#ifdef FORMA
	float mo = clamp(max(sol, base_ouro), 0.0, 1.0); metal = mo * 0.94 * (1.0 - couro);
	#else
	if (sol > 0.001) metal = sol * 0.92 * smoothstep(0.60, 0.76, COLOR.a) * (1.0 - couro); // no corpo, só as quinas douram: a cor de besouro continua
	#endif
	if (sol > 0.001 && risco > 0) { vec2 g = traco(v_p, n, w, UV); float aa = fwidth(g.x) * 0.8 + 0.004; ouro_o = g.y; float vem = smoothstep(ouro_o * 0.62, ouro_o * 0.62 + 0.34, sol); eb = smoothstep(0.24, 0.5, g.x) * vem; ouro_l = smoothstep(0.5 - aa, 0.5 + aa, g.x) * vem; vec2 dg = vec2(dFdx(g.x), dFdy(g.x)) / max(aa, 0.004) * 0.30 * (eb - ouro_l * 0.4) * vem; NORMAL = nrm(NORMAL + vec3(-dg.x, dg.y, 0.0)); ao *= 1.0 - 0.45 * eb * (1.0 - ouro_l); metal = max(metal, ouro_l * 0.9); }
	if (rk > 0.0) { metal = max(metal, rk * 0.96 * (1.0 - couro)); cou = mix(cou, vec3(0.30, 0.13, 0.03), rk); }
	f = mix(f, OURO * (0.50 + 0.55 * c), metal);
	if (fresca > 0.001) { f = mix(f, vec3(1.0, 0.80, 0.52), fresca * 0.85); couro *= 1.0 - fresca * 0.6; }
	float rug = mix(0.17 + 0.16 * rg + 0.10 * (1.0 - cav), 0.52, couro); vec3 rw = mat3(INV_VIEW_MATRIX) * reflect(-VIEW, NORMAL); float fr = potz(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 5.0);
	ALBEDO = mix(f * 0.80, cou, couro); METALLIC = mix(0.96, 0.0, couro); ROUGHNESS = rug; SPECULAR = 0.5; AO = ao; AO_LIGHT_AFFECT = 0.65; CLEARCOAT = 0.55 * (1.0 - couro); CLEARCOAT_ROUGHNESS = 0.12;
	float hor = clamp(1.0 + dot(rw, mat3(INV_VIEW_MATRIX) * nl), 0.0, 1.0); hor *= hor;
	vec3 e = mata_em_volta(rw, rug * 0.85) * mix(f, vec3(0.05), couro) * mix(1.0, 0.6, couro) + mata_em_volta(rw, 0.10) * (0.035 + 0.55 * fr) * (1.0 - 0.7 * couro);
	if (fresca > 0.001) e = mix(e, dot(e, vec3(0.3, 0.5, 0.2)) * vec3(2.2, 1.35, 0.62) + vec3(0.10, 0.045, 0.012), fresca * 0.85);
	e = mix(e, dot(e, vec3(0.3, 0.5, 0.2)) * vec3(2.9, 1.42, 0.36) + vec3(1.0, 0.42, 0.06) * (0.035 + 0.05 * potz(1.0 - c, 1.5)) * (0.4 + 0.6 * luz), metal); // ouro devolve a mata em tom quente, senão fica cáqui
	EMISSION = e * ao * hor + vec3(1.0, 0.24, 0.012) * brasa * 1.3 + vec3(1.0, 0.72, 0.38) * dano * (0.35 + 1.6 * potz(1.0 - c, 2.0)) + f * nova * 0.5 * potz(1.0 - c, 1.5);
	if (sol > 0.001) { float pu = 0.78 + 0.22 * sin(TIME * 1.7 - ouro_o * 7.0); EMISSION += mix(vec3(1.0, 0.30, 0.03), vec3(1.0, 0.66, 0.24), ouro_l) * (ouro_l * 1.9 + eb * eb * 0.10) * pu * (0.22 + 0.78 * luz) * (1.0 + nova); }
	#ifdef FORMA
	float fi_ = UV2.x * fio; if (fi_ > 0.001) { float on = 0.62 + 0.38 * sin(TIME * 2.6 - UV2.y * 11.0); EMISSION += mix(vec3(1.0, 0.24, 0.02), vec3(1.0, 0.60, 0.17), smoothstep(0.45, 0.95, UV2.x)) * potz(fi_, 1.6) * (0.5 + 2.3 * on) * (0.20 + 0.80 * luz) * (1.0 + 1.5 * nova); }
	EMISSION += vec3(1.0, 0.42, 0.07) * banho * luz * (0.03 + 0.30 * potz(1.0 - c, 2.2)) * ao;
	#endif
	if (fresca > 0.001) EMISSION += vec3(1.0, 0.62, 0.26) * fresca * (0.10 + 0.9 * potz(1.0 - c, 2.0));
	if (rk > 0.0) { float beira = rk * (1.0 - rk) * 4.0; EMISSION += (vec3(1.0, 0.52, 0.13) * rk * (0.05 + 0.55 * potz(1.0 - c, 2.4)) * (0.35 + 0.65 * luz) + vec3(1.0, 0.70, 0.30) * beira * 1.6 * float(rei < 0.995)) * ao; }
	EMISSION += tinta * tinta_k * (1.0 - rk) * 0.10 * potz(1.0 - c, 2.2) * (1.0 - couro) * ao; EMISSION = clareia(EMISSION, v_p * escala_poros * 0.42, w, c);
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
