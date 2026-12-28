shader_type canvas_item;
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN (base negativa estoura em algumas placas)
// Letras e traços iluminados de verdade: quem está perto da luz acende em âmbar, quem está longe fica na penumbra.
uniform vec4 luz_a = vec4(0.0, 0.0, 300.0, 0.0); // x, y, raio, força
uniform vec4 luz_b = vec4(0.0, 0.0, 300.0, 0.0);
uniform vec3 quente = vec3(1.0, 0.76, 0.40);
uniform float ambiente = 0.84;
uniform vec4 abre = vec4(0.0); // x, y, raio do clarão que revela o texto, 1 = em uso
uniform vec3 frente = vec3(0.0); // x da luz que varre a frase, largura da borda, 1 = em uso
varying vec2 p;
void vertex() { p = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy; }
float queda(vec4 l) { vec2 d = (p - l.xy) * vec2(1.0, 1.35); float r = length(d) / max(l.z, 1.0); return l.w * exp(-r * r * 2.2); }
void fragment() {
	float l = queda(luz_a) + queda(luz_b);
	vec3 c = COLOR.rgb; float a = COLOR.a;
	if (abre.w > 0.5) { float d = distance(p, abre.xy); a *= 1.0 - smoothstep(abre.z - 420.0, abre.z, d); l += 0.8 * exp(-potz((d - abre.z + 260.0) / 190.0, 2.0)); }
	if (frente.z > 0.5) { a *= 1.0 - smoothstep(frente.x - frente.y, frente.x, p.x); l += 1.1 * exp(-potz((p.x - frente.x + frente.y * 0.7) / (frente.y * 0.7), 2.0)); }
	float k = clamp(l, 0.0, 1.0);
	c = c * mix(ambiente, 1.0, k); c = mix(c, max(c, c * quente * 1.12), k); c = mix(c, c * quente * 1.18, k * 0.92);
	COLOR = vec4(c + vec3(0.16, 0.10, 0.03) * max(l - 0.85, 0.0), a);
}
