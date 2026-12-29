shader_type spatial;
render_mode cull_disabled;
// Cogumelos: COR r = oclusão, g = parte (0 chapéu, .5 lamela, 1 haste), b = raio/altura, a = finura; UV2 = (fio da lamela, família).
#include "res://shaders/mata_comum.gdshaderinc"
uniform sampler2D pele_t : repeat_enable, filter_linear_mipmap_anisotropic;
uniform float some = 0.0;   // distância de sumiço (só nos pequenos, em MultiMesh)
varying vec3 wp; varying float acaso;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz; acaso = fract(sin(dot(o.xz, vec2(12.98, 78.23))) * 43758.5); if (some > 0.0) { VERTEX *= smoothstep(some, some * 0.75, distance(o, olho)); acaso = INSTANCE_CUSTOM.x; } wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	if (some <= 0.0) acaso = fract(sin(floor(dot(floor(o.xz), vec2(1.0))) + UV2.y) * 43.0);
}
void fragment() {
	float fam = UV2.y; float topo = step(COLOR.g, 0.25), haste = step(0.75, COLOR.g), lam = 1.0 - topo - haste; vec3 p = texture(pele_t, UV).rgb; vec4 co = clamp(COLOR, 0.0, 1.0); vec3 q = texture(ruido_t, wp.xz * 0.06 + wp.y * 0.04).rgb; float r = co.b; vec3 c; vec3 N = NORMAL;
	vec3 ca = fam < 0.5 ? mix(vec3(0.30, 0.33, 0.20), vec3(0.62, 0.66, 0.50), r) : (fam < 1.5 ? mix(vec3(0.22, 0.11, 0.055), vec3(0.55, 0.38, 0.22), r * r) : mix(vec3(0.62, 0.46, 0.22), vec3(0.80, 0.72, 0.52), r));
	vec3 bege = fam < 1.5 && fam > 0.5 ? vec3(0.62, 0.52, 0.40) : vec3(0.72, 0.72, 0.60); float esc = fam > 0.5 && fam < 1.5 ? 1.0 : 0.0;
	c = ca * mix(0.72, 1.12, p.r) * mix(0.7, 1.1, p.b); c = mix(c, mix(vec3(0.60, 0.44, 0.27), vec3(0.17, 0.08, 0.04), smoothstep(0.35, 0.75, p.g)) * (0.7 + 0.5 * p.r), esc * smoothstep(1.02, 0.55, r)); c = mix(c, c * 0.55, smoothstep(0.55, 0.9, q.r) * 0.6);
	vec3 h = bege * mix(0.55, 1.05, texture(pele_t, UV * vec2(1.0, 0.35)).r) * mix(vec3(0.42, 0.34, 0.26), vec3(1.0), smoothstep(0.0, 0.35, r + (q.g - 0.5) * 0.3)); vec3 g = bege * vec3(1.0, 0.98, 0.9) * mix(0.35, 1.0, COLOR.r); c = c * topo + h * haste + g * lam;
	vec2 ux = dFdx(UV), uy = dFdy(UV); vec2 pe = vec2(1.0, esc); vec2 dp = vec2(dot(texture(pele_t, UV + ux * 0.5).rg - texture(pele_t, UV - ux * 0.5).rg, pe), dot(texture(pele_t, UV + uy * 0.5).rg - texture(pele_t, UV - uy * 0.5).rg, pe)); /* a diferença é lida em cada pixel: dFdx da cor repete em blocos de 2x2 e, de perto, vira pontilhado */ vec3 dPx = dFdx(VERTEX), dPy = dFdy(VERTEX); float jj = dot(dPx, cross(dPy, N)); vec3 gr = (cross(dPy, N) * dp.x + cross(N, dPx) * dp.y) * sign(jj); float alt = min(0.05, 0.35 * length(dPx) * 3.0); N = abs(jj) > 1e-12 ? seguro(N - clamp(gr / abs(jj) * mix(0.035, 0.05, esc) * (topo + haste * 0.8), -1.2, 1.2), N) : N; if (!FRONT_FACING) N = -N * 1.0;
	vec2 a = acorda(wp); float pulsa = 0.85 + 0.15 * sin(relogio * 0.8 + wp.x * 0.05 + wp.z * 0.04); float forte = (fam > 0.5 && fam < 1.5 ? 0.45 : 1.0) * mix(0.16, 1.0, a.x) * pulsa;
	vec3 fant = mix(vec3(0.16, 0.95, 0.52), vec3(0.42, 1.0, 0.40), fam * 0.5); float gl = lam * mix(0.30, 1.0, COLOR.r) * mix(1.0, 0.5, r) + haste * smoothstep(0.72, 1.0, r) * 0.28 + haste * 0.03 + topo * co.a * smoothstep(0.55, 1.0, r) * 0.10;
	EMISSION = fant * gl * forte * 0.95 + vec3(1.0, 0.62, 0.22) * a.y * (0.15 + lam) * 0.8; ALBEDO = desbota(c, a.x) * mix(0.5, 1.0, co.r); NORMAL = N; ROUGHNESS = mix(0.48, 0.8, max(esc, 1.0 - topo)) + 0.12 * p.b; SPECULAR = 0.45; BACKLIGHT = c * co.a * (topo * 0.75 + lam * 0.8 + haste * 0.25); AO = co.r; AO_LIGHT_AFFECT = 0.3;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
