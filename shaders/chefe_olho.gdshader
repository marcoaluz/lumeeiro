shader_type spatial;
#ifndef LUME_NRM
#define LUME_NRM
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
#endif
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN (base negativa estoura em algumas placas)
// Olho do Urutau: íris amarela funda com fibras, pupila que contrai, tapete que devolve a luz.
uniform float pupila : hint_range(0.0, 1.0) = 0.3; uniform float aceso = 1.0; uniform float tempo = 0.0; uniform float fechado = 0.0; uniform float brilho = 1.0;
varying vec3 bt;
float h(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5453); }
float rd(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void fragment() {
	vec3 v = nrm(VIEW); vec3 n = nrm(NORMAL); vec3 t = nrm(TANGENT); vec3 b = nrm(BINORMAL); vec3 lv = vec3(dot(v, t), dot(v, b), max(dot(v, n), 0.0)); vec2 p = (UV - 0.5) * 2.0;
	vec3 rf = refract(-lv, vec3(0.0, 0.0, 1.0), 0.75); float fundo = 0.30 * (1.0 - dot(p, p) * 0.75); vec2 q = p + rf.xy / max(-rf.z, 0.35) * max(fundo, 0.0) * 0.55; float r = length(q) / 0.93; float an = atan(q.y, q.x);
	float pu = mix(0.16, 0.80, pupila); 
	float fib = rd(vec2(an * 22.0, r * 3.0 - pu * 2.0)) * 0.6 + rd(vec2(an * 64.0, r * 7.0)) * 0.4; float cr = smoothstep(pu, 1.0, r);
	vec3 iris = mix(vec3(1.0, 0.60, 0.035), vec3(0.82, 0.25, 0.004), smoothstep(0.15, 0.95, cr)); iris *= 0.58 + 0.68 * fib; iris = mix(iris, vec3(1.0, 0.86, 0.22), smoothstep(0.16, 0.0, abs(cr - 0.13)) * 0.5 * fib); iris = mix(iris, vec3(0.22, 0.05, 0.0), smoothstep(0.55, 0.85, rd(vec2(an * 9.0, r * 6.0))) * 0.35);
	float lim = smoothstep(0.86, 1.03, r); float dp = smoothstep(pu + 0.022, pu - 0.022, r);
	vec3 c = mix(iris, vec3(0.012, 0.006, 0.004), lim); c = mix(c, vec3(0.002), dp);
	float retro = potz(clamp(lv.z, 0.0, 1.0), 9.0) * exp(-dot(q, q) * 7.0); vec3 tap = vec3(1.0, 0.34, 0.06) * retro * dp * (0.04 + 0.22 * pupila);
	ALBEDO = c * 0.85; ROUGHNESS = 0.045; SPECULAR = 0.75; CLEARCOAT = 1.0; CLEARCOAT_ROUGHNESS = 0.02;
	EMISSION = (c * c * (1.0 - dp) * 0.85 * (0.5 + 0.5 * cr) + tap) * aceso * brilho * (1.0 - fechado);
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
