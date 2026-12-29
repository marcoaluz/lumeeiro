shader_type spatial;
// O que os golpes especiais acrescentam ao corpo do besouro. tipo: 0 cristal do chifre, 1 espinho e placa da casca, 2 pétala da lanterna, 3 haste de raio. UV.y vai da raiz (0) à ponta (1)
#include "heroi_comum.gdshaderinc"
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN
uniform int tipo = 0; uniform vec3 cor : source_color = vec3(1.0, 0.55, 0.16); uniform float carga = 0.0; uniform float solta = 0.0; uniform float rei = 0.0; uniform float branco = 0.0; uniform float luz = 1.0;
varying vec3 v_p; varying flat float v_s;
bool colado(vec3 v, vec2 px) { return fract(52.9829189 * fract(dot(px, vec2(0.06711056, 0.00583715)))) < smoothstep(1.7, 0.7, length(v)); } // rente à câmera some em pontilhado
void vertex() { v_p = VERTEX; v_s = float(INSTANCE_ID); if (tipo == 2) { VERTEX += NORMAL * sin(TIME * 2.4 + v_s * 1.7 + UV.y * 2.0) * 0.012 * UV.y; } }
void fragment() {
	if (!IN_SHADOW_PASS && colado(VERTEX, FRAGCOORD.xy)) discard;
	vec3 n = nrm(FRONT_FACING ? NORMAL : -NORMAL); NORMAL = n; float c = clamp(dot(n, VIEW), 0.0, 1.0); vec3 rw = mat3(INV_VIEW_MATRIX) * reflect(-VIEW, n); float y = UV.y; float pulso = 0.5 + 0.5 * sin(TIME * (2.2 + 5.0 * carga) - y * 5.0 + v_s); vec3 ouro = vec3(1.0, 0.60, 0.20);
	if (tipo == 0) {
		vec3 dentro = mat3(INV_VIEW_MATRIX) * refract(-VIEW, n, 0.66); vec3 e = mata_em_volta(rw, 0.10) * (0.05 + 0.55 * potz(1.0 - c, 3.0)) + mata_em_volta(nrm(dentro), 0.30) * cor * 0.25; vec3 fundo = mix(vec3(1.0, 0.24, 0.02), vec3(1.0, 0.56, 0.12), smoothstep(0.0, 0.9, y)); // brasa na raiz, mel na ponta: nunca claro a ponto de virar branco
		float veio = potz(0.5 + 0.5 * sin(y * 7.0 - TIME * (0.8 + 4.0 * carga) + v_s), 5.0); float alma = 0.08 + 0.34 * c * c + 0.10 * y;
		ALBEDO = fundo * vec3(0.30, 0.22, 0.16); ROUGHNESS = 0.14; SPECULAR = 0.5; EMISSION = e * 0.6 + fundo * vec3(1.0, 0.86, 0.6) * (alma * (0.55 + 0.9 * carga * (0.75 + 0.25 * pulso)) + veio * (0.05 + 0.30 * carga)) * luz + vec3(1.0, 0.70, 0.30) * potz(1.0 - c, 4.0) * 0.25 + mix(cor, vec3(1.0, 0.95, 0.85), 0.5) * solta * 4.0;
	} else if (tipo == 1) {
		vec3 pw = pesos(n); float cav, rug; vec3 pe = cor_pelicula(c, 0.42 + 0.20 * y); float anel = 0.5 + 0.5 * sin(y * 34.0 + v_s); float ponta = smoothstep(0.45, 1.0, y);
		ALBEDO = mix(vec3(0.035, 0.060, 0.030) + pe * 0.05, vec3(0.62, 0.50, 0.30), ponta * 0.9) * (0.72 + 0.28 * anel); METALLIC = 0.35 * (1.0 - ponta); ROUGHNESS = mix(0.34, 0.24, ponta); SPECULAR = 0.6;
		EMISSION = mata_em_volta(rw, 0.25) * pe * (0.25 + 0.9 * potz(1.0 - c, 3.0)) * (1.0 - 0.6 * ponta) + cor * smoothstep(0.30, 0.0, y) * (0.10 + 0.9 * carga * pulso + 3.0 * solta);
		ALBEDO = mix(ALBEDO, ouro * 0.7, rei); METALLIC = mix(METALLIC, 0.9, rei); EMISSION += ouro * rei * 0.25;
	} else if (tipo == 2) {
		float x = abs(UV.x - 0.5) * 2.0; float nerv = smoothstep(0.16, 0.0, abs(fract(x * 3.0 + y * 0.7) - 0.5)) * 0.6 + smoothstep(0.10, 0.0, x); vec3 q = mix(vec3(1.0, 0.20, 0.02), vec3(1.0, 0.62, 0.20), smoothstep(0.05, 0.95, y)); nerv *= 1.0 - 0.6 * y;
		ALBEDO = q * vec3(0.34, 0.26, 0.22); ROUGHNESS = 0.42; SPECULAR = 0.4; BACKLIGHT = q * 0.35; EMISSION = q * (0.02 + 0.42 * potz(1.0 - y, 1.8) * luz + 0.20 * potz(1.0 - c, 2.0) + 2.6 * solta * (1.0 - 0.5 * y)) + vec3(1.0, 0.62, 0.22) * nerv * (0.05 + 0.50 * carga * pulso);
	} else {
		float corre = smoothstep(0.86, 1.0, sin(y * 9.0 - TIME * 7.0 + v_s * 2.1)); float ponta = smoothstep(0.62, 1.0, y);
		ALBEDO = mix(vec3(0.05, 0.065, 0.11), vec3(0.20, 0.26, 0.42), y); METALLIC = 0.75; ROUGHNESS = 0.26; EMISSION = mata_em_volta(rw, 0.2) * vec3(0.55, 0.75, 1.2) * (0.35 + 0.8 * potz(1.0 - c, 3.0)) + cor * (corre * (0.35 + 1.6 * carga) + ponta * (0.5 + 2.6 * carga * (0.7 + 0.3 * pulso)) + solta * 4.0 * (0.3 + 0.7 * y));
		ALBEDO = mix(ALBEDO, ouro * 0.7, rei);
	}
	EMISSION = mix(EMISSION, vec3(2.4, 2.1, 1.6), smoothstep(0.35, 1.0, branco));
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
