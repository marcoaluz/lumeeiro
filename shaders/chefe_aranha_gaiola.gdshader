shader_type spatial;
render_mode cull_disabled;
#include "chefe_aranha_comum.gdshaderinc"
// Nervuras escuras que seguram o vidro. K = (ângulo da nervura, andamento frente..trás, tipo: 0 nervura, 1 tampa, sorteio). `abre` desabrocha a gaiola vazia.
uniform float tempo = 0.0; uniform float luz = 0.5; uniform float abre = 0.0; uniform float pisca = 0.0; uniform float some = 0.0; uniform vec3 eixos = vec3(3.95, 3.7, 4.95); uniform vec4 piso = vec4(0.0, 1.0, 0.0, 8.0); uniform float solto = 0.0; uniform vec3 ambar : source_color = vec3(1.0, 0.50, 0.12); uniform float morto = 0.0;
varying vec4 k; varying vec3 v_p; varying vec3 v_n;
void vertex() {
	k = CUSTOM0; vec3 p = VERTEX, n = NORMAL; v_p = p; v_n = n;
	if (abre > 0.0 && (k.z < 0.5 && k.y < 0.985)) { vec3 e = vec3(cos(k.x), sin(k.x), 0.0); vec3 ei = nrm(cross(vec3(0.0, 0.0, 1.0), e)); vec3 pv = vec3(e.xy * eixos.xy * 0.30, -eixos.z * 0.95); float a = abre * (0.35 + 1.05 * smoothstep(0.05, 0.95, k.y)) * (1.0 + 0.12 * sin(k.x * 3.0)); mat3 r = giro(ei, a); p = pv + r * (p - pv); n = r * n; }
	else if (abre > 0.0 && k.y > 0.5) { float g = 13.0; vec3 up = piso.xyz; float alt = max(dot(up, vec3(0.0, 0.0, eixos.z)) + piso.w - 0.5, 0.0); float t = min(solto, sqrt(2.0 * alt / g)); vec3 c = vec3(0.0, 0.0, eixos.z); p = c + giro(vec3(1.0, 0.0, 0.0), t * 2.2) * (p - c) * (1.0 - some) - up * 0.5 * g * t * t + vec3(0.0, 0.0, 2.2) * t; }
	VERTEX = p; NORMAL = n;
}
void fragment() {
	if (!IN_SHADOW_PASS && colado(VERTEX, FRAGCOORD.xy)) discard;
	float g = rd(UV * vec2(9.0, 60.0)) * 0.6 + rd(UV * vec2(30.0, 170.0)) * 0.4; if (poeira(some, FRAGCOORD.xy, rd(vec2(k.x * 4.0, k.y * 30.0)))) discard;
	float c = clamp(dot(NORMAL, VIEW), 0.0, 1.0), f = potz(1.0 - c, 3.0); vec3 fora = nrm(v_p / (eixos * eixos)); float dentro = clamp(-dot(nrm(v_n), fora) * 0.8 + 0.25, 0.0, 1.0); vec3 filme = 0.5 + 0.5 * cos(6.2831 * (c * vec3(0.9, 1.0, 1.1) + vec3(0.65, 0.40, 0.10)));
	ALBEDO = COLOR.rgb * (0.7 + 0.7 * g) + filme * vec3(0.010, 0.012, 0.030); ROUGHNESS = 0.26 + 0.25 * g; SPECULAR = 0.6; METALLIC = 0.25; EMISSION = ambar * dentro * dentro * luz * 0.85 * (1.0 - 0.7 * step(0.5, k.z)) * (1.0 - morto) + vec3(0.05, 0.07, 0.16) * f + vec3(0.8, 0.88, 1.0) * pisca * (0.08 + f);
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
