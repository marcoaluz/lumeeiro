shader_type canvas_item;
render_mode blend_premul_alpha;
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN (base negativa estoura em algumas placas)
// Vida e lume num arco só: em cima as placas da carapaça, embaixo o fio de luz que elas protegem.
uniform vec2 tam = vec2(900.0, 190.0);
uniform float meio = 250.0;
uniform float vida = 1.0;
uniform float rastro = 1.0;
uniform float placas = 5.0;
uniform float lume = 1.0;
uniform float aceso = 1.0;
uniform float ver_vida = 1.0;
uniform float ver_lume = 1.0;
uniform float rasante = 0.0;
uniform float ferida = 0.0;
uniform float cura = 0.0;
uniform float tempo = 0.0;
const float R = 1050.0;
float r1(float q) { return fract(sin(q * 91.345) * 47453.5453); }
float ru(float q) { float i = floor(q); float f = fract(q); return mix(r1(i), r1(i + 1.0), f * f * (3.0 - 2.0 * f)); }
void fragment() {
	vec2 p = (UV - 0.5) * tam; vec2 d = p - vec2(0.0, R - 6.0); float r = length(d) - R; float s = atan(d.x, -d.y) * R; float px = max(fwidth(p.y), 0.0001);
	float u = (s + meio) / (2.0 * meio); vec3 c = vec3(0.0); float a = 0.0; float ex = abs(s) / meio;
	// sombra macia por trás, para ler no claro
	float so = exp(-potz(r / 34.0, 2.0)) * (1.0 - smoothstep(0.75, 1.5, ex)) * 0.42 * max(ver_vida, ver_lume); a = so;
	// placas
	float passo = 2.0 * meio / placas; float iq = floor(u * placas); float x = (fract(u * placas) - 0.5) * passo; float h = passo * 0.5 - 2.6;
	float curva = 1.0 - potz(clamp(abs(x) / h, 0.0, 1.0), 3.0) * 0.45; float ry = (r - 11.0) - (1.0 - curva) * -2.0; float esp = 5.6 * curva;
	float dp = max(abs(x) - h, abs(ry) - esp); float mp = clamp(0.5 - dp / px, 0.0, 1.0) * step(0.0, u) * step(u, 1.0);
	float borda = clamp(1.0 - abs(dp + 1.0) / max(1.1, px), 0.0, 1.0) * step(0.0, u) * step(u, 1.0);
	float cheia = clamp((vida - u) * 2.0 * meio / px + 0.5, 0.0, 1.0); float antes = clamp((rastro - u) * 2.0 * meio / px + 0.5, 0.0, 1.0);
	float brilho = 0.72 + 0.36 * smoothstep(-0.7, 1.0, ry / max(esp, 0.1)) + 0.10 * sin(u * 9.0 + 0.7);
	vec3 marfim = vec3(0.949, 0.910, 0.816); vec3 brasa = vec3(0.90, 0.26, 0.16); float baixa = smoothstep(0.36, 0.2, vida);
	vec3 cp = mix(marfim * brilho, mix(brasa, vec3(1.0, 0.45, 0.25), 0.5 + 0.5 * sin(tempo * 5.0)) * brilho, baixa); cp = mix(cp, vec3(0.45, 0.95, 0.72), cura * 0.8); cp = mix(cp, vec3(1.0, 0.55, 0.4), ferida * 0.6);
	vec3 vazio = vec3(0.03, 0.07, 0.065); vec3 cc = mix(mix(vazio, brasa * 0.95, antes), cp, cheia); float ap = mp * mix(mix(0.55, 0.95, antes), 1.0, cheia) * ver_vida;
	c = c * (1.0 - ap) + cc * ap; a = a * (1.0 - ap) + ap; float ab = borda * (1.0 - cheia) * 0.42 * ver_vida; c = c * (1.0 - ab) + marfim * 0.7 * ab; a = a * (1.0 - ab) + ab;
	// fio de luz
	float rl = r + 7.0; float ponta = 1.0 - smoothstep(0.93, 1.0, ex); float larga = 5.0 + abs(rl) * 1.4; float tem = clamp((lume - u) * 2.0 * meio / larga + 0.5, 0.0, 1.0) * smoothstep(-larga * 0.6, larga * 0.4, s + meio);
	float leito = clamp(1.2 - abs(rl) / 1.1, 0.0, 1.0) * step(ex, 1.0) * 0.5 * ver_lume; c = c * (1.0 - leito) + vec3(0.10, 0.17, 0.155) * leito; a = a * (1.0 - leito) + leito;
	float vivo = 0.86 + 0.14 * ru(s * 0.035 - tempo * 2.2) + 0.10 * ru(tempo * 7.0); float g = mix(0.30, 1.0, aceso);
	float corre = rasante * potz(ru(s * 0.09 - tempo * 9.0), 5.0) * 3.0;
	float fio = exp(-potz(rl / 1.9, 2.0)); float halo = exp(-abs(rl) / 8.5) * 0.34 + exp(-abs(rl) / 24.0) * 0.12;
	vec3 quente = mix(vec3(0.36, 0.62, 0.50), vec3(1.0, 0.66, 0.25), aceso); vec3 miolo = mix(quente, vec3(1.0, 0.95, 0.80), 0.72 * aceso);
	float fl = tem * vivo * g * ver_lume; vec3 luz = miolo * fio * fl * (1.0 + corre) + quente * halo * fl * (0.9 + corre * 0.7) * aceso;
	float xf = s - (lume * 2.0 - 1.0) * meio; float dp2 = length(vec2(xf, rl)); float ex2 = (exp(-dp2 * dp2 / 14.0) + exp(-dp2 / 9.0) * 0.55) * g * ver_lume * step(0.004, lume) * vivo;
	luz += mix(quente, vec3(1.0, 0.95, 0.82), exp(-dp2 / 5.0)) * ex2 * ponta;
	float al = clamp(max(luz.r, max(luz.g, luz.b)), 0.0, 1.0); c = c * (1.0 - al * 0.85) + luz; a = a * (1.0 - al * 0.85) + al * 0.62;
	COLOR = vec4(c, clamp(a, 0.0, 1.0)) * COLOR.a;
}
