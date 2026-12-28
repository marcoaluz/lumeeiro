shader_type sky;
// Céu da Copa: lua enorme com mares e crateras, estrelas de verdade, Via Láctea, cúmulos na linha do horizonte que acendem com os relâmpagos; no fim, o sol.
#include "res://shaders/copa_ceu.gdshaderinc"
uniform sampler2D ruido_tex : filter_linear_mipmap, repeat_enable;
uniform sampler2D lua_t : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D lactea_t : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D nuvem_t : filter_linear_mipmap, repeat_enable;
uniform float estrelas = 1.0; uniform float nuvens = 0.5; uniform float dossel = 0.0; uniform float veu = 0.0; uniform float t = 0.0;
vec3 h33(vec3 p) { p = fract(p * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yxz + 33.33); return fract((p.xxy + p.yxx) * p.zyx); }
// estrelas em grade 3D: nada de costura nem polo
vec3 campo(vec3 d, float e, float corte, float tam) {
	vec3 p = d * e; vec3 i = floor(p); vec3 s = vec3(0.0);
	for (int x = -1; x <= 1; x++) for (int y = -1; y <= 1; y++) for (int z = -1; z <= 1; z++) {
		vec3 c = i + vec3(float(x), float(y), float(z)); vec3 h = h33(c); if (h.x < corte) continue; vec3 o = c + 0.5 + (h33(c + 17.0) - 0.5) * 0.7; vec3 od = o / max(length(o), 1e-3); if (abs(length(o) - e) > 0.62) continue;
		float a = length(d - od) * e; float m = (h.x - corte) / (1.0 - corte); float b = exp(-a * a / (tam * tam)) * (0.12 + m * m * m * m * 2.6) + exp(-a / (tam * 2.6)) * 0.10 * m * m * m * m * m; b *= 0.80 + 0.20 * sin(t * (1.2 + h.y * 3.4) + h.z * 60.0); s += b * mix(vec3(0.62, 0.76, 1.0), vec3(1.0, 0.82, 0.62), h.y * h.y);
	}
	return s;
}
void sky() {
	vec3 d = EYEDIR; float y = d.y; vec3 c = ceu_base(d); float clar = 0.0; vec3 L = lua_dir; float ms = max(dot(d, sol_dir), 0.0);
	for (int i = 0; i < 4; i++) { vec2 q = raios[i].xy - POSITION.xz; float k = max(dot(rumo(q), rumo(d.xz)), 0.0); clar += raios[i].z * (pt(k, 26.0) * exp(-max(y, 0.0) * 9.0) + 0.05 * exp(-max(y, 0.0) * 2.0)); }
	if (AT_CUBEMAP_PASS) { vec3 baixo = chao * mix(1.0, 1.25, sol) + sol_cor * sol * 0.20; c = mix(c, baixo, smoothstep(0.03, -0.12, y)); COLOR = clamp((c + vec3(0.55, 0.66, 1.0) * clar * 0.35) * energia, vec3(0.0), vec3(80.0)); }
	else {
		float noite = estrelas * (1.0 - sol); float R = 0.105; float ang = acos(clamp(dot(d, L), -1.0, 1.0)); vec3 ex = cross(vec3(0.0, 1.0, 0.0), L); ex /= max(length(ex), 1e-4); vec3 ey = cross(L, ex); vec2 q = vec2(dot(d, ex), dot(d, ey)) / R; float lr = length(q); float disco = dot(d, L) > 0.0 ? smoothstep(1.015, 0.985, lr) : 0.0;
		if (noite > 0.004 && y > -0.05) {
			float ofusca = 1.0 - 0.80 * exp(-ang * 2.6); float hz = smoothstep(-0.01, 0.22, y); vec3 gz = vec3(0.52, 0.55, 0.65); gz /= length(gz); vec3 gx = cross(gz, vec3(0.30, -0.70, 0.40)); gx /= length(gx); vec3 gy = cross(gz, gx); float lat = asin(clamp(dot(d, gz), -1.0, 1.0)); float lon = atan(dot(d, gy), dot(d, gx)) / 6.28318 + 0.42;
			vec3 lac = textureLod(lactea_t, vec2(lon, clamp(lat / 1.57 + 0.5, 0.01, 0.99)), 0.0).rgb; lac = lac * lac * 0.55 + lac * 0.10; lac *= 0.75 + 0.5 * texture(ruido_tex, vec2(lon * 9.0, lat * 1.6)).a; float denso = clamp(dot(lac, vec3(2.4)), 0.0, 1.0);
			vec3 es = campo(d, 34.0, 0.90, 0.034) * 2.2 + campo(d + 0.013, 78.0, 0.80 - denso * 0.25, 0.055) * 0.85; c += (es * (1.0 - disco) + lac * 0.62) * noite * ofusca * hz;
		}
		// véus altos, muito finos
		vec2 p = d.xz / (max(y, 0.0) + 0.24); float n = texture(ruido_tex, p * vec2(0.10, 0.22) + vec2(t * 0.0016, t * 0.0009)).r * 0.62 + texture(ruido_tex, p * vec2(0.30, 0.62) - vec2(t * 0.0021, 0.0)).b * 0.38; float nv = smoothstep(0.70 - nuvens * 0.34, 1.05, n) * smoothstep(0.02, 0.22, y) * 0.65; vec3 nc = mix(meio * 1.5, lua_cor * lua_e * (0.05 + 0.30 * pt(max(dot(d, L), 0.0), 9.0)), 0.55 * (1.0 - sol)); nc = mix(nc, rosa * 0.85 + sol_cor * pt(ms, 4.0) * 1.2, sol); c = mix(c, nc, nv);
		// a lua
		if (disco > 0.0) { vec3 m = textureLod(lua_t, q * vec2(-0.496, -0.496) + 0.5, 0.0).rgb; float g = m.r; float limbo = sqrt(max(1.0 - lr * lr, 0.0)); c = mix(c, lua_cor * lua_e * (0.03 + g * g * 1.15) * (0.62 + 0.38 * limbo) , disco * (1.0 - nv * 0.5) * (1.0 - smoothstep(0.0, 0.7, sol))); c += lua_cor * g * 0.05 * disco * sol; }
		c += lua_cor * lua_e * halo * (exp(-max(ang - R, 0.0) * 13.0) * 0.13 * (1.0 - disco * 0.7) + exp(-(ang - 0.235) * (ang - 0.235) / 0.0005) * 0.022) * (1.0 - sol);
		// cúmulos distantes na borda do mundo, recortados pela mesma luz
		float az = atan(d.x, -d.z) / 6.28318; float h1 = textureLod(nuvem_t, vec2(az * 3.0 + t * 0.00020, 0.31), 1.0).r, h2 = textureLod(nuvem_t, vec2(az * 5.0 - t * 0.00012, 0.77), 1.0).a, h3 = textureLod(nuvem_t, vec2(az * 9.0 + 0.4, y * 3.0 + 0.2), 1.0).a; float torre = 0.022 + 0.125 * pt(h1, 2.2) + 0.020 * h2 + 0.012 * (h3 - 0.5); float m = smoothstep(torre + 0.006, torre - 0.012, y); float prof = clamp((torre - y) / 0.09, 0.0, 1.0);
		vec3 borda = lua_cor * lua_e * (0.10 + 0.34 * pt(max(dot(rumo(d.xz), rumo(L.xz)), 0.0), 5.0)) * (1.0 - sol) + (sol_cor * (0.35 + 2.2 * pt(ms, 7.0)) + rosa * 0.25) * sol; vec3 mc = mix(horizonte * 0.92, chao, 0.25) * (0.80 + 0.35 * h3) + borda * exp(-prof * 5.0) * (0.45 + 0.85 * h3); mc += vec3(0.62, 0.72, 1.0) * clar * (0.5 + 1.6 * h3) * (0.3 + prof); c = mix(c, mc, m * mix(0.94, 0.80, sol)); c += vec3(0.50, 0.60, 1.0) * clar * 0.28;
		c = mix(c, mix(horizonte, chao, 0.45) + borda * 0.30, smoothstep(0.012, -0.03, y) * 0.75);
		float sr = acos(clamp(dot(d, sol_dir), -1.0, 1.0)); c += sol_cor * sol * (smoothstep(0.060, 0.050, sr) * 7.0 + exp(-sr * 17.0) * 0.85 + exp(-sr * 5.0) * 0.16) * (1.0 - 0.4 * veu); COLOR = clamp(c * energia, vec3(0.0), vec3(80.0));
	}
}
