shader_type spatial;
render_mode cull_disabled;
#include "chefe_aranha_comum.gdshaderinc"
// Pele da Tecelã. K = (tipo: 0 couro sob o pelo, 1 quitina de joia, 2 ponta de vidro, 3 presa; andamento, sorteio, junta)
uniform float tempo = 0.0; uniform float luz = 0.5; uniform float pisca = 0.0; uniform float some = 0.0; uniform float murcha = 0.0; uniform float veneno = 0.0;
varying vec4 k;
void vertex() { k = CUSTOM0; }
void fragment() {
	if (!IN_SHADOW_PASS && colado(VERTEX, FRAGCOORD.xy)) discard;
	float gr = rd(UV * vec2(60.0, 90.0)) * 0.6 + rd(UV * vec2(170.0, 260.0)) * 0.4; if (poeira(some, FRAGCOORD.xy, rd(UV * vec2(24.0, 40.0)))) discard;
	float c = clamp(dot(NORMAL, VIEW), 0.0, 1.0); float f = potz(1.0 - c, 3.0); float a = clamp(k.y, 0.0, 1.0); vec3 al = COLOR.rgb * (0.6 + 0.8 * gr); vec3 em = vec3(0.0); float r = 0.55, s = 0.4, m = 0.0; vec3 lume = vec3(1.0, 0.45, 0.08);
	if (k.x > 0.5 && k.x < 1.5) { float fa = c * 1.15 + gr * 0.14 + a * 0.25; vec3 filme = 0.5 + 0.5 * cos(6.2831 * (fa * vec3(0.95, 1.0, 1.05) + vec3(0.62, 0.28, 0.02))); filme = mix(vec3(dot(filme, vec3(0.33))), filme, 0.85); al = filme * vec3(0.34, 0.30, 0.52) * (0.55 + 0.6 * gr); m = 0.85; r = 0.24 + 0.16 * gr; s = 0.6; em = filme * vec3(0.012, 0.012, 0.03) * f; }
	else if (k.x > 1.5 && k.x < 2.5) { al = vec3(0.012, 0.010, 0.028); r = 0.09; s = 0.7; float n = potz(c, 1.6) * smoothstep(0.10, 0.75, a); em = mix(vec3(0.16, 0.10, 0.55), lume, smoothstep(0.35, 1.0, a) * 0.75) * n * (0.10 + 0.9 * luz) * (0.75 + 0.25 * sin(tempo * 2.3 - a * 5.0 + k.z)) * 0.55 * (1.0 - murcha); }
	else if (k.x > 2.5) { al = mix(vec3(0.016, 0.008, 0.014), vec3(0.10, 0.012, 0.018), smoothstep(0.45, 1.0, a)); r = 0.10; s = 0.75; em = vec3(0.75, 0.10, 0.035) * potz(c, 2.0) * smoothstep(0.35, 1.0, a) * (0.10 + 0.9 * veneno) * (1.0 - murcha); }
	al *= mix(1.0, 0.55, murcha); ALBEDO = al; METALLIC = m; ROUGHNESS = r; SPECULAR = s; AO = COLOR.a; AO_LIGHT_AFFECT = 0.7; EMISSION = em + vec3(0.03, 0.045, 0.09) * f * 0.5 + vec3(0.8, 0.88, 1.0) * pisca * (0.12 + f);
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
