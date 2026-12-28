shader_type canvas_item;
render_mode blend_premul_alpha;
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN (base negativa estoura em algumas placas)
// As bordas da tela: pancadas que queimam como brasa, vida no fim e a pressão do Urutau.
uniform vec4 golpes[4]; // dir.x, dir.y, força, semente
uniform float ultimo = 0.0; // pouca vida
uniform float cerco = 0.0; // o Urutau te viu
uniform float tempo = 0.0;
uniform float aspecto = 1.7778;
float r2(vec2 q) { return fract(sin(dot(q, vec2(127.1, 311.7))) * 43758.5453); }
float ru(vec2 q) { vec2 i = floor(q); vec2 f = fract(q); f = f * f * (3.0 - 2.0 * f); return mix(mix(r2(i), r2(i + vec2(1.0, 0.0)), f.x), mix(r2(i + vec2(0.0, 1.0)), r2(i + vec2(1.0)), f.x), f.y); }
float fb(vec2 q) { return ru(q) * 0.55 + ru(q * 2.1 + 3.7) * 0.28 + ru(q * 4.3 + 9.1) * 0.17; }
void fragment() {
	vec2 v = (UV - 0.5) * 2.0; vec2 m = vec2(v.x * aspecto, v.y); vec2 av = abs(v); float b = potz(potz(av.x, 3.2) + potz(av.y, 3.2), 1.0 / 3.2); vec2 dir = normalize(m + 0.0001);
	vec3 c = vec3(0.0); float a = 0.0; float n = fb(m * 5.0 + vec2(0.0, -tempo * 0.5));
	float q = smoothstep(0.52, 1.18, b); float e = cerco * q * 0.86; a = e; c = vec3(0.045, 0.034, 0.004) * e * smoothstep(0.7, 1.1, b);
	float pulso = 0.72 + 0.28 * sin(tempo * 4.2); float u = ultimo * smoothstep(0.62 + n * 0.18, 1.22, b) * pulso * 0.75; a = a + u * (1.0 - a); c = c * (1.0 - u) + vec3(0.16, 0.018, 0.010) * u;
	for (int i = 0; i < 4; i++) {
		vec4 g = golpes[i]; if (g.z <= 0.001) continue;
		float cd = dot(dir, g.xy); float leque = smoothstep(0.62, 1.0, cd); float nn = fb(m * 6.5 + g.w * 17.0);
		float veio = 1.0 - abs(fb(m * 9.0 + g.w * 31.0) * 2.0 - 1.0); veio = potz(veio, 9.0);
		float k = smoothstep(0.95 - leque * 0.24 * g.z + (nn - 0.5) * 0.30, 1.13, b) * leque; float f = clamp(k * g.z * 1.7, 0.0, 1.0);
		vec3 quente = mix(vec3(0.060, 0.010, 0.008), vec3(0.95, 0.30, 0.11), exp(-potz((k + (nn - 0.5) * 0.35 - 0.30) / 0.20, 2.0))) + vec3(0.30, 0.045, 0.02) * smoothstep(0.35, 0.9, k) * (0.4 + nn); quente += vec3(1.0, 0.50, 0.18) * veio * smoothstep(0.10, 0.6, k) * 0.38 * g.z * g.z;
		c = c * (1.0 - f) + quente * f; a = a + f * 0.92 * (1.0 - a);
	}
	COLOR = vec4(c, clamp(a, 0.0, 1.0)) * COLOR.a;
}
