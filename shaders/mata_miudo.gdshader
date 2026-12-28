shader_type spatial;
render_mode cull_disabled;
// Miudezas pintadas no vértice. COR rgb, a = translucidez; UV2 = (balanço, 1 = liso).
#include "res://shaders/mata_comum.gdshaderinc"
uniform sampler2D casca_r : repeat_enable, filter_linear_mipmap_anisotropic;
uniform float some = 80.0; uniform float lumes = 0.0; uniform float murcha = 0.0;
varying vec3 wp; varying float acaso;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz; VERTEX *= smoothstep(some, some * 0.75, distance(o, olho)) * mix(1.0, abre_clareira(o), 0.8); wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; float e = length(MODEL_MATRIX[1].xyz); acaso = INSTANCE_CUSTOM.w; vec3 d = vento(wp, UV2.x * e * 0.05) + foge(wp, UV2.x * min(e * 0.3, 1.3)); wp += d; VERTEX += (inverse(MODEL_MATRIX) * vec4(d, 0.0)).xyz;
}
void fragment() {
	if (!IN_SHADOW_PASS && vaza(wp, FRAGCOORD.xy)) discard;
	vec4 cv = clamp(COLOR, 0.0, 1.0); vec3 c = pow(cv.rgb, vec3(2.2)); vec3 r = texture(casca_r, UV * vec2(1.0, 0.8) + acaso).rgb; c *= mix(0.55, 1.2, r.b) * mix(0.75, 1.2, fract(acaso * 3.7)); float ch = smoothstep(-0.15, 0.5, wp.y - altura_chao(wp.xz)); vec2 a = acorda(wp); c = mix(c, vec3(dot(c, vec3(0.33))), murcha * 0.8); c = desbota(c, a.x) * mix(0.45, 1.0, ch);
	vec3 N = FRONT_FACING ? NORMAL : -NORMAL; ALBEDO = c; NORMAL = relevo(N, VERTEX, UV, r.xy, mix(1.0, 0.35, UV2.y)); ROUGHNESS = mix(0.8, 0.55, UV2.y); SPECULAR = 0.4; BACKLIGHT = c * cv.a * 1.1; AO = mix(0.45, 1.0, ch); AO_LIGHT_AFFECT = 0.3;
	EMISSION = mix(vec3(0.12, 0.65, 0.40), c * 3.0, 0.5) * cv.a * lumes * a.x * smoothstep(0.6, 1.0, UV2.x) * 0.35 + vec3(1.0, 0.62, 0.22) * a.y * 0.15;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
