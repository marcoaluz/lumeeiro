shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_never, shadows_disabled, specular_schlick_ggx;
#include "bicho_rig.gdshaderinc"
#include "heroi_comum.gdshaderinc"
// Asas dos bichos das quatro terras: cópias da mesma asa em instantes vizinhos fazem o borrão. UV2 = (cópia, índice: 0 frente, 1 trás, 3 zumbido, 4 rastro)
uniform sampler2D nervura : filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec3 tom : source_color = vec3(0.70, 0.86, 0.85); uniform vec3 veia : source_color = vec3(0.10, 0.06, 0.04); uniform vec3 brilho_cor : source_color = vec3(0.6, 0.85, 0.9); uniform vec4 mancha : source_color = vec4(0.0); // mancha perto da ponta
uniform vec3 faixa1 : source_color = vec3(0.0); uniform vec3 faixa2 : source_color = vec3(0.0); uniform vec3 faixa3 : source_color = vec3(0.0); uniform float pintada = 0.0; // leque colorido do gafanhoto
uniform float freq = 41.0; uniform float espessura = 1.0; uniform float espalha = 0.9; uniform float defasa = 1.6; uniform float n_copias = 3.0; uniform float recolhe = 1.2; uniform float leque = 0.0; uniform float vidro = 1.0; uniform float proprio = 0.04;
varying vec2 v_i; varying float v_vel; varying float v_mov;
void vertex() {
	float lado = CUSTOM0.w < 0.0 ? -1.0 : 1.0; vec3 o = CUSTOM0.xyz, p = VERTEX, n = NORMAL; float idx = UV2.y; v_i = UV2; v_vel = 0.0; v_mov = 0.0;
	if (idx > 3.5) { p.z = o.z + (p.z - o.z) * (0.15 + asa2.w * 2.2); v_vel = asa2.w; }
	else if (idx > 2.5) { p.xy += vec2(lado * p.x > 0.0 ? lado : lado, 0.0) * 0.014 * sin(TIME * 90.0 + UV2.x * 9.0 + UV.y * 9.0); v_vel = asa.z; }
	else {
		float rec = idx > 0.5 ? asa2.y : asa2.x; float mov = asa.x * (1.0 - rec); float ph = TIME * freq + vivo.y * 7.0 + idx * defasa - UV2.x * espalha; float a = (asa.y * (1.0 - 0.85 * rec) + mov * sin(ph) - 0.14 * mov * cos(ph) * UV.x); vec3 q = p - o; q.x *= lado; n.x *= lado;
		float yaw = -recolhe * rec * CUSTOM1.w * (leque > 0.5 ? 1.5 : 1.0); mat3 r = giro(vec3(0.0, 0.0, 1.0), a) * giro(vec3(0.0, 1.0, 0.0), yaw) * giro(vec3(1.0, 0.0, 0.0), asa2.z * cos(ph) * step(0.04, mov)); if (leque > 0.5) { q *= mix(1.0, 0.86, rec); q.y += rec * 0.05 * sin(UV.y * 40.0) * UV.x; } q = r * q; n = r * n; q.x *= lado; n.x *= lado; p = q + o; v_vel = abs(cos(ph)); v_mov = clamp(mov * 2.6, 0.0, 1.0);
	}
	if (vivo.x > 0.0) { p += vec3(sin(TIME * 131.0 + p.z * 9.0), cos(TIME * 117.0 + p.z * 7.0), 0.0) * vivo.x * 0.022; } VERTEX = p; NORMAL = n;
}
void fragment() {
	if (colado(VERTEX, FRAGCOORD.xy)) discard;
	float vida = asa.w * (1.0 - smoothstep(0.35, 0.75, luz.z)); ROUGHNESS = 0.4; SPECULAR = 0.3;
	if (v_i.y > 3.5) { float x = 1.0 - abs(UV.y * 2.0 - 1.0); ALBEDO = brilho_cor; EMISSION = brilho_cor * 3.6 * (0.4 + potz(1.0 - UV.x, 3.0)); ALPHA = clamp(potz(x, 1.5) * potz(1.0 - UV.x, 1.6) * v_vel * vida, 0.0, 1.0); }
	else if (v_i.y > 2.5) { float on = 0.5 + 0.5 * sin(TIME * 30.0 - v_i.x * 7.0); float x = potz(max(1.0 - abs(UV.x * 2.0 - 1.0), 0.0), 1.4) * smoothstep(0.0, 0.3, UV.y) * smoothstep(1.0, 0.7, UV.y); ALBEDO = brilho_cor * 0.6; EMISSION = brilho_cor * (0.22 + 0.9 * luz.x); ALPHA = clamp(x * on * (0.20 - 0.13 * v_i.x + 0.25 * luz.x) * v_vel * vida, 0.0, 1.0); }
	else {
		vec4 x = texture(nervura, UV); vec3 n = FRONT_FACING ? NORMAL : -NORMAL; n = nrm(n + (x.b - 0.5) * 0.16 * vec3(1.0, 0.6, 0.0)); NORMAL = n; float c = clamp(dot(n, VIEW), 0.0, 1.0), fr = potz(1.0 - c, 3.0), ve = x.r; float ult = v_i.x < 0.001 ? 1.0 : 0.0;
		vec3 ir = texture(pelicula, vec2(mix(0.35, 1.0, c), fract(x.g * 1.3 + x.b * 0.35 + UV.x * 0.55))).rgb; vec3 rw = mat3(INV_VIEW_MATRIX) * reflect(-VIEW, n); vec3 cor = mix(tom, veia, ve); float al = (0.065 * vidro + 0.62 * ve * ve + 0.30 * fr) * espessura;
		if (mancha.a > 0.0) { float m = smoothstep(0.018, 0.004, abs(UV.x - 0.855) - 0.030) * smoothstep(0.17, 0.12, fract(UV.y * 2.0) ); cor = mix(cor, mancha.rgb, m); al = max(al, m * 0.95); }
		if (pintada > 0.5) { float r = UV.x + (x.b - 0.5) * 0.03; vec3 pt = mix(faixa1, faixa2, smoothstep(0.22, 0.60, r)); pt = mix(pt, faixa3, smoothstep(0.62, 0.66, r) * smoothstep(0.88, 0.80, r)); float cl = smoothstep(0.84, 0.92, r); cor = mix(pt * (1.0 - 0.55 * ve), mix(tom, veia, ve), cl); al = mix(0.90, al, cl); cor *= 0.8 + 0.4 * smoothstep(0.3, 0.7, fract(UV.y * 7.0 + 0.25)); }
		float peso = mix(ult, mix(1.0 / max(n_copias, 1.0), 0.85, ult * 0.45), v_mov); vec3 rf = min(mata_em_volta(rw, 0.35), vec3(0.7));
		ALBEDO = cor; BACKLIGHT = cor * (pintada > 0.5 ? 0.6 : 0.35); EMISSION = rf * mix(ir * 1.3, vec3(0.2), ve) * (0.25 + 1.1 * fr) * vidro + cor * proprio + brilho_cor * (0.05 + 0.9 * luz.x) * (0.35 * fr + 0.25 * ve) + ir * (0.04 + 0.16 * fr) * vidro + vec3(1.0, 0.85, 0.62) * luz.y * 0.4;
		ALPHA = clamp(al * x.a * peso * vida * mix(1.0, 0.80, v_vel * v_mov), 0.0, 1.0);
	}
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
