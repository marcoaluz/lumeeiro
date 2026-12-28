#include "res://shaders/gruta_comum.gdshaderinc"
// Pedra molhada. Nas placas do chão e do teto o relevo entra pela textura de altura; nas peças, COR r = oclusão, g = pedra escorrida, b = acaso, a = molhado.
uniform sampler2D rocha_c : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D rocha_r : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D escor_c : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D escor_r : repeat_enable, filter_linear_mipmap_anisotropic;
#ifdef PLACA
uniform sampler2D splat_t : repeat_disable, filter_linear_mipmap;
uniform sampler2D areia_c : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D areia_r : repeat_enable, filter_linear_mipmap_anisotropic;
uniform float teto = 0.0;
#endif
uniform float some = 0.0; uniform float fino = 0.0;
varying vec3 wp; varying vec3 wn; varying vec4 cu;
vec2 uvs(vec2 p) { return (p * 2.0 + 544.5) / 1088.0; }
#ifdef PLACA
vec3 normal_de(vec2 p) { float e = 1.0; if (teto > 0.5) return nrm(vec3(altura_teto(p + vec2(e, 0.0)) - altura_teto(p - vec2(e, 0.0)), -2.0 * e, altura_teto(p + vec2(0.0, e)) - altura_teto(p - vec2(0.0, e)))); return nrm(vec3(altura_chao(p - vec2(e, 0.0)) - altura_chao(p + vec2(e, 0.0)), 2.0 * e, altura_chao(p - vec2(0.0, e)) - altura_chao(p + vec2(0.0, e)))); }
#endif
void vertex() {
	cu = vec4(0.5);
#ifdef PLACA
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; float saia = VERTEX.y; wp.y = teto > 0.5 ? altura_teto(wp.xz) : altura_chao(wp.xz); float d = distance(wp, olho); wn = normal_de(wp.xz);
	float k = smoothstep(44.0, 20.0, d); if (k > 0.0) { float h = textureLod(rocha_r, wp.xz / 9.0, 3.0).b * 0.6 + textureLod(rocha_r, wp.xz / 27.0 + 0.3, 3.0).b * 0.4; wp += wn * (h - 0.5) * 0.75 * k * smoothstep(-3.0, 0.0, wp.y - (teto > 0.5 ? altura_teto(wp.xz) : altura_chao(wp.xz)) + 1.0); }
	wp.y += teto > 0.5 ? -saia : saia; VERTEX = (inverse(MODEL_MATRIX) * vec4(wp, 1.0)).xyz; NORMAL = nrm((transpose(mat3(MODEL_MATRIX)) * wn));
#else
	if (some > 0.0) { cu = INSTANCE_CUSTOM; VERTEX *= smoothstep(some, some * 0.75, distance(MODEL_MATRIX[3].xyz, olho)); }
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; vec3 e2 = vec3(dot(MODEL_MATRIX[0].xyz, MODEL_MATRIX[0].xyz), dot(MODEL_MATRIX[1].xyz, MODEL_MATRIX[1].xyz), dot(MODEL_MATRIX[2].xyz, MODEL_MATRIX[2].xyz)); wn = nrm(mat3(MODEL_MATRIX) * (NORMAL / max(e2, vec3(1e-6)))); NORMAL = nrm(inverse(mat3(MODEL_MATRIX)) * wn);
#endif
}
void fragment() {
	vec3 n0 = nrm(wn); vec3 w = pow(abs(n0), vec3(5.0)); w /= max(w.x + w.y + w.z, 1e-4); vec2 ux = vec2(wp.z, -wp.y), uy = wp.xz, uz = vec2(wp.x, -wp.y); float d = distance(wp, olho); vec4 q = texture(ruido_t, wp.xz * 0.021 + wp.y * 0.013); vec4 q2 = texture(ruido_t, vec2(wp.x - wp.z, wp.y * 1.7) * 0.047);
#ifdef PLACA
	vec4 s = texture(splat_t, uvs(wp.xz)); float ao = teto > 0.5 ? s.a : s.b; float es = teto > 0.5 ? smoothstep(0.35, 0.75, q.r + (1.0 - abs(n0.y)) * 0.5) : s.r; float ar = teto > 0.5 ? 0.0 : s.g; float mol = 0.45 + 0.5 * q.b; float ac = q.a;
#else
	vec4 cv = clamp(COLOR, 0.0, 1.0); float ao = cv.r, es = cv.g, mol = cv.a, ac = cv.b; if (some > 0.0) { float da = cu.y > 0.5 ? altura_teto(wp.xz) - wp.y : wp.y - altura_chao(wp.xz); ao *= mix(0.45, 1.0, smoothstep(-0.2, 1.6, da)); }
#endif
	vec3 c = texture(rocha_c, ux / 9.0).rgb * w.x + texture(rocha_c, uy / 9.0).rgb * w.y + texture(rocha_c, uz / 9.0).rgb * w.z; vec3 rx = texture(rocha_r, ux / 9.0).rgb, ry = texture(rocha_r, uy / 9.0).rgb, rz = texture(rocha_r, uz / 9.0).rgb; vec3 ec = texture(escor_c, ux / 6.0).rgb * w.x + texture(rocha_c, uy / 5.0).rgb * w.y * 1.2 + texture(escor_c, uz / 6.0).rgb * w.z; vec3 ex = texture(escor_r, ux / 6.0).rgb, ey = texture(rocha_r, uy / 5.0).rgb, ez = texture(escor_r, uz / 6.0).rgb;
	float h1 = rx.b * w.x + ry.b * w.y + rz.b * w.z, h2 = ex.b * w.x + ey.b * w.y + ez.b * w.z; float we = smoothstep(-0.16, 0.16, es - 0.5 + (h2 - h1) * 0.35 + (q2.g - 0.5) * 0.45) * mix(1.0, 0.25, smoothstep(26.0, 75.0, d)); c = mix(c, ec, we); rx = mix(rx, ex, we); ry = mix(ry, ey, we); rz = mix(rz, ez, we); float h = mix(h1, h2, we);
	float ban = wp.y * 0.36 + q.r * 2.6 + q2.r * 0.8; float fx = fract(ban); float cam = smoothstep(0.0, 0.10, fx) * smoothstep(1.0, 0.70, fx); vec3 tinta = mix(vec3(0.62, 0.70, 0.92), vec3(1.06, 0.86, 0.72), fract(sin(floor(ban) * 12.98) * 43.7)); c *= mix(vec3(0.80, 0.84, 0.95), tinta, 0.55) * mix(0.68, 1.10, cam) * mix(0.62, 1.12, q.g) * mix(0.8, 1.12, ac);
	vec3 n = nrm(n0 + (vec3(0.0, -(rx.y * 2.0 - 1.0), rx.x * 2.0 - 1.0) * w.x + vec3(ry.x * 2.0 - 1.0, 0.0, ry.y * 2.0 - 1.0) * w.y + vec3(rz.x * 2.0 - 1.0, -(rz.y * 2.0 - 1.0), 0.0) * w.z) * mix(1.35, 0.95, we) * (1.0 - fino * 0.4) * mix(1.0, 0.30, smoothstep(10.0, 60.0, d)));
#ifdef PLACA
	vec3 sc = texture(areia_c, wp.xz / 4.0).rgb, sr = texture(areia_r, wp.xz / 4.0).rgb; float wa = smoothstep(-0.12, 0.14, ar - 0.45 + (sr.b - h) * 0.6) * smoothstep(0.75, 0.93, n0.y); c = mix(c, sc * vec3(0.62, 0.60, 0.66), wa); n = nrm(mix(n, nrm(n0 + vec3(sr.x * 2.0 - 1.0, 0.0, sr.y * 2.0 - 1.0)), wa)); mol *= 1.0 - wa * 0.75;
#endif
	vec2 a = acorda(wp); float mo = smoothstep(0.35, 0.80, mol + (0.5 - h) * 0.7 + (q2.b - 0.5) * 0.7); c = min(c * vec3(1.75, 1.80, 1.95) * mix(1.0, 0.74, mo), vec3(0.85)); float veio = potz(1.0 - abs(texture(ruido_t, vec2(wp.x + wp.z * 0.6, wp.y * 1.3 - wp.z * 0.4) / 37.0 + q.rg * 0.06).r - 0.5) * 2.0, 40.0); float corre = 0.35 + 0.65 * smoothstep(0.35, 0.85, texture(ruido_t, wp.xz / 60.0 + vec2(relogio * 0.012, wp.y * 0.02)).g);
	vec3 cv2 = mix(vec3(0.10, 0.55, 0.85), vec3(0.42, 0.22, 0.95), smoothstep(0.35, 0.65, q.b)); EMISSION = cv2 * veio * corre * (0.05 + 0.38 * a.x) * mix(1.0, 0.3, medo) * ao + mix(OURO, cv2, 0.25) * a.y * (0.12 + h * h * 0.9 + veio * 3.0) * 0.8;
	ALBEDO = desbota(c, a.x) * mix(0.35, 1.0, ao); NORMAL = nrm((VIEW_MATRIX * vec4(n, 0.0)).xyz); ROUGHNESS = mix(mix(0.82, 0.66, we), mix(0.30, 0.20, we), mo); { vec3 nx = dFdx(n), ny = dFdy(n); float va = clamp((dot(nx, nx) + dot(ny, ny)) * 0.9, 0.0, 0.30); ROUGHNESS = sqrt(clamp(ROUGHNESS * ROUGHNESS + va, 0.0, 1.0)); } SPECULAR = mix(0.35, 0.60, mo); AO = ao * mix(0.45, 1.0, smoothstep(0.05, 0.6, h)); AO_LIGHT_AFFECT = 0.35;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
