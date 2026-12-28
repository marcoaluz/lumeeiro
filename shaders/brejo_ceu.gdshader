shader_type sky;
// Céu do Brejo: lua baixa e grande atrás de bancos de névoa, verde-petróleo, poucas estrelas; no fim, a manhã.
#include "res://shaders/brejo_ceu.gdshaderinc"
uniform sampler2D ruido_tex : filter_linear_mipmap, repeat_enable;
uniform vec3 sol_dir = vec3(0.76, 0.2, -0.64); uniform vec3 sol_cor : source_color = vec3(1.0, 0.62, 0.34); uniform vec3 rosa : source_color = vec3(0.96, 0.62, 0.52);
uniform float estrelas = 1.0; uniform float nuvens = 0.5; uniform float sol = 0.0; uniform float dossel = 1.0; uniform float veu = 0.0; uniform float t = 0.0;
float h21(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
void sky() {
	vec3 d = EYEDIR; float y = d.y; float ms = max(dot(d, sol_dir), 0.0); vec3 c = ceu_base(d); float faixa = exp(-pt((max(y - 0.02, 0.0)) * 3.4, 1.4)); vec2 dz = d.xz / max(length(d.xz), 1e-3), sz = sol_dir.xz / max(length(sol_dir.xz), 1e-3); float lado = dot(dz, sz) * 0.5 + 0.5; vec3 aurora = rosa * faixa * mix(0.30, 0.75, lado * lado) + sol_cor * (pt(ms, 7.0) * 0.6 + pt(ms, 40.0) * 1.3) * smoothstep(-0.25, 0.1, y);
	if (AT_CUBEMAP_PASS) { COLOR = clamp((c + aurora * sol * 0.8) * energia, vec3(0.0), vec3(80.0)); }
	else {
		c = c * 1.25 + aurora * sol; vec3 L = lua_dir; float ang = acos(clamp(dot(d, L), -1.0, 1.0)); vec2 p = d.xz / (max(y, 0.0) + 0.20); vec2 v = vec2(t * 0.0018, t * 0.0010);
		// bancos de névoa deitados, em camadas, que cruzam a frente da lua
		float az = atan(d.x, -d.z); float b1 = texture(ruido_tex, vec2(az * 0.36 + t * 0.0011, y * 2.1 + 0.2)).r, b2 = texture(ruido_tex, vec2(az * 0.62 - t * 0.0016, y * 4.3 + 0.6)).b; float banco = smoothstep(0.42, 0.80, b1 * 0.62 + b2 * 0.42) * smoothstep(-0.02, 0.05, y) * smoothstep(0.62, 0.10, y);
		float n = texture(ruido_tex, p * 0.12 + v).r * 0.62 + texture(ruido_tex, p * 0.34 - v * 1.7 + 0.31).r * 0.38; float nv = smoothstep(0.66 - nuvens * 0.40, 1.0, n) * smoothstep(0.05, 0.35, y);
		if (estrelas > 0.01 && y > 0.08) { vec2 g = p * 40.0; vec2 id = floor(g); float a = h21(id); vec2 o = vec2(h21(id + 7.1), h21(id + 3.7)) * 0.6 + 0.2; float r = length(fract(g) - o) / mix(0.5, 1.4, y); float b = step(0.88, a) * pt(h21(id + 1.9), 5.0) * smoothstep(0.11, 0.03, r) * (0.75 + 0.25 * sin(t * (1.5 + a * 3.0) + a * 60.0)); c += mix(vec3(0.75, 0.95, 0.90), vec3(1.0, 0.90, 0.70), h21(id + 5.5)) * b * 1.2 * estrelas * (1.0 - nv) * smoothstep(0.08, 0.35, y) * (1.0 - 0.9 * pt(max(dot(d, L), 0.0), 14.0)); }
		vec3 nc = mix(meio * 1.6, lua_cor * lua_e * (0.04 + 0.45 * pt(max(dot(d, L), 0.0), 10.0)), 0.5); nc = mix(nc, rosa * 0.7 + sol_cor * pt(ms, 5.0) * 1.3, sol); c = mix(c, nc, nv * 0.6);
		// a lua: disco grande, mares, borda comida pela névoa
		float R = 0.066; vec3 ex = cross(vec3(0.0, 1.0, 0.0), L); ex /= max(length(ex), 1e-4); vec3 ey = cross(L, ex); vec2 q = vec2(dot(d, ex), dot(d, ey)) / R; float lr = length(q); float vela = banco * 0.75;
		if (dot(d, L) > 0.0) { float mar = texture(ruido_tex, q * 0.085 + 0.37).r * 0.7 + texture(ruido_tex, q * 0.30).b * 0.3; float disco = smoothstep(1.04, 0.92, lr); float limbo = sqrt(max(1.0 - lr * lr, 0.0)); c = mix(c, lua_cor * lua_e * mix(0.85, 2.1, smoothstep(0.2, 0.75, mar)) * (0.55 + 0.45 * limbo), disco * (1.0 - vela * 0.72) * smoothstep(0.02, 0.3, lua_e)); c += lua_cor * lua_e * halo * (exp(-ang * 15.0) * 0.42 + exp(-(ang - 0.16) * (ang - 0.16) / 0.0009) * 0.030); }
		vec3 bc = mix(horizonte * 1.05, lua_cor * lua_e, 0.05 + 0.30 * exp(-ang * 5.0)); bc = mix(bc, rosa * 0.9 + sol_cor * pt(ms, 6.0) * 1.2, sol * 0.8); c = mix(c, bc, banco * 0.62);
		float sr = acos(clamp(dot(d, sol_dir), -1.0, 1.0)); c += sol_cor * sol * (smoothstep(0.062, 0.046, sr) * 7.0 + exp(-sr * 16.0) * 1.2) * (1.0 - 0.5 * veu); COLOR = clamp(c * energia, vec3(0.0), vec3(80.0));
	}
}
