shader_type spatial;
render_mode cull_disabled;
// O que a colônia fez: casinhas, escadas, varais, lanterninhas, pedestais; e as cascas de quem morava aqui.
// COR r = oclusão, g = matéria (0 madeira, .25 madeira no escuro da casa, .5 âmbar, .75 fio, 1 quitina), b = acaso, a = quanto acende. custom: x acaso.
#include "res://shaders/cerne_comum.gdshaderinc"
uniform sampler2D lenho_c : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D lenho_r : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D podre_c : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform float some = 0.0; uniform float acesa = 0.0; uniform float balanca = 0.0;
varying vec3 wp; varying float ac0; varying float acaso2;
void vertex() {
	ac0 = 0.31; acaso2 = 0.5; if (some > 0.0) { ac0 = INSTANCE_CUSTOM.x; acaso2 = INSTANCE_CUSTOM.z; VERTEX *= smoothstep(some, some * 0.75, distance(MODEL_MATRIX[3].xyz, olho)); }
	if (balanca > 0.0) { float a = 0.05 * sin(relogio * (0.7 + ac0 * 0.5) + ac0 * 40.0) + 0.02 * sin(relogio * 1.9 + ac0 * 17.0); vec3 o = MODEL_MATRIX[3].xyz; float hd = length((heroi - o).xz); a += 0.22 * smoothstep(5.0, 1.0, hd) * sin(relogio * 5.0 + ac0 * 9.0); VERTEX.x += -VERTEX.y * a * balanca; VERTEX.z += VERTEX.y * a * 0.6 * balanca; }
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	if (!IN_SHADOW_PASS && vaza(wp, FRAGCOORD.xy)) discard;
	vec4 cv = clamp(COLOR, 0.0, 1.0); float m = cv.g; float vidro = smoothstep(0.10, 0.02, abs(m - 0.5)), fio = smoothstep(0.10, 0.02, abs(m - 0.75)), quit = smoothstep(0.86, 0.96, m), escuro = smoothstep(0.10, 0.02, abs(m - 0.25)), pint = smoothstep(0.10, 0.02, abs(m - 0.125)); float mad = 1.0 - max(max(vidro, fio), quit); vec3 N = FRONT_FACING ? NORMAL : -NORMAL; vec3 V = VIEW; vec2 uv = UV + vec2(ac0 * 3.1 + cv.b, ac0 * 1.7); float d = distance(wp, olho);
	vec3 c1 = texture(lenho_c, uv).rgb; vec4 r1 = texture(lenho_r, uv); vec3 c2 = texture(podre_c, uv * 1.3).rgb; vec4 q = texture(ruido_t, wp.xz * 0.05 + wp.y * 0.07), q2 = texture(ruido_t, UV * 0.7 + ac0); vec2 a = acorda(wp); float lp = lume_perto(wp); vec2 sv = seiva_em(wp); float viva = max(max(a.x, sv.x), acesa); float hd = distance(wp, heroi); float acende = max(max(a.x * 0.85, sv.x), acesa) * falha(ac0) * (0.80 + 0.20 * sin(relogio * (1.1 + ac0) + ac0 * 50.0)) * step(0.10, ac0 + acesa + sv.x);
	N = nrm(N + (relevo(N, VERTEX, uv, r1.xy, 0.9) - N) * mad); vec3 c = mix(c1, c2, 0.35 + 0.4 * escuro) * mix(0.62, 1.55, cv.b * cv.b) * mix(0.60, 1.05, r1.b) * mix(vec3(0.95, 0.90, 0.84), vec3(1.1, 1.0, 0.9), q.r); vec3 ti = ac0 < 0.25 ? vec3(0.10, 0.30, 0.31) : (ac0 < 0.5 ? vec3(0.27, 0.060, 0.040) : (ac0 < 0.75 ? vec3(0.44, 0.29, 0.08) : vec3(0.16, 0.24, 0.12))); c = mix(c, ti * (0.45 + 0.9 * r1.b) * mix(0.7, 1.2, cv.b), pint * smoothstep(0.75, 0.45, q2.r * 0.6 + (1.0 - r1.b) * 0.4)); c = desbota(c, clamp(0.45 + viva, 0.0, 1.0));  // portas pintadas, com a tinta gasta
	// quitina: verde, cobre e violeta conforme o ângulo; opaca de poeira
	float nv = clamp(dot(N, V), 0.0, 1.0); float ir = nv * 1.15 + q2.r * 0.35 + ac0 * 0.5; vec3 iri = 0.5 + 0.5 * cos(TAU * (vec3(0.02, 0.36, 0.60) + ir * vec3(0.75, 0.62, 0.70))); vec3 cq = mix(vec3(0.030, 0.050, 0.035), iri * vec3(0.30, 0.42, 0.24), 0.62); float osso = smoothstep(0.80, 0.90, cv.b); cq = mix(cq, vec3(0.46, 0.38, 0.27), osso); float po = smoothstep(0.30, 0.75, q2.g + max(0.0, (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).y * N.y) * 0.35) * (1.0 - 0.8 * acesa); cq = mix(cq, vec3(0.13, 0.115, 0.095), po * 0.55);
	vec3 cvd = mix(vec3(0.20, 0.075, 0.015), vec3(0.10, 0.08, 0.06), smoothstep(0.4, 0.8, q2.b) * 0.6); c = c * mad + cvd * vidro + vec3(0.17, 0.14, 0.095) * fio + cq * quit;
	// piche escorrido por cima, enquanto ninguém acende
	float rz = q.g * 0.7 + q2.a * 0.6 - 0.80 - 1.2 * clamp(viva + lp, 0.0, 1.0); float wr = smoothstep(0.0, 0.05, rz) * (1.0 - vidro * 0.5) * (1.0 - fio); c = mix(c, vec3(0.010, 0.011, 0.014), wr);
	vec3 em = vec3(1.0, 0.52, 0.14) * vidro * (acende * mix(1.5, 4.2, potz(nv, 1.5)) * (0.75 + 0.5 * q2.b) * cv.a + 0.03 + 0.30 * heroi_e * exp(-hd / 4.0)) * (1.0 - wr * 0.8); em += OURO * c1 * (escuro + mad * 0.25) * cv.a * acende * 1.7; em += OURO * r1.a * r1.a * mad * (lp * 0.9 + sv.x * 0.7 + acesa * 0.55) * (1.0 - escuro) * 0.8 + OURO * a.y * (0.12 + vidro) + vec3(1.0, 0.78, 0.44) * sv.y * 0.35; em += breu_brilho(N, V, wp, q2.r) * wr; em *= 1.0 - 0.75 * breu;
	EMISSION = em; ALBEDO = c * mix(0.35, 1.0, cv.r); NORMAL = N; ROUGHNESS = mix(mix(0.70, 0.30, vidro), mix(0.34, 0.66, po), quit) * (1.0 - wr) + 0.36 * wr; SPECULAR = mix(mix(0.30, 0.50, max(vidro, quit)), 0.0, wr); METALLIC = 0.25 * quit * (1.0 - po) * (1.0 - osso); AO = cv.r; AO_LIGHT_AFFECT = 0.4; BACKLIGHT = vec3(0.30, 0.12, 0.03) * vidro;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
