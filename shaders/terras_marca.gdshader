shader_type spatial;
render_mode unshaded, blend_mix, cull_front, depth_draw_never, depth_test_disabled, shadows_disabled, fog_disabled;
#include "terras_fx.gdshaderinc"
// Aviso projetado na superfície (chão, água ou ilha). INSTANCE_CUSTOM = (k 0..1, tipo: 0 sombra 1 raio 2 bolha 3 queda, raio, semente).
// Leitura: o anel fino marca ATÉ ONDE pega; o anel grosso vem de fora e se fecha nele: quando se encostam, cai.
uniform sampler2D ruido : filter_linear_mipmap, repeat_enable; uniform sampler2D prof : hint_depth_texture, filter_nearest; varying flat vec4 v_c; varying flat vec3 v_o; varying vec3 v_w;
void vertex() { v_c = INSTANCE_CUSTOM; v_o = MODEL_MATRIX[3].xyz; v_w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
float faixa(float x, float l, float m) { return smoothstep(l + m, l, abs(x)); }
void fragment() {
	vec4 q = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, texture(prof, SCREEN_UV).r, 1.0); vec3 cena = (INV_VIEW_MATRIX * vec4(q.xyz / q.w, 1.0)).xyz; vec3 rd = nrm(v_w - CAMERA_POSITION_WORLD); float longe = length(cena - CAMERA_POSITION_WORLD); float R = v_c.z, k = clamp(v_c.x, 0.0, 1.0);
	if (cena.y < v_o.y - 0.7 && rd.y < -0.0005) { float t = (v_o.y - CAMERA_POSITION_WORLD.y) / rd.y; if (t > 0.0 && t < longe) { cena = CAMERA_POSITION_WORLD + rd * t; longe = t; } } // água transparente: usa o plano da superfície
	vec2 p = cena.xz - v_o.xz; float r = length(p) / R; if (r > 2.6 || abs(cena.y - v_o.y) > 0.8 + R * 0.18) { discard; }
	float a = atan(p.y, p.x), m = 0.012 + longe * 0.0016 / R, al = 0.0; vec3 c = vec3(0.0); float entra = smoothstep(0.0, 0.12, k), urge = smoothstep(0.55, 1.0, k); float pisca = 0.75 + 0.25 * sin(TIME * mix(6.0, 30.0, k)); float fecha = mix(2.35, 1.0, 1.0 - potz(1.0 - k, 1.35)); float s = v_c.w; vec2 u = p / R; float tipo = v_c.y; vec3 viva, quente;
	if (tipo < 0.5) { viva = vec3(1.0, 0.30, 0.05); quente = vec3(1.0, 0.72, 0.30); } else if (tipo < 1.5) { viva = vec3(0.42, 0.48, 1.0); quente = vec3(0.92, 0.95, 1.0); } else if (tipo < 2.5) { viva = vec3(0.10, 0.85, 0.75); quente = vec3(0.80, 1.0, 0.95); } else { viva = vec3(1.0, 0.58, 0.08); quente = vec3(1.0, 0.88, 0.50); }
	// fundo escurecido: dá leitura também no sol
	float mole = mix(0.55, 0.05, k); float disco = smoothstep(1.0 + mole * 0.4, 1.0 - mole, r); float esc = disco * (tipo < 0.5 ? 0.30 + 0.50 * k : 0.30); al = esc * entra; c = vec3(0.004, 0.006, 0.010);
	float dentro = 0.0;
	if (tipo < 0.5) { dentro = 0.0; }
	else if (tipo < 1.5) { float z = abs(texture(ruido, u * 0.30 + s + floor(TIME * 14.0) * 0.17).r - 0.5) + 0.10 * abs(texture(ruido, u * 1.1 - floor(TIME * 20.0) * 0.23).b - 0.5); dentro = smoothstep(0.055, 0.0, z) * smoothstep(1.02, 0.95, r) * (0.25 + 0.9 * k) + exp(-r * r * mix(60.0, 9.0, k)) * k; }
	else if (tipo < 2.5) { vec2 g = u * 5.0 + s * 9.0; vec2 id = floor(g); for (int i = 0; i < 4; i++) { vec2 v = id + vec2(float(i % 2), float(i / 2)) - 0.0; float h = sorte(v.x * 7.0 + v.y * 113.0 + s * 17.0); float vive = fract(TIME * (0.9 + h) + h * 7.0); vec2 o = v + vec2(sorte(h * 71.0), sorte(h * 37.0)); float d = length(g - o); float rb = (0.10 + 0.32 * h) * sqrt(vive) * (0.5 + 0.7 * k); dentro = max(dentro, (smoothstep(0.075, 0.0, abs(d - rb)) + 0.25 * smoothstep(rb, rb * 0.5, d)) * smoothstep(1.0, 0.75, vive)); } dentro *= smoothstep(1.0, 0.86, r) * (0.35 + 0.75 * k); }
	else { float fa = abs(fract(a / 6.28318 * 4.0 + 0.5) - 0.5) * 2.0; float seta = smoothstep(0.03, 0.0, abs(fract(r * 2.6 + TIME * 1.3 - fa * 1.25) - 0.5) - 0.11) * step(fa, 0.40) * smoothstep(1.0, 0.9, r) * smoothstep(0.12, 0.25, r); dentro = seta * (0.55 + 0.5 * k); }
	float alvo = faixa(r - 1.0, 0.018 + 0.02 * urge, m); float traco = step(0.22, fract(a / 6.28318 * 24.0 + TIME * 0.25)); alvo *= mix(traco, 1.0, urge); float cerco = faixa(r - fecha, 0.032 + 0.022 * k, m) * (0.45 + 0.55 * k); float n = texture(ruido, vec2(a * 0.477 + s, r * 0.3)).g; cerco *= 0.75 + 0.5 * n; float queima = smoothstep(1.0, 0.82, r) * urge * (tipo < 0.5 ? 0.10 : 0.30) * pisca + smoothstep(0.55, 1.0, r) * smoothstep(1.02, 0.99, r) * 0.28 * k;
	float luzr = clamp(max(max(alvo, cerco), dentro), 0.0, 1.0); luzr = max(luzr, queima) * entra; vec3 cl = mix(viva, quente, clamp(max(alvo, cerco) * 0.55 * pisca + urge * 0.25, 0.0, 1.0)) * (1.1 + 1.7 * urge * pisca + 0.5 * cerco); c = mix(c, cl, luzr); al = max(al, luzr);
	ALBEDO = c; ALPHA = clamp(al, 0.0, 0.96);
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(60.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
