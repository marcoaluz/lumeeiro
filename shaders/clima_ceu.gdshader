shader_type sky;
#ifndef LUME_NRM
#define LUME_NRM
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
#endif
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN (base negativa estoura em algumas placas)
// Céu entre as copas: lua com halo, nuvens finas, estrelas, dossel fora de foco com paralaxe; no fim, a aurora.
// Na passagem do cubemap (ambiente, reflexo e cor da névoa ao longe) sai só o degradê com os clarões, bem macio.
#include "res://shaders/clima_comum.gdshaderinc"
uniform sampler2D ruido_tex : filter_linear_mipmap, repeat_enable;
uniform vec3 lua_dir = vec3(0.24, 0.45, -0.86);
uniform vec3 sol_dir = vec3(0.76, 0.2, -0.64);
uniform vec3 horizonte : source_color = vec3(0.1, 0.2, 0.22);
uniform vec3 meio : source_color = vec3(0.04, 0.09, 0.12);
uniform vec3 zenite : source_color = vec3(0.01, 0.02, 0.05);
uniform vec3 chao : source_color = vec3(0.02, 0.03, 0.03);
uniform vec3 lua_cor : source_color = vec3(0.75, 0.87, 1.0);
uniform vec3 quente_cor : source_color = vec3(1.0, 0.55, 0.2);
uniform float lua_e = 1.0;
uniform float halo = 1.0;
uniform float estrelas = 1.0;
uniform float nuvens = 0.5;
uniform float quente = 0.0;      // clarão âmbar das flores rebatido por baixo
uniform float sol = 0.0;         // 0 noite .. 1 aurora
uniform vec3 sol_cor : source_color = vec3(1.0, 0.62, 0.34);
uniform vec3 rosa : source_color = vec3(0.96, 0.62, 0.52);
uniform float sombra = 0.0;      // Urutau na frente da lua
uniform vec3 sombra_pos = vec3(0.0, 0.0, 1.0);  // deslocamento em raios de lua, tamanho
uniform float dossel = 1.0;
uniform float energia = 1.0;
uniform float veu = 0.0;         // 1 quando não há névoa volumétrica para velar o sol e a lua
uniform float t = 0.0;
float h21(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
void sky() {
	vec3 d = EYEDIR; float y = d.y; float ml = max(dot(d, lua_dir), 0.0); float ms = max(dot(d, sol_dir), 0.0);
	vec3 c = mix(horizonte, meio, smoothstep(0.0, 0.32, y)); c = mix(c, zenite, smoothstep(0.22, 0.95, y));
	c = mix(c, chao, smoothstep(0.02, -0.55, y));
	vec3 clar = lua_cor * lua_e * halo;
	float baixo = smoothstep(0.55, -0.1, y);
	vec3 amb = quente_cor * quente * (0.35 + 0.65 * baixo);
	// aurora: ouro em volta do sol, faixa rosada em toda a borda, cinturão lilás do lado oposto
	float faixa = exp(-potz(max(y - 0.02, 0.0) * 3.4, 1.4)); float lado = dot(normalize(d.xz + 1e-4), normalize(sol_dir.xz)) * 0.5 + 0.5;
	vec3 aurora = rosa * faixa * mix(0.30, 0.75, lado * lado) + sol_cor * (potz(ms, 7.0) * 0.6 + potz(ms, 40.0) * 1.3) * (1.0 - 0.6 * veu) * smoothstep(-0.25, 0.1, y);
	if (AT_CUBEMAP_PASS) {
		c += clar * (potz(ml, 5.0) * 0.16 + potz(ml, 26.0) * 0.55) + amb + aurora * sol * 0.8;
		COLOR = clamp(c * energia, vec3(0.0), vec3(80.0));
	} else {
		vec3 base = c; c *= 1.7; float lod = 2.2; vec3 L = lua_dir; float ang = acos(clamp(dot(d, L), -1.0, 1.0));
		c += clar * (potz(ml, 6.0) * 0.13 + potz(ml, 60.0) * 0.24 + exp(-ang * 22.0) * 0.38) + amb * 0.6 + aurora * sol;
		vec2 p = d.xz / (max(y, 0.0) + 0.22); vec2 v = vec2(t * 0.0016, t * 0.0009);
		float n = texture(ruido_tex, p * 0.13 + v).r * 0.62 + texture(ruido_tex, p * 0.37 - v * 1.7 + 0.31).r * 0.38; float nv = smoothstep(0.62 - nuvens * 0.42, 0.98, n) * smoothstep(0.02, 0.3, y);
		vec3 nc = mix(meio * 1.5, lua_cor * lua_e * (0.05 + 0.55 * potz(ml, 10.0)), 0.55); nc = mix(nc, rosa * 0.7 + sol_cor * potz(ms, 5.0) * 1.3, sol);
		// estrelas: pontos redondos, um pouco fora de foco
		if (estrelas > 0.01 && y > 0.05) {
			vec2 g = p * 46.0; vec2 id = floor(g); float a = h21(id); vec2 o = vec2(h21(id + 7.1), h21(id + 3.7)) * 0.6 + 0.2; float r = length(fract(g) - o) / mix(0.5, 1.4, y);
			float b = step(0.86, a) * potz(h21(id + 1.9), 5.0) * smoothstep(0.11, 0.03, r); b *= 0.75 + 0.25 * sin(t * (1.5 + a * 3.0) + a * 60.0);
			c += mix(vec3(0.7, 0.82, 1.0), vec3(1.0, 0.86, 0.7), h21(id + 5.5)) * b * 1.6 * estrelas * (1.0 - nv) * (1.0 - 0.9 * potz(ml, 20.0));
		}
		c = mix(c, nc, nv * 0.75);
		// a lua
		float R = 0.043; vec3 ex = nrm(cross(vec3(0.0, 1.0, 0.0), L)); vec3 ey = cross(L, ex); vec2 q = vec2(dot(d, ex), dot(d, ey)) / R; float lr = length(q); float som = 0.0;
		if (sombra > 0.0 && dot(d, L) > 0.0) { vec2 s = (q - sombra_pos.xy) / sombra_pos.z; if (max(abs(s.x), abs(s.y)) < 1.0) som = textureLod(urutau_tex, vec2(s.x, -s.y) * 0.5 + 0.5, 1.0).r * sombra; }
		if (dot(d, L) > 0.0) {
			float mar = texture(ruido_tex, q * 0.09 + 0.37).r * 0.7 + texture(ruido_tex, q * 0.31).b * 0.3; float disco = smoothstep(1.03, 0.94, lr); float limbo = sqrt(max(1.0 - lr * lr, 0.0));
			c = mix(c, lua_cor * lua_e * mix(0.9, 2.6, smoothstep(0.2, 0.75, mar)) * (0.6 + 0.4 * limbo), disco * (1.0 - nv * 0.55) * smoothstep(0.02, 0.3, lua_e));
		}
		// sol grande e mole na névoa
		float sr = acos(clamp(dot(d, sol_dir), -1.0, 1.0)); c += sol_cor * sol * (smoothstep(0.062, 0.046, sr) * 7.0 + exp(-sr * 16.0) * 1.2) * (1.0 - 0.5 * veu);
		c = mix(c, meio * 0.30, som * 0.94);
		// dossel fora de foco, com paralaxe de verdade (o plano da copa está sobre a câmera)
		if (y > 0.03 && dossel > 0.0) {
			float dist = (COPA_Y + 26.0 - POSITION.y) / y; vec2 w = POSITION.xz + d.xz * dist; float longe = smoothstep(130.0, 420.0, dist);
			float ab = max(exp(-potz(ang / 0.16, 2.0)), sol * 0.85 * exp(-potz(sr / 0.3, 2.0)));
			float cc = copa_corte_em(w) * mix(1.12, 0.35, ab); float f = 1.0 - smoothstep(cc - 0.10, cc + 0.13, copa_posto(w, mix(lod, 4.5, longe)));
			float f2 = 1.0 - smoothstep(cc * 0.75 - 0.08, cc * 0.75 + 0.12, copa_posto(w * 0.63 + 71.0, mix(lod + 1.0, 5.0, longe)));
			float bk = texture(ruido_tex, w / COPA_TAM * 1.7).a * (1.0 - longe); vec3 fundo = mix(horizonte, meio, 0.5) + aurora * sol * 0.35;
			vec3 fc = mix(base * 0.80, fundo * 1.1, longe) + amb * 0.35 + sol_cor * sol * potz(ms, 8.0) * 0.12; fc += clar * potz(ml, 14.0) * 0.10;
			float m = clamp(f * 0.93 + f2 * 0.5, 0.0, 0.97) * dossel * smoothstep(0.03, 0.12, y);
			c = mix(c, fc, m); c += (clar * (0.012 + 0.5 * potz(ml, 16.0)) + aurora * sol * 0.25) * bk * f * 0.5 * dossel * (1.0 - som);
		}
		COLOR = clamp(c * energia, vec3(0.0), vec3(80.0));
	}
}
