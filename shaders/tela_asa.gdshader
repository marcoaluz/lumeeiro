shader_type canvas_item;
render_mode blend_premul_alpha;
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN (base negativa estoura em algumas placas)
// A asa fina que sai de baixo do élitro: membrana quase transparente, com nervuras, acesa por trás.
uniform float acende = 0.0;
uniform float ver = 1.0;
uniform vec2 tam = vec2(420.0, 170.0);
vec2 r22(vec2 q) { return fract(sin(vec2(dot(q, vec2(127.1, 311.7)), dot(q, vec2(269.5, 183.3)))) * 43758.5453); }
void fragment() {
	// articulação à esquerda, ponta à direita
	vec2 u = UV; float x = u.x; float y = (u.y - 0.5) * 2.0; float top = -0.92 * potz(max(sin(3.14159 * potz(x, 1.18)), 0.0), 0.46); float bot = 0.92 * potz(max(sin(3.14159 * potz(x, 1.55)), 0.0), 0.72) * smoothstep(0.0, 0.35, x);
	float dd = min(y - top, bot - y); float dpx = dd / max(length(vec2(dFdx(dd), dFdy(dd))), 0.00001); float m = clamp(dpx + 0.5, 0.0, 1.0) * step(0.002, x) * step(x, 0.998);
	float leque = y / mix(0.35, 1.0, smoothstep(0.0, 0.65, x)); float nv = leque * 3.6 + x * 0.6 * leque; float ln = abs(fract(nv + 0.5) - 0.5) / max(fwidth(nv), 0.0001); float veia = clamp(1.35 - ln, 0.0, 1.0);
	vec2 g = vec2(x * 13.0, nv * 1.0); vec2 ig = floor(g); vec2 fg = fract(g); float f1 = 9.0; float f2 = 9.0;
	for (int j = -1; j <= 1; j++) for (int i = -1; i <= 1; i++) { vec2 o = vec2(float(i), float(j)); vec2 h = o + r22(ig + o) * 0.75 - fg; float d = dot(h, h); if (d < f1) { f2 = f1; f1 = d; } else if (d < f2) { f2 = d; } }
	float cel = sqrt(f2) - sqrt(f1); float rede = clamp(1.25 - cel / max(fwidth(g.x) * 1.4, 0.0001), 0.0, 1.0) * 0.62; float beira = clamp(1.6 - dpx / 1.5, 0.0, 1.0);
	float frente = clamp(1.4 - abs(y - top * 0.93) / max(fwidth(y) * 2.0, 0.0001), 0.0, 1.0); float t = max(max(veia * 0.85, rede), max(beira, frente)) ;
	float raiz = exp(-x * 2.4); vec3 ouro = mix(vec3(0.95, 0.50, 0.14), vec3(1.0, 0.86, 0.58), raiz); float irid = 0.5 + 0.5 * sin(x * 9.0 + y * 4.0 + r22(ig).x * 1.6);
	vec3 pele = mix(vec3(0.24, 0.13, 0.05), vec3(0.10, 0.22, 0.17), irid * 0.55) * (0.35 + 1.3 * raiz) * (0.75 + 0.5 * r22(ig + 5.0).y);
	vec3 c = pele * acende * 0.75 + ouro * t * acende * (0.34 + 0.75 * raiz); float a = (0.16 + 0.42 * t) * acende; float b = m * ver * COLOR.a;
	COLOR = vec4(c * b, clamp(a, 0.0, 1.0) * b);
}
