shader_type spatial;
// Mar de nuvens marchado: um relevo de cúmulos com miolo denso e borda de fiapo. Um retângulo do tamanho da tela; quem não cruza a camada sai logo.
// A profundidade da cena corta o raio, então galhos e ilhas entram na nuvem sem linha de corte.
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, depth_test_disabled, shadows_disabled, fog_disabled;
#include "res://shaders/copa_ceu.gdshaderinc"
uniform sampler2D fundo_t : hint_depth_texture, filter_nearest, repeat_disable;
uniform sampler2D nuvem_t : filter_linear_mipmap, repeat_enable;
uniform sampler2D sombra_t : filter_linear, repeat_disable;
uniform int passos = 40;
uniform float relogio = 0.0;
uniform vec4 flores[5]; uniform float forca[5];
uniform vec3 mae_pos = vec3(0.0); uniform float mae = 0.0; uniform float mae_r = 0.0;
uniform vec3 heroi = vec3(0.0, -99.0, 0.0); uniform float heroi_e = 0.0;
uniform vec3 lua_luz = vec3(-0.26, 0.5, -0.82);
const float TOPO = 36.0; const float FUNDO = -17.0;
void vertex() { POSITION = vec4(VERTEX.xy, 1.0, 1.0); }
float alt_n(vec2 p, float t, float fino) {
	float l = log2(max(t * 0.0026, 0.02)); vec2 v = vec2(relogio * 0.85, relogio * 0.32); float a = textureLod(nuvem_t, (p + v) / 310.0, max(l + 1.72, 0.0)).r; float b = textureLod(nuvem_t, (p.yx * vec2(1.0, -1.0) + v.yx * 1.5) / 121.0, max(l + 3.08, 0.0)).a; float h = -9.8 + 13.0 * a + 5.2 * (b - 0.45);
	float longe = smoothstep(210.0, 460.0, length(p)); h += longe * (a * a * 34.0 - 3.0 + b * 5.0);
	if (fino > 0.0) h += (textureLod(nuvem_t, (p + v * 2.6) / 23.0, max(l + 5.5, 0.0)).b - 0.5) * 1.5 * fino;
	return h;
}
void fragment() {
	float z = textureLod(fundo_t, SCREEN_UV, 0.0).r; vec4 qv = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, max(z, 1e-6), 1.0); vec3 vp = qv.xyz / (abs(qv.w) > 1e-7 ? qv.w : 1e-7); float tmax = z < 1e-6 ? 1200.0 : length(vp); vec3 rd = (INV_VIEW_MATRIX * vec4(vp / max(length(vp), 1e-5), 0.0)).xyz; vec3 ro = CAMERA_POSITION_WORLD;
	float ry = abs(rd.y) < 1e-4 ? (rd.y < 0.0 ? -1e-4 : 1e-4) : rd.y; float ta = (TOPO - ro.y) / ry, tb = (FUNDO - ro.y) / ry; float t = max(min(ta, tb), 0.0), tf = min(min(max(ta, tb), tmax), 1000.0); if (ro.y < TOPO && ro.y > FUNDO) t = 0.0;
	if (tf <= t) discard;
	float jit = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715)))); float ant = t; bool dentro = false; float T = 1.0; vec3 C = vec3(0.0); vec3 luz_s = vec3(0.0); float ao = 1.0; vec3 L = lua_luz; float tm = 0.0;
	float ml = max(dot(rd, L), 0.0), ms = max(dot(rd, sol_dir), 0.0); vec3 ouro = vec3(1.0, 0.60, 0.20); vec3 ncol = vec3(0.0); float fios = 0.0;
	for (int i = 0; i < passos; i++) {
		vec3 p = ro + rd * t; float h = alt_n(p.xz, t, 1.0); float dh = length(p.xz - heroi.xz); h -= 3.4 * exp(-dh * dh / 26.0) * smoothstep(9.0, 1.0, heroi.y); float acima = p.y - h;
		if (acima > 0.0 && !dentro) { ant = t; t += max(acima * 1.15, 0.35 + t * 0.010) * (0.85 + 0.3 * jit); if (t > tf) break; continue; }
		if (!dentro) { // achou a pele: refina e calcula a luz uma vez
			float a = ant, b = t; for (int k = 0; k < 4; k++) { float m = (a + b) * 0.5; vec3 pm = ro + rd * m; if (pm.y - alt_n(pm.xz, m, 1.0) > 0.0) a = m; else b = m; }
			t = b; p = ro + rd * t; dentro = true; tm = t; float e = 0.9 + t * 0.010; float hx = alt_n(p.xz + vec2(e, 0.0), t, 0.6) - alt_n(p.xz - vec2(e, 0.0), t, 0.6), hz = alt_n(p.xz + vec2(0.0, e), t, 0.6) - alt_n(p.xz - vec2(0.0, e), t, 0.6); vec3 n = vec3(-hx, 2.0 * e, -hz); n /= max(length(n), 1e-5);
			vec3 sb = textureLod(sombra_t, (p.xz * 2.0 + 544.5) / 1088.0, 0.0).rgb; float dentro_m = step(max(abs(p.x), abs(p.z)), 268.0); sb *= dentro_m; float s1 = alt_n(p.xz + L.xz * 7.0, t, 0.0) - (p.y + L.y * 7.0), s2 = alt_n(p.xz + L.xz * 20.0, t, 0.0) - (p.y + L.y * 20.0); float som = 1.0 - clamp(max(s1, s2) * 0.22 + 0.10, 0.0, 0.85);
			float vale = textureLod(nuvem_t, (p.xz + vec2(relogio * 0.85, relogio * 0.32)) / 310.0, 2.0).g; ao = smoothstep(-0.30, 0.16, (p.y + 9.8) / 13.0 - vale) * (1.0 - 0.45 * sb.b);
			float dif = clamp((dot(n, L) + 0.35) / 1.35, 0.0, 1.0); luz_s = lua_cor * lua_e * (dif * dif * 0.80 * som * (1.0 - 0.80 * sb.r)) * (1.0 - sol);
			if (sol > 0.001) { vec3 S = sol_dir; vec2 sx = rumo(S.xz); float q1 = alt_n(p.xz + sx * 9.0, t, 0.0) - (p.y + 2.2), q2 = alt_n(p.xz + sx * 30.0, t, 0.0) - (p.y + 6.0); float ss = 1.0 - clamp(max(q1, q2) * 0.20 + 0.10, 0.0, 0.9); float ds = clamp((dot(n, vec3(S.x, 0.30, S.z)) + 0.25) / 1.25, 0.0, 1.0); luz_s += sol_cor * sol * ds * ss * (1.0 - 0.72 * sb.g) * 2.4; }
			for (int k = 0; k < 4; k++) { if (forca[k] <= 0.0) continue; float d = distance(p, flores[k].xyz); luz_s += ouro * forca[k] * (3.4 / (1.0 + d * d * 0.0052)) * (0.35 + 0.65 * clamp(dot(n, (flores[k].xyz - p) / max(d, 0.1)), 0.0, 1.0)); float x = (length(p.xz - flores[k].xz) - flores[k].w + 4.0) / 3.6; luz_s += ouro * exp(-x * x) * forca[k] * smoothstep(1.0, 8.0, flores[k].w) * smoothstep(82.0, 55.0, flores[k].w) * 0.9; }
			if (mae > 0.001) { float d = distance(p.xz, mae_pos.xz); float x = (d - mae_r) / 14.0; luz_s += ouro * mae * (exp(-d / 150.0) * 1.5 * smoothstep(mae_r + 4.0, mae_r - 40.0, d) + exp(-x * x) * 0.9) * (0.45 + 0.55 * clamp(dot(n, vec3((mae_pos.xz - p.xz) / max(d, 1.0), 0.5).xzy), 0.0, 1.0)); }
			luz_s += ouro * heroi_e * 0.75 / (1.0 + dh * dh * 0.09) * smoothstep(14.0, 2.0, heroi.y);
		}
		float den = clamp(-acima / (1.1 + t * 0.006), 0.05, 1.0) * mix(0.30, 1.0, smoothstep(1.5, 9.0, t)); float ds = 0.55 + t * 0.012; float a = 1.0 - exp(-den * ds * 1.05); a = min(a, 1.0) * smoothstep(0.0, 1.0, (tf - t) / ds + 0.4);
		float fundo_n = clamp(-acima * 0.16, 0.0, 1.0); vec3 amb = mix(chao, meio * 1.4 + chao * 0.25, fundo_n * 0.6 + (1.0 - ao) * 0.6) * (0.16 + 0.74 * ao); vec3 c = amb + luz_s * (1.0 - fundo_n * 0.5) + lua_cor * lua_e * (1.0 - sol) * exp(min(acima, 0.0) * 0.9) * (0.04 + 0.95 * pt(ml, 7.0)) * 0.55 * mix(1.0, 0.16, smoothstep(50.0, 260.0, t)) + sol_cor * sol * exp(min(acima, 0.0) * 0.8) * pt(ms, 6.0) * 2.4 * mix(1.0, 0.45, smoothstep(80.0, 400.0, t)) + rosa * sol * 0.06 * ao;
		for (int k = 0; k < 4; k++) if (raios[k].z > 0.0) { float d = distance(p.xz, raios[k].xy); float veio = textureLod(nuvem_t, p.xz / 90.0 + raios[k].w * 7.0, 1.0).r; c += vec3(0.58, 0.68, 1.0) * raios[k].z * (exp(-d / 46.0) * (0.4 + 2.6 * veio * veio) * 2.2 + exp(-d / 190.0) * 0.30); }
		C += T * a * c; T *= 1.0 - a; t += ds; if (T < 0.03 || t > tf) break;
	}
	float A = 1.0 - T; if (A < 0.004) discard;
	vec3 c = C / A; float far = 1.0 - exp(-max(tm - 25.0, 0.0) * 0.0030); vec3 ar = ceu_base(vec3(rumo(rd.xz) * 0.9995, 0.03).xzy) * 0.92; c = mix(c, mix(ar, chao, 0.30), far * 0.86); ALBEDO = c * energia; ALPHA = clamp(A * smoothstep(1000.0, 640.0, tm), 0.0, 1.0);
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(60.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
