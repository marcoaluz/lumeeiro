shader_type spatial;
render_mode cull_disabled;
// Os seis élitros que guardam o âmbar do lampião: fechados como a casca de um besouro; abrem para fora quando a chama pega. CUSTOM0 = azimute, raio e altura da dobradiça, acaso. COR r = sombra ao longo, g = 1 por dentro, b = perto da beira.
#include "res://shaders/cerne_comum.gdshaderinc"
uniform float abertura = 0.0; uniform float vida = 1.0; uniform float fase = 0.0; uniform sampler2D lenho_r : repeat_enable, filter_linear_mipmap_anisotropic;
varying vec3 wp; varying float ab; varying vec3 lp; varying float rn;
void vertex() {
	vec4 k = CUSTOM0; rn = k.w; ab = smoothstep(rn * 0.22, 0.72 + rn * 0.25, abertura); float el = ab * 1.78 + 0.05 * sin(ab * 9.4) * (1.0 - ab) + 0.02 * sin(relogio * 1.3 + rn * 20.0 + fase) * ab + (1.0 - vida) * ab * (0.05 * sin(relogio * 21.0 + rn * 40.0) - 0.30 * rn); float s = sin(el), c = cos(el); lp = VERTEX; vec3 v = vec3(VERTEX.x, VERTEX.y * c - VERTEX.z * s, VERTEX.z * c + VERTEX.y * s); vec3 n = vec3(NORMAL.x, NORMAL.y * c - NORMAL.z * s, NORMAL.z * c + NORMAL.y * s); v.z += k.y; float sa = sin(k.x), ca = cos(k.x); VERTEX = vec3(v.x * ca + v.z * sa, v.y + k.z, v.z * ca - v.x * sa); NORMAL = nrm(vec3(n.x * ca + n.z * sa, n.y, n.z * ca - n.x * sa)); wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	if (!IN_SHADOW_PASS && vaza(wp, FRAGCOORD.xy)) discard;
	vec3 N = FRONT_FACING ? NORMAL : -NORMAL; vec3 V = VIEW; vec4 cv = clamp(COLOR, 0.0, 1.0); vec4 q = texture(ruido_t, UV * vec2(0.5, 0.8) + rn); vec4 q2 = texture(ruido_t, UV * vec2(2.3, 5.0) + rn * 3.0); float den = cv.g; float x = UV.x * 2.0 - 1.0; float risca = abs(fract(UV.x * 9.0) - 0.5) * 2.0; float ponto = smoothstep(0.55, 0.15, length(vec2(risca - 0.0, fract(UV.y * 46.0 + floor(UV.x * 9.0 + 0.5) * 0.5) - 0.5) * vec2(1.4, 1.0))); float nv = clamp(dot(N, V), 0.0, 1.0);
	float ir = nv * 1.05 + q.r * 0.30 + UV.y * 0.25; vec3 iri = 0.5 + 0.5 * cos(TAU * (vec3(0.02, 0.33, 0.58) + ir * vec3(0.80, 0.60, 0.72))); vec3 fora = mix(vec3(0.020, 0.050, 0.030), iri * vec3(0.26, 0.40, 0.20), 0.75) * mix(1.0, 0.45, ponto) * mix(0.8, 1.15, q2.r); float beira = smoothstep(0.86, 0.97, abs(x)) + smoothstep(0.955, 0.99, UV.y); fora = mix(fora, vec3(0.52, 0.30, 0.10), clamp(beira, 0.0, 1.0) * 0.85); float po = smoothstep(0.40, 0.80, q.g + q2.g * 0.2) * (1.0 - ab) * 0.6; fora = mix(fora, vec3(0.12, 0.11, 0.095), po);
	vec3 ouro = mix(vec3(0.62, 0.36, 0.12), vec3(0.80, 0.56, 0.24), q.b) * mix(1.0, 0.6, smoothstep(0.3, 0.0, risca) * 0.6); vec3 c = mix(fora, ouro, den); float ac = ab * mix(0.45, 1.0, vida) * falha(rn); float rad = exp(-UV.y * 2.1); float nerv = potz(1.0 - abs(q2.b - 0.5) * 2.0, 12.0) + smoothstep(0.12, 0.0, abs(x)) * 0.9;
	vec3 em = den * ouro * (0.35 + 1.5 * rad + nerv * 0.55) * ac * 1.25 + (1.0 - den) * (OURO * beira * 0.55 + vec3(1.0, 0.42, 0.10) * 0.07 * (1.0 - UV.y)) * ac + OURO * exp(-quad((UV.y - (abertura * 1.9 - 0.35)) / 0.12)) * step(0.01, abertura) * (1.0 - smoothstep(0.88, 1.0, abertura)) * 1.6; em += OURO * seiva_em(wp).x * beira * 0.4; em *= 1.0 - 0.7 * breu;
	N = nrm(N + vec3(0.0, 0.0, 0.0)); EMISSION = em; ALBEDO = c * mix(0.6, 1.0, cv.r); NORMAL = N; ROUGHNESS = mix(mix(0.20, 0.55, po) + 0.12 * ponto, 0.34, den); METALLIC = mix(0.30 * (1.0 - po), 0.45, den); SPECULAR = 0.6;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
