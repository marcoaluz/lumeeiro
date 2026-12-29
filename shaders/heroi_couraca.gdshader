shader_type spatial;
render_mode cull_disabled;
// a carapaça de cada besouro (Aríete, Muralha, Vendaval, Farol): forma e pele do Meshy, com a luz, a troca de casca e o ouro do Rei do resto do corpo
#ifndef LUME_NRM
#define LUME_NRM
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
#endif
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); }
#include "heroi_comum.gdshaderinc"
#include "heroi_luz.gdshaderinc"
uniform sampler2D cor : source_color, filter_linear_mipmap_anisotropic, repeat_disable; uniform sampler2D rel : hint_default_white, filter_linear_mipmap_anisotropic, repeat_disable; uniform sampler2D sup : filter_linear_mipmap_anisotropic, repeat_disable;
uniform float cresce = 0.0; uniform float racha = 0.0; uniform float dano = 0.0; uniform float luz = 1.0; uniform float nova = 0.0; uniform float fresca = 0.0; uniform float rei = 0.0; uniform float mestre = 0.0; uniform float forca = 0.0; // forca: o que o estilo acumula (embalo, guarda, vento, mira)
uniform vec3 brasa_cor = vec3(1.0, 0.4, 0.08); uniform float brasa_k = 1.0; uniform float brilho = 1.0; uniform float furta = 0.0; uniform float ganho = 1.0; // furta: quanto a cor muda com o ângulo
varying float v_o; varying vec3 v_p; varying vec3 v_n;
bool colado(vec3 v, vec2 px) { return fract(52.9829189 * fract(dot(px, vec2(0.06711056, 0.00583715)))) < smoothstep(1.7, 0.7, length(v)); } // rente à câmera some em pontilhado: nunca tapa a tela
void vertex() { v_o = UV2.x; v_p = VERTEX; v_n = NORMAL; float s = smoothstep(0.0, 0.22, cresce * 1.25 - v_o); VERTEX -= NORMAL * 0.035 * (1.0 - s); }
void fragment() {
	if (!IN_SHADOW_PASS && colado(VERTEX, FRAGCOORD.xy)) discard;
	float sobe = cresce * 1.25 - v_o; if (sobe < 0.0) discard;
	vec3 n = nrm(NORMAL); if (!FRONT_FACING) n = -n;
	vec4 t = texture(cor, UV); vec4 m = texture(sup, UV); vec3 nt = texture(rel, UV).xyz * 2.0 - 1.0;
	vec3 q1 = dFdx(VERTEX), q2 = dFdy(VERTEX); vec2 s1 = dFdx(UV), s2 = dFdy(UV); vec3 a = cross(q2, n), b = cross(n, q1); vec3 T = a * s1.x + b * s2.x, B = a * s1.y + b * s2.y; float e2 = max(max(dot(T, T), dot(B, B)), 1e-20); float inv = inversesqrt(e2); // sem tangente guardada: sai da própria tela
	if (dot(s1, s1) + dot(s2, s2) < 0.02) n = nrm(mix(n, nrm(T * inv * nt.x + B * inv * nt.y + n * max(nt.z, 0.2)), 0.9));
	NORMAL = n; float c = clamp(dot(n, VIEW), 0.0, 1.0); vec3 rw = mat3(INV_VIEW_MATRIX) * reflect(-VIEW, n); float dentro = FRONT_FACING ? 0.0 : 1.0;
	vec3 f = min(t.rgb * ganho, vec3(1.0)); if (furta > 0.001) { vec3 p = cor_pelicula(c, 0.30 + 0.25 * v_o); f = mix(f, f * 0.55 + p * dot(f, vec3(0.3, 0.5, 0.2)) * 1.6, furta * potz(1.0 - c, 1.2)); }
	float metal = clamp(m.b, 0.0, 1.0), rug = clamp(m.g, 0.12, 1.0), ace = m.r, ao = 1.0, quente = 0.0;
	if (racha > 0.01) { vec3 w = pesos(v_n); vec4 k = tri(racha_tex, v_p * 1.05, w); float s = smoothstep(k.g - 0.05, k.g + 0.12, racha * 1.05); float g = (1.0 - smoothstep(0.03, 0.13 + 0.10 * s, k.r)) * s; ao *= 1.0 - 0.85 * g; quente = smoothstep(0.55, 1.0, g) * (0.25 + 0.75 * luz); }
	float rk = rei > 0.001 ? smoothstep(0.0, 0.30, rei * 1.35 - v_o - 0.05) : 0.0; float claro = dot(f, vec3(0.3, 0.5, 0.2));
	f = mix(f, vec3(1.0, 0.60, 0.20) * (0.35 + 1.1 * claro), rk * 0.92); metal = mix(metal, 0.95, rk); rug = mix(rug, 0.28, rk * 0.7);
	f = mix(f, vec3(0.11, 0.055, 0.022) * (0.5 + claro), dentro); metal *= 1.0 - dentro; rug = mix(rug, 0.6, dentro); ace *= 1.0 - dentro;
	if (fresca > 0.001) f = mix(f, vec3(1.0, 0.80, 0.52), fresca * 0.7 * (1.0 - dentro));
	float fr = potz(1.0 - c, 5.0); vec3 e = mata_em_volta(rw, rug * 0.85) * mix(vec3(0.06), f, 0.25 + 0.75 * metal) * brilho + mata_em_volta(rw, 0.12) * (0.03 + 0.50 * fr) * (1.0 - rug);
	ALBEDO = f; METALLIC = metal * 0.45; ROUGHNESS = rug; SPECULAR = 0.5; AO = ao; AO_LIGHT_AFFECT = 0.6; CLEARCOAT = 0.18 * (1.0 - rug) * (1.0 - dentro); CLEARCOAT_ROUGHNESS = 0.14;
	float pulsa = 0.82 + 0.18 * sin(TIME * 1.9 - v_o * 7.0);
	EMISSION = e * ao * (1.0 - 0.75 * dentro) + brasa_cor * ace * brasa_k * pulsa * (0.25 + 0.75 * luz) * (1.0 + 0.8 * mestre + 2.2 * forca + nova) * (1.0 - 0.6 * rk);
	EMISSION += vec3(1.0, 0.24, 0.012) * quente * 1.3 + vec3(1.0, 0.72, 0.38) * dano * (0.35 + 1.6 * potz(1.0 - c, 2.0)) + f * (0.13 + 0.10 * luz + (0.35 + nova * 0.5) * potz(1.0 - c, 1.5)) * (1.0 - 0.8 * dentro) * ao + vec3(1.0, 0.52, 0.13) * rk * (0.04 + 0.45 * potz(1.0 - c, 2.4)) * (0.35 + 0.65 * luz) + vec3(1.0, 0.62, 0.26) * fresca * (0.08 + 0.7 * potz(1.0 - c, 2.0));
	EMISSION += mix(brasa_cor, vec3(1.0, 0.85, 0.6), 0.35) * 5.0 * smoothstep(0.07, 0.0, sobe) * step(cresce, 0.995);
	EMISSION = clareia(EMISSION, v_p * 1.05, pesos(v_n), c);
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
