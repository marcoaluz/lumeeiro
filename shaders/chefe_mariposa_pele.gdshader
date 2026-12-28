shader_type spatial;
render_mode cull_disabled;
#include "chefe_aranha_comum.gdshaderinc"
// Corpo sob o pelo (0), garras (1), coroa (2: cerdas de prata), da Mariposa. K.y = andamento.
uniform float tempo = 0.0; uniform float pisca = 0.0; uniform float some = 0.0; uniform float veias = 0.0; uniform float raio = 0.0; uniform float coroa = 0.0; uniform float ergue = 0.0;
varying vec4 k;
void vertex() { k = CUSTOM0; if (coroa > 0.5) { float a = (1.0 - ergue) * 0.55 * k.x; mat3 r = giro(vec3(1.0, 0.0, 0.0), a); VERTEX = r * VERTEX; NORMAL = r * NORMAL; VERTEX.x *= 1.0 + 0.22 * ergue * k.x; } }
void fragment() {
	if (!IN_SHADOW_PASS && colado(VERTEX, FRAGCOORD.xy)) discard;
	if (poeira(some, FRAGCOORD.xy, rd(UV * vec2(24.0, 40.0)))) discard; float c = clamp(dot(NORMAL, VIEW), 0.0, 1.0), f = potz(1.0 - c, 3.0); vec3 al = COLOR.rgb * (0.7 + 0.6 * rd(UV * vec2(40.0, 70.0))); float r = 0.7, m = 0.0; vec3 em = vec3(0.0);
	if (coroa > 0.5) { al = mix(vec3(0.34, 0.27, 0.20), COLOR.rgb, smoothstep(0.25, 0.75, k.x)); m = 0.75; r = 0.26; em = mix(vec3(1.0, 0.55, 0.16) * veias, vec3(0.5, 0.65, 1.0) * raio, raio) * smoothstep(0.45, 0.95, k.x) * (0.25 + 1.4 * c * c) + vec3(0.10, 0.12, 0.20) * f + vec3(0.32, 0.22, 0.10) * smoothstep(0.5, 0.9, k.x) * 0.25; }
	else if (k.x > 0.5) { r = 0.35; }
	ALBEDO = al; ROUGHNESS = r; METALLIC = m; SPECULAR = 0.4; EMISSION = em + vec3(0.8, 0.88, 1.0) * pisca * (0.10 + f * 0.6);
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
