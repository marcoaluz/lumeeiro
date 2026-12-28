shader_type spatial;
#include "chefe_aranha_comum.gdshaderinc"
// Tromba: mola enrolada que se desenrola até `alvo` (espaço da cabeça). K = (andamento, ângulo em volta). Goles de luz correm por ela.
uniform float tempo = 0.0; uniform vec3 alvo = vec3(0.0, -2.0, -12.0); uniform float ext = 0.0; uniform float bebe = 0.0; uniform float some = 0.0; uniform float pisca = 0.0;
varying float v_t; varying float v_a;
vec3 linha(float t) {
	vec3 a = vec3(0.0, 0.0, 0.0); vec3 m = alvo * 0.45 + vec3(0.0, -2.2 - length(alvo) * 0.10, 0.0) + vec3(sin(tempo * 2.0), cos(tempo * 1.6), 0.0) * 0.45; float e = max(ext, 0.0001); vec3 al = alvo * ext; vec3 mi = m * ext; float u = clamp(t / e, 0.0, 1.0); vec3 p = mix(mix(a, mi, u), mix(mi, al, u), u); // parte esticada
	if (t > e) { float q = (t - e) / max(1.0 - e, 0.0001); float k = 1.0 - e; vec3 d = nrm(al - mi + vec3(0.0, -0.4, -0.3)); vec3 n = nrm(vec3(0.0, d.z, -d.y)); float r0 = 0.62 * sqrt(max(k, 0.0)); float ang = q * 6.2831853 * 3.1 * max(k, 0.15); float r = r0 * (1.0 - 0.80 * q); vec3 c = p - n * r0; p = c + n * r * cos(ang) + d * r * sin(ang); }
	return p; }
void vertex() {
	float t = CUSTOM0.x, a = CUSTOM0.y; v_t = t; v_a = a; vec3 p = linha(t), q = linha(min(t + 0.004, 1.0)), o = linha(max(t - 0.004, 0.0)); vec3 d = nrm(q - o); vec3 u = nrm(cross(d, vec3(1.0, 0.13, 0.07))); vec3 w = cross(d, u); float gole = exp(-potz(fract(t * 3.0 + tempo * 1.7) - 0.5, 2.0) * 60.0); float r = mix(0.27, 0.085, t) * (1.0 + 0.7 * gole * bebe); vec3 n = u * cos(a) * 0.8 + w * sin(a); VERTEX = p + n * r; NORMAL = nrm(n);
}
void fragment() {
	if (!IN_SHADOW_PASS && colado(VERTEX, FRAGCOORD.xy)) discard;
	if (poeira(some, FRAGCOORD.xy, v_t)) discard; float an = 0.5 + 0.5 * sin(v_t * 420.0); float c = clamp(dot(NORMAL, VIEW), 0.0, 1.0); float gole = exp(-potz(fract(v_t * 3.0 + tempo * 1.7) - 0.5, 2.0) * 60.0); ALBEDO = mix(vec3(0.10, 0.055, 0.045), vec3(0.24, 0.15, 0.11), an); ROUGHNESS = 0.32; SPECULAR = 0.5; EMISSION = vec3(1.0, 0.52, 0.13) * bebe * (0.45 + 4.5 * gole) * (0.3 + 0.7 * c) + vec3(0.06, 0.08, 0.16) * potz(1.0 - c, 3.0) + vec3(0.8, 0.88, 1.0) * pisca * 0.2;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
