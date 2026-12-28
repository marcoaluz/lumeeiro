shader_type spatial;
#include "chefe_aranha_comum.gdshaderinc"
// Oito olhos: cabochões com fundo de espelho lapidado que devolve a luz do herói (`alvo`, no mundo). K = (cor, raio, lado, qual)
uniform float tempo = 0.0; uniform vec3 alvo = vec3(0.0); uniform float aceso = 1.0; uniform float alerta = 0.0; uniform float pisca = 0.0; uniform float some = 0.0;
varying vec4 k; varying vec3 wp;
void vertex() { k = CUSTOM0; wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	if (!IN_SHADOW_PASS && colado(VERTEX, FRAGCOORD.xy)) discard;
	if (poeira(some, FRAGCOORD.xy, 0.5)) discard;
	vec3 v = nrm(VIEW), n = nrm(NORMAL), t = nrm(TANGENT), b = nrm(BINORMAL); vec3 l = alvo - wp; float dl = length(l); vec3 lv = nrm((VIEW_MATRIX * vec4(l, 0.0)).xyz); float perto = 1.0 / (1.0 + dl * dl * 0.0022);
	vec3 rf = refract(-v, n, 0.66); if (dot(rf, rf) < 0.1) rf = -v; vec2 q = (UV - 0.5) * 2.0 + vec2(dot(rf, t), dot(rf, b)) * 0.62; // o fundo do olho, visto através da lente
	float r = length(q), an = atan(q.y, q.x); float se = 11.0; float fb = floor(r * 4.6); float fa = floor((an / 6.2831853 + 0.5) * se + fb * 0.5); vec3 nf = nrm(vec3((h(vec2(fa, fb + k.w * 7.0)) - 0.5) * 0.9, (h(vec2(fa + 9.0, fb + k.w * 3.0)) - 0.5) * 0.9, 1.0)); vec3 nv = nrm(t * nf.x + b * nf.y + n * nf.z); // facetas do espelho
	float retro = potz(clamp(dot(v, lv), 0.0, 1.0), 3.0); float fac = potz(clamp(dot(reflect(-lv, nv), v), 0.0, 1.0), 3.5); float fundo = smoothstep(1.25, 0.15, r);
	vec3 frio = mix(vec3(0.04, 0.75, 0.62), vec3(0.28, 0.20, 1.0), k.x); vec3 quente = mix(vec3(1.0, 0.72, 0.16), vec3(1.0, 0.25, 0.42), k.x); vec3 cor = mix(frio, quente, clamp(fac * 0.9 + 0.3 * sin(an * 2.0 + r * 4.0 + k.w) , 0.0, 1.0));
	float pup = smoothstep(0.24, 0.40, r); vec3 e = cor * fundo * (0.02 + (0.05 + 1.9 * fac * fac) * (0.30 + 1.5 * retro) * perto) * mix(0.10, 1.0, pup) * (0.45 + 0.9 * h(vec2(fa + 3.0, fb * 5.0 + k.w))); e += vec3(1.0, 0.86, 0.62) * potz(clamp(dot(reflect(-lv, n), v), 0.0, 1.0), 220.0) * 7.0 * perto; // a lanterna do herói refletida na lente
	e += cor * alerta * fundo * (0.35 + 0.3 * sin(tempo * 21.0 + k.w)); float f = potz(1.0 - clamp(dot(n, v), 0.0, 1.0), 4.0); e += vec3(0.10, 0.12, 0.26) * f;
	ALBEDO = vec3(0.006, 0.007, 0.014); ROUGHNESS = 0.05; SPECULAR = 0.8; CLEARCOAT = 1.0; CLEARCOAT_ROUGHNESS = 0.02; EMISSION = e * aceso + vec3(0.8, 0.9, 1.0) * pisca * 0.4;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.04, 1.0); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
