#include "chefe_aranha_comum.gdshaderinc"
// Forma viva da asa, comum à asa e ao pó que sai dela. Ponto no plano (x para fora, z para trás) -> espaço do tórax.
// bate = (fase, amplitude, ângulo médio, atraso da ponta); jeito = (varredura da frente, varredura de trás, curva, torção)
uniform vec4 bate = vec4(0.0, 0.5, 0.1, 1.1); uniform vec4 jeito = vec4(0.0, 0.0, 0.1, 0.2); uniform float treme = 0.0; uniform float relogio = 0.0; uniform vec2 raiz_a = vec2(1.1, -2.2); uniform vec2 raiz_t = vec2(1.0, 0.2);
float angulo(float s, float q) { return bate.z + bate.y * sin(bate.x - bate.w * s - q * 0.28) + (jeito.z + 0.22 * bate.y * cos(bate.x - bate.w * s - 0.4)) * s; }
vec3 asa_em(vec2 p, float tras) {
	vec2 r = mix(raiz_a, raiz_t, tras); float v = mix(jeito.x, jeito.y, tras); float c = cos(v), s = sin(v); vec2 d = p - r; d = vec2(d.x * c - d.y * s, d.x * s + d.y * c); p = r + d; float x0 = 0.9; float L = max(p.x - x0, 0.0); float X = x0 + min(p.x - x0, 0.0), Y = 0.0; // a varredura gira a asa no próprio plano
	for (int i = 0; i < 5; i++) { float u = (float(i) + 0.5) * 0.2 * L / 22.0; float a = angulo(u, tras); X += cos(a) * L * 0.2; Y += sin(a) * L * 0.2; }
	float e = L / 22.0; float zz = p.y - r.y; float tor = jeito.w * cos(bate.x - bate.w * e - 0.9) * bate.y * 1.6; Y += -zz * tor * e * 0.55; Y += sin(zz * 0.55 + e * 5.0 - bate.x * 1.0 - relogio * 1.1) * (0.10 + 0.22 * bate.y) * e * smoothstep(0.5, 9.0, abs(zz) + L * 0.35); Y += (sin(relogio * 61.0 + p.x * 1.3 + p.y * 0.9) + sin(relogio * 47.0 - p.y * 1.7)) * 0.10 * treme * e; Y += (1.0 - tras) * 0.10 + 0.55 * tras * -0.25;
	Y += 0.10 * sin(atan(d.y, d.x) * 18.0) * smoothstep(1.0, 9.0, length(d)) * 0.8; // pregas ao longo das veias
	return vec3(X, Y, p.y); }
vec3 asa_normal(vec2 p, float tras, vec3 q) { vec3 a = asa_em(p + vec2(0.18, 0.0), tras) - q, b = asa_em(p + vec2(0.0, 0.18), tras) - q; return nrm(cross(b, a)); }
