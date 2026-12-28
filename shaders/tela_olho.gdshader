shader_type canvas_item;
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN (base negativa estoura em algumas placas)
// O Urutau. Pálpebra de casca de árvore que se abre num olho amarelo conforme ele te vê.
uniform vec2 tam = vec2(720.0, 400.0);
uniform float abre = 0.0;
uniform float ver = 1.0;
uniform vec2 olhar = vec2(0.0); // para onde a pupila aponta
uniform float pupila = 0.5;
uniform float tempo = 0.0;
uniform float frio = 0.0; // herói escondido: o olho perde a cor
float r2(vec2 q) { return fract(sin(dot(q, vec2(127.1, 311.7))) * 43758.5453); }
float ru(vec2 q) { vec2 i = floor(q); vec2 f = fract(q); f = f * f * (3.0 - 2.0 * f); return mix(mix(r2(i), r2(i + vec2(1.0, 0.0)), f.x), mix(r2(i + vec2(0.0, 1.0)), r2(i + vec2(1.0)), f.x), f.y); }
float fb(vec2 q) { return ru(q) * 0.52 + ru(q * 2.03 + 3.7) * 0.28 + ru(q * 4.1 + 9.1) * 0.20; }
void fragment() {
	vec2 q = (UV - 0.5) * tam / 100.0; q.y += 0.12; float px = max(fwidth(q.y), 0.0001);
	float la = 1.62; float x = q.x / la; float f = max(1.0 - x * x, 0.0); float cant = q.x * 0.05;
	float yu = -abre * 1.02 * potz(f, 0.62) + 0.10 * (1.0 - abre) * f + cant; float yb = abre * 0.70 * potz(f, 0.78) + 0.12 * (1.0 - abre) * f + cant;
	float dl = min(q.y - yu, yb - q.y); float dentro = clamp(0.5 + dl / px, 0.0, 1.0) * step(abs(x), 1.0) * smoothstep(0.0, 0.03, abre);
	// penas em volta: fibras que correm para fora do olho e se perdem no escuro
	vec2 e = q / vec2(1.95, 1.12); float re = length(e); float ang = atan(q.y * 1.5, q.x); float fora = max(length(q / vec2(la, max(abre * 0.9, 0.16))) - 1.0, 0.0);
	float fibra = fb(vec2(ang * 11.0 + fb(q * 2.4) * 1.6, re * 3.2)); float fina = fb(vec2(ang * 38.0, re * 6.0 + 4.0));
	float mancha = smoothstep(0.42, 0.68, fb(vec2(ang * 5.0, re * 7.5) + 11.0));
	vec3 pena = mix(vec3(0.040, 0.034, 0.026), vec3(0.42, 0.345, 0.235), fibra * 0.75 + fina * 0.46 - 0.12) * mix(1.0, 0.42, mancha); pena *= 0.55 + 0.75 * smoothstep(0.25, -0.75, q.y);
	float luz = abre * exp(-fora * 2.6); pena += vec3(0.62, 0.36, 0.05) * luz * (0.10 + 0.55 * fina * fibra);
	float am = 1.0 - smoothstep(0.42 + (fibra - 0.5) * 0.55, 1.22 + (fibra - 0.5) * 0.35, re); vec3 c = pena * am; float a = am * 0.94;
	// dobras da pálpebra
	float du = abs(q.y - yu + 0.105 * potz(f, 0.5)); float dob = exp(-du * du / 0.0012) * step(abs(x), 0.97) * f; c = mix(c, vec3(0.012, 0.010, 0.008), dob * 0.8);
	float aro = exp(-potz((dl + 0.035) / 0.030, 2.0)) * step(abs(x), 1.0) * smoothstep(0.0, 0.25, f); c = mix(c, mix(vec3(0.10, 0.085, 0.05), vec3(0.52, 0.37, 0.10), abre), aro * 0.85); a = max(a, aro * 0.9);
	// íris
	vec2 o = q - vec2(0.0, -0.08) - olhar * vec2(0.30, 0.16); float r = length(o); float t = atan(o.y, o.x); float rp = mix(0.70, 0.30, pupila) + (ru(vec2(t * 3.0, 2.0)) - 0.5) * 0.012;
	float raio = fb(vec2(t * 16.0 + fb(o * 5.0) * 1.2, r * 1.8)); float raio2 = ru(vec2(t * 47.0, r * 3.0));
	vec3 iris = mix(vec3(1.0, 0.80, 0.16), vec3(0.95, 0.47, 0.03), smoothstep(rp, 1.18, r)); iris *= 0.62 + 0.62 * raio + 0.18 * raio2; iris = mix(iris, vec3(1.0, 0.93, 0.50), exp(-potz((r - rp - 0.10) / 0.09, 2.0)) * 0.55);
	iris *= 1.0 - 0.86 * smoothstep(0.96, 1.26, r); iris = mix(iris, vec3(dot(iris, vec3(0.33))) * vec3(0.62, 0.95, 0.80), frio * 0.75);
	float pp = clamp(0.5 + (r - rp) / px / 1.6, 0.0, 1.0); vec3 olho = mix(vec3(0.006, 0.006, 0.005), iris, pp); olho *= 1.0 - 0.45 * exp(-potz((r - rp) / 0.035, 2.0)) * pp;
	olho *= 1.0 - 0.80 * exp(-max(q.y - yu, 0.0) * mix(16.0, 5.5, smoothstep(0.1, 0.6, abre))); olho *= 1.0 - 0.45 * exp(-max(yb - q.y, 0.0) * 8.0);
	// no fundo da pupila, o reflexo do herói: um ponto de luz
	vec2 h = o - vec2(0.05, 0.10) * (1.0 + 0.1 * sin(tempo * 1.7)); float ph = exp(-dot(h, h) * 900.0) + 0.35 * exp(-length(h) * 16.0); olho += vec3(1.0, 0.62, 0.20) * ph * (1.0 - frio) * smoothstep(0.15, 0.5, abre);
	vec2 b = (o - vec2(-0.40, -0.40)) * mat2(vec2(0.9, 0.35), vec2(-0.35, 0.9)); float bri = smoothstep(0.17, 0.10, length(b * vec2(0.75, 1.5))); olho += vec3(0.62, 0.78, 0.74) * bri * 0.55 * smoothstep(0.35, 0.7, abre);
	float arc = smoothstep(0.10, 0.0, abs(r - 0.93)) * smoothstep(0.2, 0.9, dot(normalize(o + 0.0001), vec2(0.45, 0.89))); olho += vec3(0.9, 0.62, 0.15) * arc * 0.22;
	c = mix(c, olho, dentro); a = mix(a, 1.0, dentro);
	// fechado, sobra um fio amarelo
	float fio = exp(-potz((q.y - cant - 0.11 * f) / 0.022, 2.0)) * f * (1.0 - smoothstep(0.02, 0.10, abre)); c += vec3(1.0, 0.70, 0.12) * fio * 0.9 * (1.0 - frio);
	COLOR = vec4(c, clamp(a, 0.0, 1.0) * ver) * vec4(1.0, 1.0, 1.0, COLOR.a);
}
