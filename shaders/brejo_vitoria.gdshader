shader_type spatial;
render_mode cull_disabled;
#ifndef LUME_NRM
#define LUME_NRM
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
#endif
// Vitória-régia e folhas de ninfeia. COR r = oclusão, g = face (0 cima, 1 baixo), b = raio desenrolado, a = acaso. O prato inteiro sobe, desce e inclina com os anéis da água.
#include "res://shaders/mata_comum.gdshaderinc"
#include "res://shaders/brejo_onda.gdshaderinc"
uniform sampler2D vitoria_c : source_color, repeat_disable, filter_linear_mipmap_anisotropic;
uniform sampler2D vitoria_r : repeat_disable, filter_linear_mipmap_anisotropic;
uniform float some = 200.0;
varying vec3 wp; varying float acaso; varying vec3 base; varying float raio;
void vertex() {
	base = MODEL_MATRIX[3].xyz; raio = length(MODEL_MATRIX[0].xyz); acaso = fract(INSTANCE_CUSTOM.x + COLOR.a * 0.4); VERTEX *= smoothstep(some, some * 0.86, distance(base, olho)); wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; vec2 l = wp.xz - base.xz;
	vec3 a = aneis(base.xz) * 0.35 + aneis(base.xz + vec2(raio * 0.6, 0.0)) * 0.2 + aneis(base.xz - vec2(raio * 0.6, 0.0)) * 0.2 + aneis(base.xz + vec2(0.0, raio * 0.6)) * 0.2 + aneis(base.xz - vec2(0.0, raio * 0.6)) * 0.2; vec2 inc = a.yz * 0.55 / (1.0 + raio * 0.10) + vec2(sin(relogio * 0.7 + base.x), cos(relogio * 0.6 + base.z)) * 0.004; float dy = a.x * 0.9 + dot(inc, l); wp.y += dy; VERTEX += (inverse(MODEL_MATRIX) * vec4(0.0, dy, 0.0, 0.0)).xyz; NORMAL = nrm(NORMAL + vec3(-inc.x, 0.0, -inc.y));
}
void fragment() {
	if (!IN_SHADOW_PASS && vaza(wp, FRAGCOORD.xy)) discard;
	float baixo = step(0.5, COLOR.g); vec3 c = texture(vitoria_c, UV).rgb, r = texture(vitoria_r, UV).rgb; vec4 q = texture(ruido_t, wp.xz * 0.06 + acaso); c *= mix(vec3(0.72, 0.86, 0.66), vec3(1.10, 1.02, 0.80), acaso) * mix(0.70, 1.12, q.r); vec3 N = FRONT_FACING ? NORMAL : -NORMAL; vec2 uv = UV * vec2(2.0, 1.0); N = relevo(N, VERTEX, uv, r.xy, (FRONT_FACING ? 1.0 : -1.0) * mix(1.15, 1.5, baixo));
	float bor = smoothstep(0.84, 1.0, COLOR.b); c = mix(c, c * vec3(1.15, 0.72, 0.62), bor * (1.0 - baixo) * 0.7); vec2 a = acorda(wp); float nerv = clamp(1.0 - r.b * 1.35, 0.0, 1.0); c = desbota(c, a.x) * mix(0.45, 1.0, COLOR.r); float mo = smoothstep(0.35, 0.02, wp.y) * baixo; c *= mix(1.0, 0.4, mo);
	// lâmina d'água esquecida no prato: espelhinhos rasos perto da borda
	float poca = (1.0 - baixo) * smoothstep(0.62, 0.74, q.g + 0.18 * smoothstep(0.4, 0.8, COLOR.b)) * (1.0 - bor) * smoothstep(1.6, 2.4, raio); N = nrm(mix(N, (FRONT_FACING ? NORMAL : -NORMAL), poca * 0.9)); c *= mix(1.0, 0.55, poca);
	ALBEDO = c; NORMAL = N; ROUGHNESS = mix(mix(0.40, 0.55, baixo) + 0.10 * q.b, 0.09, poca); SPECULAR = mix(0.45, 0.55, poca); BACKLIGHT = c * r.b * mix(0.55, 0.8, bor) * vec3(1.1, 1.0, 0.6); AO = COLOR.r; AO_LIGHT_AFFECT = 0.3;
	EMISSION = vec3(0.30, 0.70, 0.22) * nerv * nerv * (1.0 - baixo) * a.x * 0.10 * smoothstep(0.3, 0.7, q.b) + vec3(1.0, 0.62, 0.22) * a.y * (nerv * 1.1 + 0.12);
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
