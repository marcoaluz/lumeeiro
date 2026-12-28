shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap;
#ifndef LUME_NRM
#define LUME_NRM
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
#endif
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN (base negativa estoura em algumas placas)
// Asas da louva: leque que abre. K = (fração do ângulo, raio, tipo). Olhos falsos na asa de trás.
uniform float lado = 1.0; uniform float abre = 0.0; uniform float tempo = 0.0; uniform float vibra = 0.0; uniform float some = 0.0; uniform float brilho = 1.0; uniform sampler2D casca : source_color, filter_linear_mipmap_anisotropic, repeat_enable; varying vec2 q; varying float tp; varying vec3 wp;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float rd(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
vec3 ponto(float a, float r, float t) {
	float ab = smoothstep(0.0, 1.0, abre);
	if (t < 0.5) { // tégmina: folha estreita e abaulada que cobre o abdome
		float L = 5.6; float w = 0.95 * potz(sin(clamp(potz(r, 0.62), 0.0, 1.0) * 3.0), 0.75) * (1.0 + 0.05 * sin(r * 37.0)); float x = (a - 0.32) * w * 1.45; vec3 p = vec3(x, 0.30 * (1.0 - a * 1.3) * w - 0.35 * a * a * w + 0.05 * sin(r * 22.0) * a, r * L); 
		float g = ab * 1.45; float e = ab * 1.05; p.xy = vec2(p.x * cos(ab * 0.8) - p.y * sin(ab * 0.8), p.x * sin(ab * 0.8) + p.y * cos(ab * 0.8)); p = vec3(p.x * cos(g) + p.z * sin(g), p.y, -p.x * sin(g) + p.z * cos(g)); p.yz = vec2(p.y * cos(e) + p.z * sin(e), -p.y * sin(e) + p.z * cos(e)); p.y += r * ab * 1.6; return p; }
	float L = 7.0 * (1.0 - 0.30 * a * a + 0.035 * sin(a * 40.0) * smoothstep(0.7, 1.0, r)); float ang = mix(0.10, 1.42, ab) * (a - 0.0); float dobra = (abs(fract(a * 14.0) - 0.5) - 0.25) * mix(0.55, 0.16, ab) * r; float ini = mix(1.52, 0.22, ab); float an = ini + mix(-ang * 0.15, ang, ab);
	// aberto: leque quase de pé, virado para a frente
	vec3 fe = vec3(cos(an) * r * L * 0.12 + a * 0.10 * r, 0.16 + dobra * 0.5, r * L * 0.82); vec3 ap = vec3(cos(an) * r * L, sin(an) * r * L * 0.96, 0.55 * r * r * L * 0.35 - 0.25 * r + dobra * 1.5 + 0.35 * sin(a * 3.0) * r); return mix(fe, ap, ab); }
void vertex() {
	q = UV; tp = CUSTOM0.z; float a = CUSTOM0.x, r = CUSTOM0.y; vec3 p = ponto(a, r, tp); vec3 pa = ponto(a + 0.008, r, tp) - p, pr = ponto(a, r + 0.01, tp) - p; vec3 n = nrm(cross(pr, pa) + vec3(0.0, 1e-5, 0.0)); if (r < 0.01) n = vec3(0.0, 1.0, 0.0);
	p.z += (sin(tempo * 55.0 + a * 9.0) * 0.10 + sin(tempo * 1.7 + a * 3.0) * 0.06) * r * vibra; p.x *= lado; n.x *= lado; VERTEX = p; NORMAL = n; wp = (MODEL_MATRIX * vec4(p, 1.0)).xyz;
}
bool colado(vec3 v, vec2 px) { return fract(52.9829189 * fract(dot(px, vec2(0.06711056, 0.00583715)))) < smoothstep(4.6, 1.8, length(v)); } // some em pontilhado quando passa rente à câmera, para não tapar a tela
void fragment() {
	if (!IN_SHADOW_PASS && colado(VERTEX, FRAGCOORD.xy)) discard;
	vec3 n = NORMAL; if (dot(n, VIEW) < 0.0) n = -n; NORMAL = n; vec3 c; vec3 e = vec3(0.0); float a = q.x, r = q.y; float tr = 0.5;
	if (tp < 0.5) { float me = smoothstep(0.02, 0.0, abs(a - 0.32)); float v = abs(fract(r * 13.0 - abs(a - 0.32) * 5.0) - 0.5); float ve = smoothstep(0.07, 0.02, v); float m = rd(vec2(a * 8.0, r * 22.0)) * 0.6 + rd(vec2(a * 40.0, r * 110.0)) * 0.4; c = mix(vec3(0.20, 0.125, 0.065), vec3(0.36, 0.20, 0.145), smoothstep(0.2, 0.9, m)); c = mix(c, vec3(0.16, 0.085, 0.05), max(me, ve * 0.55)); float ma = smoothstep(0.62, 0.72, rd(vec2(a * 3.0 + 4.0, r * 7.0))); c = mix(c, vec3(0.09, 0.05, 0.035), ma * 0.75); c = mix(c, vec3(0.42, 0.32, 0.23), smoothstep(0.86, 1.0, a) * 0.6); tr = 0.35; }
	else { float raio = smoothstep(0.10, 0.02, abs(fract(a * 14.0) - 0.5)) ; float cel = smoothstep(0.08, 0.02, abs(fract(r * 26.0 + floor(a * 28.0) * 0.37) - 0.5)); vec2 p = vec2(a * 1.9 * r, r) - vec2(0.62, 0.62); p.x = (a - 0.42) * 1.75 * r; p.y = r - 0.60; float d = length(p * vec2(1.0, 1.05)) + 0.012 * (rd(q * vec2(60.0, 40.0)) - 0.5);
		c = mix(vec3(0.26, 0.035, 0.018), vec3(0.46, 0.13, 0.03), smoothstep(0.1, 0.75, r + 0.25 * rd(q * vec2(9.0, 5.0)))); c = mix(c, vec3(0.13, 0.03, 0.05), smoothstep(0.86, 0.97, r + 0.03 * sin(a * 88.0)));
		c = mix(c, vec3(0.62, 0.40, 0.11), smoothstep(0.30, 0.285, d)); c = mix(c, vec3(0.05, 0.018, 0.03), smoothstep(0.265, 0.25, d)); float esp = atan(p.y, p.x); c = mix(c, vec3(0.50, 0.20, 0.035) * (0.6 + 0.6 * rd(vec2(esp * 14.0, d * 20.0))), smoothstep(0.215, 0.20, d) * smoothstep(0.115, 0.13, d)); c = mix(c, vec3(0.008, 0.004, 0.012), smoothstep(0.13, 0.118, d)); c = mix(c, vec3(0.75, 0.86, 1.0), smoothstep(0.045, 0.02, length(p - vec2(-0.045, 0.055)))); c *= 1.0 - 0.5 * raio * step(0.0, 0.5); c *= 1.0 - 0.22 * cel; tr = 0.8; e = c * c * 0.22 * smoothstep(0.32, 0.2, d) * abre; }
	if (some > 0.001) { vec3 f = texture(casca, wp.xz * 0.12 + wp.y * vec2(0.07, 0.11)).rgb; float r2 = rd(wp.xz * 0.9 + wp.y * 0.8) * 0.7 + rd(wp.zy * 3.0) * 0.3; float on = smoothstep(r2 - 0.12, r2 + 0.02, some * 1.15); c = mix(c, f * vec3(0.55, 0.5, 0.36), on); e *= 1.0 - on; float inv = smoothstep(0.55, 1.0, some) * 0.90; float an = fract(52.9829189 * fract(dot(floor(FRAGCOORD.xy), vec2(0.06711056, 0.00583715)))); if (an < inv) discard; }
	ALBEDO = c; BACKLIGHT = c * tr; ROUGHNESS = 0.55; SPECULAR = 0.35; EMISSION = e * brilho; RIM = 0.1;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
