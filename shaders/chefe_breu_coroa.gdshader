shader_type spatial;
render_mode cull_disabled;
#include "chefe_breu_comum.gdshaderinc"
// A coroa: chifres dos lumeeiros mortos. A película do herói, só que apagada, com pó e trincas; um ainda guarda brasa. Besouro não fluoresce: no meio do ciano a coroa fica escura e seca. CUSTOM1.w = tipo (0 chifre, 1 fio de teia, 2 cera); UV = (altura, qual); UV2 = (brasa, sorteio)
uniform sampler2D pelicula : source_color, filter_linear, repeat_disable; uniform sampler2D velho : filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D reflexo : source_color, filter_linear_mipmap, repeat_enable;
uniform float brasa = 1.0; uniform float solta = 0.0; // solta 0..1: o fio se desfaz quando a coroa cai
varying vec4 v_p; varying vec4 v_n; varying vec3 v_w;
void vertex() { v_p = CUSTOM0; v_n = CUSTOM1; v_w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	if (!IN_SHADOW_PASS && colado(VERTEX, FRAGCOORD.xy)) discard;
	float tipo = v_n.w; vec3 p = v_p.xyz, n0 = nrm(v_n.xyz); vec3 w = n0 * n0; w *= w; w /= max(w.x + w.y + w.z, 1e-4); vec4 ve = tres(velho, p * 0.16 + UV2.y * 5.0, w), fn = tres(velho, p * 0.55 + UV2.y, w); vec3 N = nrm(NORMAL); if (!FRONT_FACING) N = -N; NORMAL = N;
	if (tipo > 0.5 && solta > 0.0 && fn.b * 0.6 + ve.r * 0.4 < solta * 1.1) discard; if (poeira(smoothstep(0.35, 1.0, some), FRAGCOORD.xy, fn.b)) discard;
	float nv = clamp(dot(N, nrm(VIEW)), 0.0, 1.0); vec3 nw = nrm((INV_VIEW_MATRIX * vec4(N, 0.0)).xyz); vec3 k, em = vec3(0.0); float ru, me = 0.0, sp = 0.5, ao = COLOR.a; float mudo = 1.0 - smoothstep(0.0, 0.75, some);
	vec3 rw = (INV_VIEW_MATRIX * vec4(reflect(-nrm(VIEW), N), 0.0)).xyz; float vela = smoothstep(0.0, 0.7, luz);
	if (tipo < 0.5) { // chifre
		float al = UV.x; vec3 fi = texture(pelicula, vec2(clamp(nv, 0.01, 0.99), clamp(mix(0.50, 0.84, smoothstep(0.15, 0.75, UV2.y)) + 0.14 * al + (ve.r - 0.5) * 0.22, 0.02, 0.92))).rgb; float lu = dot(fi, vec3(0.3, 0.55, 0.15)); fi = mix(vec3(lu), fi, 0.62); float po = smoothstep(0.38, 0.72, ve.r + 0.35 * nw.y * (1.0 - al) + 0.25 * COLOR.g) * 0.75 + 0.22; float tri = smoothstep(0.16, 0.03, ve.a) * smoothstep(0.35, 0.65, fn.r + 0.25 * (1.0 - al));
		k = mix(fi * 0.30, vec3(0.062, 0.048, 0.034) * (0.6 + 0.7 * fn.b), po); k = mix(k, vec3(0.10, 0.075, 0.045), smoothstep(0.10, 0.0, al) * 0.8); k *= 1.0 - 0.8 * tri; me = mix(0.80, 0.0, po); ru = mix(0.30 + 0.15 * fn.b, 0.80, po); ao *= 1.0 - 0.5 * tri;
		em = textureLod(reflexo, vec2(atan(rw.x, -rw.z) * 0.1591549, acos(clamp(rw.y, -1.0, 1.0)) * 0.3183099), ru * 6.0).rgb * fi * (1.0 - po) * ao * mix(0.08, 0.22, vela);
		float fogo = UV2.x * brasa * (0.62 + 0.24 * sin(tempo * 1.1) + 0.14 * sin(tempo * 2.7 + 1.0)); em += vec3(1.0, 0.42, 0.05) * fogo * (tri * 2.6 + smoothstep(0.40, 0.05, ve.a) * 0.55 + 0.10 * potz(nv, 2.0) + smoothstep(0.80, 1.0, al) * 0.5) * mix(1.0, 0.35, al); }
	else if (tipo < 1.5) { k = vec3(0.085, 0.082, 0.080) * (0.4 + 0.9 * fn.b) * mix(0.45, 1.0, vela); ru = 0.8; sp = 0.2; } // fio
	else { k = mix(vec3(0.050, 0.034, 0.018), vec3(0.11, 0.085, 0.050), fn.b) * (0.6 + 0.6 * ve.r); ru = 0.42 + 0.3 * fn.b; NORMAL = nrm(N + vec3(fn.r - 0.5, fn.b - 0.5, 0.0) * 0.5); } // cera
	k *= mudo; em *= mudo; em += vec3(0.5, 0.85, 1.0) * pisca * 0.10 * potz(1.0 - nv, 2.0);
	ALBEDO = k; METALLIC = me; ROUGHNESS = ru; SPECULAR = sp * mudo; AO = ao; AO_LIGHT_AFFECT = 0.6; EMISSION = em;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
