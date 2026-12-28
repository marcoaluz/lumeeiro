shader_type spatial;
#include "chefe_breu_comum.gdshaderinc"
// Olhos do Breu. No escuro são a única coisa que se vê; na luz viram dois poços pretos no meio do ciano. UV = disco da calota; UV2 = (qual, lado); CUSTOM1.w = raio
uniform float aceso = 1.0; uniform float raiva = 0.0; uniform float ouro = 0.0; uniform vec3 alvo = vec3(0.0);
varying vec3 v_w;
void vertex() { v_w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	if (!IN_SHADOW_PASS && colado(VERTEX, FRAGCOORD.xy)) discard;
	if (morte > 0.80 + UV2.x * 0.02) discard;
	vec3 v = nrm(VIEW), n = nrm(NORMAL), t = nrm(TANGENT), b = nrm(BINORMAL); vec3 rf = refract(-v, n, 0.70); if (dot(rf, rf) < 0.1) rf = -v; vec2 q = (UV - 0.5) * 2.0 + vec2(dot(rf, t), dot(rf, b)) * 0.55; float r = length(q), a = atan(q.y, q.x);
	vec3 lv = nrm((VIEW_MATRIX * vec4(foco - v_w, 0.0)).xyz); float claro = smoothstep(0.10, 0.75, luz) * (1.0 - ouro); float meio = step(UV2.x, 0.5);
	float fib = 0.65 + 0.35 * sin(a * 23.0 + sin(r * 9.0) * 2.0) * smoothstep(0.1, 0.5, r); float fundo = smoothstep(1.05, 0.10, r); float nuc = exp(-r * r * mix(9.0, 4.0, raiva)); float vivo = 0.86 + 0.14 * sin(tempo * 2.3 + UV2.x * 1.7);
	vec3 frio = mix(vec3(0.06, 0.42, 0.62), vec3(0.72, 0.96, 1.0), nuc); vec3 e = frio * (fundo * fib * 0.50 + nuc * 2.3) * vivo * mix(0.40, 1.0, meio) * (1.0 + raiva * 0.9); e = mix(e, vec3(1.0, 0.62, 0.20) * (fundo * fib * 0.8 + nuc * 2.6), ouro);
	e *= aceso * (1.0 - 0.94 * claro); float f = potz(1.0 - clamp(dot(n, v), 0.0, 1.0), 4.0); e += vec3(0.10, 0.75, 0.80) * f * claro * 0.35 + vec3(0.75, 1.0, 1.0) * potz(clamp(dot(reflect(-lv, n), v), 0.0, 1.0), 160.0) * claro * 5.0 + vec3(0.8, 0.95, 1.0) * pisca * 0.5;
	ALBEDO = vec3(0.004, 0.005, 0.008); ROUGHNESS = 0.05; SPECULAR = 0.8; CLEARCOAT = 1.0; CLEARCOAT_ROUGHNESS = 0.03; EMISSION = e;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.04, 1.0); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
