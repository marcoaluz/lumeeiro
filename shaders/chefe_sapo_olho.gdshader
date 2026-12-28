shader_type spatial;
// Olho de ouro do sapo: íris de folha de ouro com rede escura, pupila deitada que se contrai. Serve ao teiú com pupila redonda e brasa (teiu = 1).
uniform float pupila : hint_range(0.0, 1.0) = 0.4; uniform float aceso = 1.0; uniform float tempo = 0.0; uniform float brasa = 0.0; uniform float teiu = 0.0; uniform float pisca = 0.0; uniform float brilho = 1.0;
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN
float h(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5453); }
float rd(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void fragment() {
	vec3 v = nrm(VIEW); vec3 n = nrm(NORMAL); vec3 t = nrm(TANGENT); vec3 b = nrm(BINORMAL); vec3 lv = vec3(dot(v, t), dot(v, b), max(dot(v, n), 0.0)); vec2 p = (UV - 0.5) * 2.0;
	vec3 rf = refract(-lv, vec3(0.0, 0.0, 1.0), 0.75); float fundo = 0.26 * (1.0 - dot(p, p) * 0.75); vec2 q = p + rf.xy / max(-rf.z, 0.35) * max(fundo, 0.0) * 0.5; float r = length(q) / 0.94; float an = atan(q.y, q.x);
	vec2 ax = mix(vec2(mix(0.40, 0.66, pupila), mix(0.075, 0.50, pupila)), vec2(mix(0.20, 0.52, pupila)), teiu); vec2 e = abs(q) / max(ax, vec2(0.02)); float ex = mix(1.55, 2.0, clamp(teiu + pupila * 0.6, 0.0, 1.0)); float dp0 = pow(pow(max(e.x, 1e-4), ex) + pow(max(e.y, 1e-4), ex), 1.0 / ex); float dp = smoothstep(1.06, 0.94, dp0);
	float rede = 1.0 - smoothstep(0.02, 0.16, abs(rd(q * 7.0 + rd(q * 11.0) * 1.3) - 0.5)); float rede2 = 1.0 - smoothstep(0.0, 0.14, abs(rd(q * 17.0 + 5.0 + rd(q * 9.0)) - 0.5)); float fib = rd(vec2(an * 30.0, r * 5.0)) * 0.6 + rd(vec2(an * 70.0, r * 9.0)) * 0.4;
	vec3 iris = mix(vec3(0.95, 0.52, 0.055), vec3(0.62, 0.22, 0.012), smoothstep(0.25, 0.95, r)); iris *= 0.48 + 0.72 * fib; iris *= mix(0.55, 1.15, smoothstep(-0.55, 0.45, q.y + 0.12 * fib)); iris = mix(iris, vec3(0.42, 0.10, 0.01), smoothstep(0.30, 0.85, r) * smoothstep(0.25, -0.5, q.y) * 0.6); iris *= 1.0 - (0.62 * rede + 0.34 * rede2) * smoothstep(1.0, 1.5, dp0) * mix(1.0, 0.45, teiu); iris = mix(iris, vec3(1.0, 0.82, 0.30), smoothstep(0.09, 0.02, abs(dp0 - 1.09)) * 0.55);
	iris = mix(iris, mix(vec3(0.95, 0.34, 0.03), vec3(0.42, 0.035, 0.006), smoothstep(0.25, 0.80, r + 0.25 * fib)) * (0.35 + 0.95 * fib), teiu); iris *= 1.0 + 0.5 * brasa * teiu; float lim = smoothstep(0.78, 1.02, r); vec3 c = mix(iris, vec3(0.020, 0.012, 0.006), lim); c = mix(c, vec3(0.002), dp);
	float retro = potz(clamp(lv.z, 0.0, 1.0), 8.0) * exp(-dot(q, q) * 1.2); vec3 tap = vec3(0.75, 0.55, 0.10) * retro * dp * (0.002 + 0.02 * pupila);
	ALBEDO = mix(c * 0.9, vec3(1.0, 0.9, 0.7), pisca * 0.4); ROUGHNESS = 0.05; SPECULAR = 0.75; CLEARCOAT = 1.0; CLEARCOAT_ROUGHNESS = 0.02; EMISSION = (c * c * (1.0 - dp) * (0.38 + 0.9 * brasa) + tap) * aceso * brilho;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
