shader_type sky;
#ifndef LUME_NRM
#define LUME_NRM
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
#endif
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN (base negativa estoura em algumas placas)
// Céu do Campo de Sol: azul fundo, cúmulos (panorama feito em ferramentas/terras/campo_texturas.py), sol baixo, serra azul em camadas.
uniform sampler2D ruido_tex : filter_linear_mipmap, repeat_enable;
uniform sampler2D nuvem_tex : filter_linear_mipmap, repeat_enable;
uniform vec3 sol_dir = vec3(0.36, 0.44, -0.82);
uniform vec3 horizonte : source_color = vec3(0.7, 0.72, 0.7); uniform vec3 meio : source_color = vec3(0.3, 0.5, 0.8); uniform vec3 zenite : source_color = vec3(0.1, 0.25, 0.6); uniform vec3 chao : source_color = vec3(0.2, 0.2, 0.08);
uniform vec3 sol_cor : source_color = vec3(1.0, 0.8, 0.5); uniform vec3 serra_cor : source_color = vec3(0.22, 0.36, 0.60);
uniform float halo = 1.0; uniform float nuvens = 1.0; uniform float sol = 1.0; uniform float energia = 1.0; uniform float serra = 1.0; uniform float t = 0.0;
const float EMAX = 1.309;
void sky() {
	vec3 d = EYEDIR; float y = d.y; float el = asin(clamp(y, -1.0, 1.0)); float ms = max(dot(d, sol_dir), 0.0); float sr = acos(clamp(dot(d, sol_dir), -1.0, 1.0)); vec2 dh = d.xz / max(length(d.xz), 1e-4); vec2 sh = sol_dir.xz / max(length(sol_dir.xz), 1e-4); float lado = dot(dh, sh) * 0.5 + 0.5;
	vec3 hz = mix(horizonte * vec3(0.80, 0.92, 1.12), horizonte * vec3(1.18, 1.02, 0.80), lado * lado); vec3 c = mix(hz, meio, smoothstep(0.0, 0.42, y)); c = mix(c, zenite, smoothstep(0.25, 0.95, y)); c = mix(c, chao, smoothstep(0.015, -0.35, y));
	vec3 cl = sol_cor * sol * halo; float az = atan(d.x, -d.z) / 6.2831853;
	if (AT_CUBEMAP_PASS) {
		vec3 n = textureLod(nuvem_tex, vec2(az, 1.0 - potz(clamp((el - 0.012) / EMAX, 0.0, 1.0), 0.625)), 5.0).rgb; float cob = n.b * nuvens * step(0.0, y); c = mix(c, sol_cor * sol * n.r * 1.7 + meio * n.g * 0.9, cob * 0.8);
		c += cl * (potz(ms, 4.0) * 0.14 + potz(ms, 24.0) * 0.35); COLOR = clamp(c * energia, vec3(0.0), vec3(80.0));
	} else {
		c += cl * (potz(ms, 5.0) * 0.05 + potz(ms, 26.0) * 0.12 + potz(ms, 300.0) * 0.25);
		// cirros finos lá em cima
		vec2 p = d.xz / (max(y, 0.0) + 0.16); float ci = textureLod(ruido_tex, vec2(p.x * 0.10 + p.y * 0.035, p.y * 0.40) + t * 0.0004, 1.0).r * 0.6 + textureLod(ruido_tex, vec2(p.x * 0.31, p.y * 0.95 + p.x * 0.2) - t * 0.0006, 1.0).b * 0.4; ci = smoothstep(0.52, 0.92, ci) * smoothstep(0.12, 0.45, y) * nuvens; c = mix(c, vec3(0.95, 0.95, 0.96) * (0.75 + 0.8 * potz(ms, 6.0)) + cl * 0.12, ci * 0.42);
		// cúmulos
		float u = az + t * 0.000018; float v = 1.0 - potz(clamp((el - 0.012) / EMAX, 0.0, 1.0), 0.625); if (el > 0.012 && el < EMAX) { vec3 n = textureLod(nuvem_tex, vec2(u, v), 0.0).rgb; float cob = smoothstep(0.02, 0.9, n.b) * nuvens; float fio = potz(ms, 10.0) * (1.0 - n.b) * n.b * 5.0; vec3 nc = sol_cor * sol * (n.r * 2.9 + fio) + mix(meio, vec3(0.62, 0.68, 0.80), 0.55) * n.g * 0.85; nc = mix(nc, hz * 1.05, smoothstep(0.26, 0.02, el) * 0.55); c = mix(c, nc, cob); }
		// sol
		float disco = smoothstep(0.024, 0.018, sr); c += sol_cor * sol * (disco * 5.0 + exp(-sr * 30.0) * 0.75 + exp(-sr * 9.0) * 0.13);
		// serra: três cristas, a mais funda quase da cor do ar
		if (serra > 0.0 && el < 0.45) { for (int i = 0; i < 3; i++) { float f = float(i); float a = az * (2.0 + f) + f * 0.37; float r = textureLod(ruido_tex, vec2(a, 0.13 + f * 0.31), 3.0).r; float r2 = textureLod(ruido_tex, vec2(a * 2.0 + 0.3, 0.71 + f * 0.17), 2.0).g; float r3 = textureLod(ruido_tex, vec2(a * 6.0, 0.37 + f * 0.21), 1.5).b; float cr = 0.55 * potz(1.0 - abs(r * 2.0 - 1.0), 1.6) + 0.30 * (1.0 - abs(r2 * 2.0 - 1.0)) + 0.15 * r3; float h = mix(vec3(0.115, 0.075, 0.035)[i], vec3(0.330, 0.195, 0.095)[i], clamp(cr * 1.25 - 0.22, 0.0, 1.0)); float m = smoothstep(h + 0.0022, h - 0.0022, el); float fundo = clamp((h - el) / 0.20, 0.0, 1.0); float dob = textureLod(ruido_tex, vec2(a * 5.0, el * 1.4 + f), 1.5).a; vec3 k = mix(serra_cor * vec3(1.35, 1.12, 0.90)[i], serra_cor * vec3(1.15, 0.88, 0.70)[i], dob); k = mix(k, hz * 0.92, clamp(vec3(0.55, 0.40, 0.30)[i] + fundo * 0.55, 0.0, 0.95)); k += cl * potz(ms, 6.0) * vec3(0.16, 0.12, 0.08)[i]; c = mix(c, k, m * serra); } }
		COLOR = clamp(c * energia, vec3(0.0), vec3(80.0));
	}
}
