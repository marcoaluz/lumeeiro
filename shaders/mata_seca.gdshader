shader_type spatial;
render_mode cull_disabled, alpha_to_coverage;
// Folhas caídas. CUSTOM: x = espécie + acaso, y = enrolar no comprimento, z = enrolar na largura, w = cor.
#include "res://shaders/mata_comum.gdshaderinc"
uniform sampler2D secas_c : source_color, repeat_disable, filter_linear_mipmap_anisotropic;
uniform sampler2D secas_r : repeat_disable, filter_linear_mipmap_anisotropic;
uniform float some = 110.0;
varying vec3 wp; varying vec2 uva; varying flat vec4 cu;
vec3 dobra(vec2 p, vec4 k) {
	float a = (k.y - 0.42) * 2.4, b = (k.z - 0.42) * 3.4; a += sign(a + 0.001) * 0.12; b += sign(b + 0.001) * 0.12; float s = p.y; float al = a * s; vec3 v = vec3(0.0, (1.0 - cos(al)) / a, sin(al) / a); float be = b * p.x * (0.6 + 0.8 * abs(s + 0.2)); vec3 n = vec3(0.0, cos(al), -sin(al));
	v += vec3(sin(be) / b, 0.0, 0.0) + n * (1.0 - cos(be)) / b; v += n * (sin(p.y * 13.0 + k.w * 20.0) * p.x * p.x * 0.16 + sin(p.y * 7.0 + p.x * 5.0 + k.w * 9.0) * 0.010); return v;
}
void vertex() {
	cu = INSTANCE_CUSTOM; vec2 p = VERTEX.xz; vec3 v = dobra(p, cu), a = dobra(p + vec2(0.01, 0.0), cu), b = dobra(p + vec2(0.0, 0.01), cu); NORMAL = seguro(cross(b - v, a - v), vec3(0.0, 1.0, 0.0)); float k = smoothstep(some, some * 0.75, distance(MODEL_MATRIX[3].xyz, olho)) * mix(1.0, abre_clareira(MODEL_MATRIX[3].xyz), step(1.5, clareira.w)); VERTEX = v * vec3(1.0, 1.0, 1.0) * k; float t = floor(cu.x); uva = (UV * vec2(0.992, 0.996) + vec2(0.004, 0.002) + vec2(mod(t, 4.0), floor(t / 4.0))) * vec2(0.25, 0.5); wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	if (!IN_SHADOW_PASS && vaza(wp, FRAGCOORD.xy)) discard;
	vec4 t = texture(secas_c, uva); vec3 r = texture(secas_r, uva).rgb; vec3 c = t.rgb * mix(vec3(0.62, 0.55, 0.52), vec3(1.15, 1.08, 0.95), fract(cu.w * 5.0)); vec3 N = FRONT_FACING ? NORMAL : -NORMAL; N = relevo(N, VERTEX, uva, r.xy, FRONT_FACING ? 1.1 : -1.1); if (!FRONT_FACING) c = mix(c, vec3(dot(c, vec3(0.33))) * vec3(1.15, 1.0, 0.85), 0.45) * 1.15;
	float lod = textureQueryLod(secas_c, uva).x; vec2 a = acorda(wp); float ch = smoothstep(-0.1, 0.55, wp.y - altura_chao(wp.xz)); c = desbota(c, a.x) * mix(0.45, 1.0, ch); ALBEDO = c; ALPHA = clamp((t.a * (1.0 + max(lod, 0.0) * 0.15) - 0.5) / max(fwidth(t.a), 0.02) + 0.5, 0.0, 1.0); ALPHA_SCISSOR_THRESHOLD = 0.4; ALPHA_ANTIALIASING_EDGE = 0.3; ALPHA_TEXTURE_COORDINATE = uva * vec2(textureSize(secas_c, 0));
	NORMAL = N; ROUGHNESS = 0.66; SPECULAR = 0.38; BACKLIGHT = c * r.b * vec3(1.1, 0.85, 0.55) * 0.85; AO = mix(0.4, 1.0, ch); AO_LIGHT_AFFECT = 0.3; EMISSION = vec3(1.0, 0.60, 0.20) * a.y * (0.10 + (1.0 - r.b) * 0.7) * 0.8 + vec3(0.12, 0.5, 0.3) * (1.0 - r.b) * step(0.72, fract(cu.w * 13.0)) * a.x * 0.10;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
