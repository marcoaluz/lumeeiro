shader_type canvas_item;
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN (base negativa estoura em algumas placas)
// A carta de melhoria é um élitro: estrias e pontos de besouro, cor que muda com o ângulo, e o desenho vazado na casca deixando passar a luz.
uniform sampler2D icones : filter_linear, repeat_disable;
uniform vec2 celula = vec2(0.0); // coluna e linha na folha 6x3
uniform vec2 tam = vec2(360.0, 540.0);
uniform float lado = 0.0; // -1 asa esquerda, 0 inteira, 1 asa direita
uniform float foco = 0.0;
uniform vec2 luz = vec2(0.0); // posição da luz em relação ao centro, em meias alturas
uniform float matiz = 0.0;
uniform float ver = 1.0;
uniform float semente = 0.0;
float r2(vec2 q) { return fract(sin(dot(q, vec2(127.1, 311.7))) * 43758.5453); }
float ru(vec2 q) { vec2 i = floor(q); vec2 f = fract(q); f = f * f * (3.0 - 2.0 * f); return mix(mix(r2(i), r2(i + vec2(1.0, 0.0)), f.x), mix(r2(i + vec2(0.0, 1.0)), r2(i + vec2(1.0)), f.x), f.y); }
float icone(vec2 q) { // q em -1..1 dentro do desenho; devolve distância (positivo = dentro do traço)
	vec2 k = clamp(q * 0.5 + 0.5, vec2(0.0), vec2(1.0)); float s = textureLod(icones, (celula + k) / vec2(6.0, 3.0), 0.0).r; return (s - 0.5) * 2.0;
}
void fragment() {
	vec2 q = (UV - 0.5) * tam / (tam.y * 0.5); float t = clamp((q.y / 0.93 + 1.0) * 0.5, 0.0, 1.0); float W = 0.585;
	float w = potz(max(sin(3.14159 * potz(t, 0.66)), 0.0), 0.56); float reta = potz(max(sin(3.14159 * potz(t, 0.64)), 0.0), 0.24); float al = abs(lado);
	float fr = W * w; float dn = mix(W * w, W * 0.74 * reta, al); float xd = lado >= 0.0 ? fr : dn; float xe = lado >= 0.0 ? -dn : -fr; float mx = (xd + xe) * 0.5; float hw = max((xd - xe) * 0.5, 0.0001);
	float s = (q.x - mx) / hw; float dd = hw - abs(q.x - mx); vec2 gd = vec2(dFdx(dd), dFdy(dd)); float dpx = dd / max(length(gd), 0.00001); float mask = clamp(dpx + 0.5, 0.0, 1.0) * step(0.001, t) * step(t, 0.999); float bd = dpx * fwidth(q.y);
	// relevo da casca
	float ty = (t - 0.40) / 0.60; vec3 n = vec3(s * 0.80 + potz(abs(s), 5.0) * sign(s) * 0.9, sign(ty) * potz(abs(ty), 3.0) * 0.95, 1.0);
	vec2 qi = (q - vec2(mx * 0.75, -0.10)) / 0.40; float ic = icone(qi); float iu = max(abs(qi.x), abs(qi.y)); ic = iu < 1.0 ? ic : -1.0; float livre = smoothstep(-0.10, -0.62, ic);
	float N = 13.0; float us = s * N * 0.5; float iu2 = floor(us + 0.5); float du = us - iu2; float sul = exp(-du * du / 0.012); float pk = q.y * 27.0 + mod(iu2, 2.0) * 0.5; float dv = fract(pk) - 0.5; float cova = exp(-(du * du / 0.010 + dv * dv / 0.045));
	float dentroborda = smoothstep(0.020, 0.052, bd); float est = dentroborda * mix(0.0, 1.0, livre) * smoothstep(1.0, 0.86, abs(s));
	n.x += est * (du * sul * 3.4 + du * cova * 3.2); n.y += est * dv * cova * 1.3;
	float bz = (bd - 0.030) / 0.012; n.xy += -normalize(gd + vec2(0.00001)) * bz * exp(-bz * bz) * -1.1; // friso da beirada
	float gr = ru(q * 95.0 + semente) - 0.5; n.xy += vec2(gr, ru(q * 95.0 + 40.0) - 0.5) * 0.10 + (ru(q * 7.0 + semente) - 0.5) * 0.10;
	// entalhe do desenho
	float h = 0.012; vec2 gi = vec2(icone(qi + vec2(h, 0.0)) - icone(qi - vec2(h, 0.0)), icone(qi + vec2(0.0, h)) - icone(qi - vec2(0.0, h))) / (2.0 * h); float pi = iu < 0.97 ? 1.0 : 0.0;
	float labio = exp(-potz((ic + 0.055) / 0.055, 2.0)) * pi; n.xy += gi * 0.12 * labio;
	n = normalize(n);
	// cor de besouro: verde, bronze e azul conforme o ângulo
	vec3 v = vec3(0.0, 0.0, 1.0); float nv = clamp(n.z, 0.0, 1.0); vec3 l = normalize(vec3(luz - q, 0.72)); vec3 hv = normalize(l + v); float nl = max(dot(n, l), 0.0); float nh = max(dot(n, hv), 0.0);
	float fase = (1.0 - nv) * 1.25 + n.y * 0.20 - n.x * 0.12 + matiz; vec3 iri = 0.5 + 0.5 * cos(6.28318 * (vec3(0.95, 0.80, 0.70) * fase + vec3(0.56, 0.10, 0.26))); vec3 base = mix(vec3(0.05, 0.34, 0.24), iri * vec3(0.62, 0.66, 0.50), 0.62);
	float at = 1.35 / (1.0 + dot(luz - q, luz - q) * 0.9); vec3 quente = vec3(1.0, 0.70, 0.36); vec3 r = reflect(-v, n);
	vec3 ceu = mix(vec3(0.004, 0.012, 0.012), vec3(0.10, 0.21, 0.20), smoothstep(-0.15, -0.95, r.y)) + vec3(0.18, 0.30, 0.28) * smoothstep(0.16, 0.0, abs(r.y + 0.62 + r.x * 0.25)) * 0.55; ceu += vec3(0.26, 0.42, 0.38) * exp(-potz((r.x + 0.50 + 0.18 * q.y) / 0.17, 2.0)) * smoothstep(1.0, -0.5, q.y) + vec3(0.10, 0.16, 0.15) * exp(-potz((r.x - 0.78) / 0.12, 2.0));
	float cb = 1.0 - est * (sul * 0.20 + cova * 0.34); float sombra = 1.0 - labio * 0.25;
	vec3 c = base * (0.10 + ceu * 3.0) * cb + ceu * 0.20 * cb + base * ceu * 1.6 * potz(1.0 - nv, 2.0);
	float ql = mix(0.16, 1.0, foco); c += base * quente * nl * at * ql * 1.35 * cb * sombra; c += mix(quente, iri, 0.35) * (potz(nh, 46.0) * 0.85 + potz(nh, 9.0) * 0.16) * at * ql * cb;
	c += vec3(0.30, 0.55, 0.50) * potz(1.0 - nv, 3.0) * 0.16 * smoothstep(0.2, -0.8, q.y);
	c *= smoothstep(-0.002, 0.020, bd) * 0.75 + 0.25;
	// o vazado: por trás está a lanterna
	float ai = max(fwidth(ic), 0.0001); float fu = clamp(ic / ai + 0.5, 0.0, 1.0) * pi; float prof = smoothstep(0.0, 0.10, ic); vec3 fundo = vec3(0.20, 0.115, 0.035) * (0.75 + 0.35 * q.y) + vec3(0.03);
	vec3 aceso = mix(vec3(1.0, 0.46, 0.10), vec3(1.0, 0.83, 0.48), prof) * (1.05 - 0.22 * length(qi)); vec3 ci = mix(fundo * (0.55 + 0.65 * prof) + vec3(0.42, 0.33, 0.18) * 0.42, aceso, foco); ci *= mix(0.42, 1.0, smoothstep(0.0, 0.05, ic + gi.y * 0.010));
	c = mix(c, ci, fu); float vaza = exp(min(ic, 0.0) * 6.5) * pi * (1.0 - fu); c += vec3(1.0, 0.52, 0.14) * vaza * foco * 0.55 * step(ic, 0.0);
	c = c / (1.0 + 0.18 * c);
	COLOR = vec4(c, mask * ver) * vec4(1.0, 1.0, 1.0, COLOR.a);
}
