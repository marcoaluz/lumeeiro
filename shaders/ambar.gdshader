shader_type spatial;
render_mode cull_back, diffuse_burley;
// Âmbar de verdade: resina polida, com véus de seiva, bolhas de ar e um cisco preso lá dentro. Opaco (não briga com a ordem das transparências): a luz anda por dentro na conta.
uniform float brilho = 1.0; uniform float tempo = 0.0;
varying vec3 p0; varying vec3 c0; varying vec3 n0;
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); }
float potz(float a, float b) { return pow(max(a, 0.0), b); }
void vertex() { p0 = VERTEX; n0 = NORMAL; mat3 m = mat3(MODEL_MATRIX); float e = max(dot(m[0], m[0]), 1e-6); vec3 o = CAMERA_POSITION_WORLD - MODEL_MATRIX[3].xyz; c0 = vec3(dot(m[0], o), dot(m[1], o), dot(m[2], o)) / e; }
vec2 bola(vec3 o, vec3 d, vec3 c, float r) { vec3 q = o - c; float b = dot(q, d), h = b * b - dot(q, q) + r * r; if (h < 0.0) return vec2(-1.0, 0.0); return vec2(-b - sqrt(h), sqrt(h) / r); } // onde entra, e quão no meio passou
float ruido(vec3 q) { return sin(q.x * 1.7 + 1.3 * sin(q.y * 1.9 + q.z)) * sin(q.y * 1.3 + 1.7 * sin(q.z * 2.1 - q.x)) * sin(q.z * 1.9 + 1.1 * sin(q.x * 1.6 + q.y * 0.7)); }
void fragment() {
	vec3 n = nrm(n0), v = nrm(p0 - c0); vec3 d = refract(v, n, 0.72); if (dot(d, d) < 0.1) d = v; d = nrm(d);
	// até onde o raio anda dentro da gota (a gota vale um elipsoide): sem isso o meio sai em degraus
	vec3 es = vec3(1.0 / 0.33, 1.0 / 0.50, 1.0 / 0.33), pe = p0 * es, de = d * es; float A = dot(de, de), B = dot(pe, de); float fim = clamp(-2.0 * B / max(A, 1e-4), 0.03, 1.0);
	float seiva = 0.0, veu = 0.0; for (int i = 0; i < 6; i++) { vec3 q = p0 + d * fim * (float(i) + 0.5) / 6.0; float w = ruido(q * 7.0 + vec3(0.0, 2.0, 5.0)); seiva += w; veu += smoothstep(0.10, 0.0, abs(q.y * 0.8 + q.x * 0.55 + 0.10 * ruido(q * 5.0) - 0.05)) * 0.5 + smoothstep(0.07, 0.0, abs(q.y * 0.9 - q.z * 0.6 + 0.09 * ruido(q * 6.0) + 0.17)) * 0.4; }
	seiva /= 6.0; veu /= 6.0; float dens = fim * (1.9 + 2.6 * seiva);
	vec3 c = exp(-vec3(0.30, 1.55, 6.0) * dens * 1.15); // quanto mais resina no caminho, mais vermelha a luz sai
	float ar = 0.0, som = 0.0; vec2 b; // bolhinhas, em fila, subindo de lado
	for (int i = 0; i < 7; i++) { float k = float(i); vec3 o = vec3(0.13 * sin(k * 2.4 + 0.6), -0.24 + 0.062 * k, 0.13 * cos(k * 1.9)); b = bola(p0, d, o, 0.010 + 0.007 * fract(k * 0.618 + 0.2)); if (b.x > 0.0) { ar += potz(1.0 - b.y, 1.6); som += 0.22 * b.y; } }
	mat3 g = mat3(vec3(0.62, 0.74, 0.26), vec3(-0.70, 0.67, -0.25), vec3(-0.36, -0.03, 0.93)); vec3 e = vec3(1.0, 2.6, 3.6); // ciscos miúdos de casca, cada um para um lado
	for (int i = 0; i < 4; i++) { float k = float(i); vec3 so = (p0 - vec3(0.14 * sin(k * 2.1 + 1.0), -0.20 + 0.10 * k, 0.12 * cos(k * 3.3))) * g * e.xyz, sd = nrm((d * g) * e); b = bola(so, sd, vec3(0.0), 0.024 + 0.010 * fract(k * 0.7)); if (b.x > 0.0) som += 0.6 * smoothstep(0.0, 0.7, b.y); g = mat3(g[1], g[2], g[0]); }
	vec3 q0 = p0 - vec3(0.02, -0.12, 0.0); q0 -= d * dot(q0, d); float nuc = exp(-dot(q0, q0) * 13.0) * (0.92 + 0.08 * sin(tempo * 1.7));
	float f = potz(1.0 - clamp(dot(-v, n), 0.0, 1.0), 4.0); float beira = smoothstep(0.55, 0.10, dot(-v, n));
	vec3 luz = c * (0.20 + 1.15 * nuc) * (1.0 - 0.72 * beira) + vec3(1.0, 0.72, 0.26) * (veu * 0.55 * (0.4 + nuc) + ar * 0.30); luz *= 1.0 - clamp(som, 0.0, 0.88);
	ALBEDO = c * vec3(0.30, 0.22, 0.14); ROUGHNESS = 0.07; SPECULAR = 0.7; CLEARCOAT = 1.0; CLEARCOAT_ROUGHNESS = 0.02;
	EMISSION = (luz * 0.40 + vec3(1.0, 0.66, 0.28) * f * 0.22) * brilho;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
