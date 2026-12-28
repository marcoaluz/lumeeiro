#include "res://shaders/cerne_comum.gdshaderinc"
// O lenho vivo da Árvore-Mãe. COR r = oclusão, g = resina preta, b = micélio e líquen, a = acaso; UV ao longo da fibra.
// UV2 = lugar da casinha mais perto, em raios de porta (o shader fura a madeira ali); na GALERIA, (distância ao furo, 1 por dentro).
uniform sampler2D lenho_c : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D lenho_r : repeat_enable, filter_linear_mipmap_anisotropic;   // inclinação xy, altura, canais de seiva
uniform sampler2D podre_c : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D podre_r : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D liquen_c : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform float some = 0.0; uniform float longe_v = 0.0;   // longe_v: 1 na parede (véu de névoa mais claro embaixo, preto no alto)
varying vec3 wp; varying float ac0;
void vertex() {
	ac0 = 0.0; if (some > 0.0) { ac0 = INSTANCE_CUSTOM.x; VERTEX *= smoothstep(some, some * 0.75, distance(MODEL_MATRIX[3].xyz, olho)); }
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; if (some > 0.0) { vec3 e2 = vec3(dot(MODEL_MATRIX[0].xyz, MODEL_MATRIX[0].xyz), dot(MODEL_MATRIX[1].xyz, MODEL_MATRIX[1].xyz), dot(MODEL_MATRIX[2].xyz, MODEL_MATRIX[2].xyz)); NORMAL = nrm(inverse(mat3(MODEL_MATRIX)) * nrm(mat3(MODEL_MATRIX) * (NORMAL / max(e2, vec3(1e-6))))); }
}
void fragment() {
	vec4 cv = clamp(COLOR, 0.0, 1.0); vec2 uv = UV + ac0 * vec2(3.7, 1.9); float d = distance(wp, olho); vec4 q = texture(ruido_t, vec2(uv.x * 0.11, uv.y * 0.043) + 0.17); vec4 q2 = texture(ruido_t, vec2(uv.x * 0.47, uv.y * 0.16)); vec4 q3 = texture(ruido_t, vec2(uv.x * 1.9, uv.y * 0.20) + 0.4);
#ifdef GALERIA
	float dentro = step(0.5, UV2.y); if (UV2.x + (q2.r - 0.45) * 0.9 < 0.0) discard;
#else
	float dentro = 0.0; if (dot(UV2, UV2) < 1.3924) discard;
#endif
#ifdef COLADO
	if (!IN_SHADOW_PASS && vaza(wp, FRAGCOORD.xy)) discard;
#endif
	uv.x += (q.b - 0.5) * 0.22; vec3 c1 = texture(lenho_c, uv).rgb; vec4 r1 = texture(lenho_r, uv); float veia = clamp((r1.a - 0.10) / 0.90, 0.0, 1.0); vec2 up = uv * vec2(1.6, 1.15) + 0.31; vec3 c2 = texture(podre_c, up).rgb, r2 = texture(podre_r, up).rgb;
	float wo = smoothstep(-0.14, 0.14, q.g - 0.56 + dentro * 0.35 + (r2.b - r1.b) * 0.35 + (cv.a - 0.5) * 0.25); vec3 c = mix(c1, c2 * vec3(1.18, 0.98, 0.80), wo); vec3 r = mix(r1.rgb, r2, wo); veia *= 1.0 - 0.75 * wo;
	// longe, uma segunda leitura larga quebra a repetição
	float lg = smoothstep(18.0, 70.0, d); vec3 cl = texture(lenho_c, uv * 0.23 + 0.13).rgb; float rl = texture(lenho_r, uv * 0.23 + 0.13).b; c = mix(c, c * 0.45 + cl * 0.62, lg * 0.75); c *= mix(vec3(0.66, 0.60, 0.60), vec3(1.16, 1.05, 0.92), q.r) * mix(0.70, 1.12, cv.a) * mix(1.0, 0.55 + 0.75 * rl, lg);
	vec3 N = NORMAL; N = relevo(N, VERTEX, uv, r.xy, mix(1.15, 0.55, lg)); float perto = smoothstep(12.0, 3.0, d); vec3 rp = texture(podre_r, uv * 5.3 + 0.2).rgb; N = relevo(N, VERTEX, uv * 5.3, rp.xy, 0.40 * perto); c *= mix(1.0, 0.70 + 0.50 * rp.b, perto * 0.6);
	vec2 a = acorda(wp); float lp = lume_perto(wp); vec2 sv = seiva_em(wp); float viva = max(a.x, sv.x);
	// líquen e umidade
	vec4 l = texture(liquen_c, uv * vec2(1.7, 1.6) + 0.13); float wl = l.a * smoothstep(0.46, 0.74, cv.b * 0.8 + (q2.g - 0.5) * 0.8) * (1.0 - dentro); c = mix(c, l.rgb * vec3(0.66, 0.74, 0.70), wl * 0.85); float mo = smoothstep(0.42, 0.72, q.a * 0.7 + q3.b * 0.35 + (0.5 - r.b) * 0.3); c *= mix(1.0, 0.66, mo);
	// micélio: rendas finas que luzem no podre
	float fio = potz(1.0 - abs(texture(ruido_t, uv * vec2(0.9, 0.55) + q2.rg * 0.10).r - 0.5) * 2.0, 26.0) + 0.7 * potz(1.0 - abs(texture(ruido_t, uv * vec2(2.3, 1.4) + q2.ba * 0.12).b - 0.5) * 2.0, 30.0); float wm = smoothstep(0.42, 0.82, cv.b + (q.b - 0.5) * 0.7); float mic = fio * wm; c = mix(c, vec3(0.62, 0.66, 0.54), clamp(mic * 0.8, 0.0, 0.7));
	// resina preta: desce em línguas e recua quando a luz chega
	float lin = q3.r * 0.55 + q3.g * 0.25 + q2.a * 0.35; float rz = cv.g * 1.05 + (lin - 0.58) * 0.95 + (0.5 - r.b) * 0.18 - 0.42 - 1.1 * clamp(viva * 0.75 + lp, 0.0, 1.0); float wr = smoothstep(0.0, 0.055, rz); float bo = smoothstep(0.0, 0.05, rz) * smoothstep(0.17, 0.05, rz);
	c = desbota(c, clamp(0.25 + 0.45 * viva, 0.0, 1.0)) * mix(0.30, 1.0, cv.r) * mix(vec3(0.80, 0.88, 1.02), vec3(1.03, 1.0, 0.93), viva); c = mix(c, vec3(0.010, 0.011, 0.014), wr); if (wr > 0.01) { N = nrm(mix(N, nrm(NORMAL * 1.2 + (N - NORMAL) * 0.35), wr)); N = relevo(N, VERTEX, uv, vec2(0.5) + vec2(q3.r - q3.g, 0.0) * 0.5 * bo, wr); }
	float corre = smoothstep(0.30, 0.85, texture(ruido_t, vec2(uv.x * 0.7, uv.y * 0.10 - relogio * 0.022)).g); float sulco = smoothstep(0.42, 0.12, r.b); float ao = cv.r * mix(0.40, 1.0, smoothstep(0.05, 0.60, r.b));
	vec3 em = FOGO_FATUO * mic * (0.10 + 0.10 * viva) * pulsa(cv.a) * (1.0 - wr) * (1.0 + 1.6 * smoothstep(9.0, 2.0, distance(wp, heroi)));
	em += OURO * (veia * (0.9 + 0.8 * corre) + sulco * 0.10) * lp * 2.4 * falha(0.3) + OURO * veia * a.x * 0.10 * (0.3 + corre); em += OURO * (veia * 1.2 + sulco * 0.35 + 0.05) * a.y * 1.6;
	em += (mix(vec3(1.0, 0.44, 0.08), vec3(1.0, 0.66, 0.22), corre) * (veia * veia * 1.7 + veia * 0.35) * (0.80 + 1.6 * corre) * (1.0 + 2.4 * smoothstep(35.0, 130.0, wp.y)) * mix(0.22, 1.90, smoothstep(0.38, 0.66, q.b * 0.6 + q2.r * 0.4)) + OURO * sulco * veia * 0.10) * sv.x * (1.0 - 0.35 * dentro) + vec3(1.0, 0.78, 0.44) * (veia * 3.0 + 0.22 + sulco * 0.5) * sv.y * 1.6;
	float rug = mix(mix(0.80, 0.56, mo), 0.36, wr); vec3 V = VIEW; em += breu_brilho(N, V, wp, q2.r) * wr; em *= 1.0 - 0.75 * breu;
	{ vec3 nx = dFdx(N), ny = dFdy(N); rug = sqrt(clamp(rug * rug + clamp((dot(nx, nx) + dot(ny, ny)) * 0.8, 0.0, 0.25), 0.0, 1.0)); }
	EMISSION = em; ALBEDO = c; NORMAL = N; ROUGHNESS = rug; SPECULAR = mix(mix(0.26, 0.38, mo), 0.0, wr); AO = ao; AO_LIGHT_AFFECT = 0.40; BACKLIGHT = c * 0.10;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
