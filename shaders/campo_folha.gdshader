shader_type spatial;
render_mode cull_disabled;
// Folha larga (nos talos, com fase e peso na instância, e as rosetas do chão). COR r = balanço, g = acaso, b = oclusão, a = pecíolo.
#include "res://shaders/campo_comum.gdshaderinc"
uniform sampler2D petala_t : repeat_disable, filter_linear_mipmap_anisotropic;
uniform float some = 200.0; uniform vec3 tinta : source_color = vec3(1.0); uniform float preso = 1.0;
varying vec3 wp; varying float acaso;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz; VERTEX *= smoothstep(some, some * 0.76, distance(o, olho)); wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; float e = length(MODEL_MATRIX[1].xyz); acaso = fract(INSTANCE_CUSTOM.z + COLOR.g); float t = relogio * 1.3 + INSTANCE_CUSTOM.z * 30.0; vec3 d = preso > 0.5 ? balanco(INSTANCE_CUSTOM.x, INSTANCE_CUSTOM.y) : vec3(0.0); d += vec3(sin(t) * 0.4, sin(t * 1.3), cos(t * 0.9) * 0.4) * COLOR.r * min(e, 9.0) * (0.012 + 0.030 * rajada(o.xz)) + foge(wp, COLOR.r * min(e * 0.3, 1.6)); wp += d; VERTEX += (inverse(MODEL_MATRIX) * vec4(d, 0.0)).xyz;
}
void fragment() {
	if (!IN_SHADOW_PASS && vaza(wp, FRAGCOORD.xy)) discard;
	vec4 cv = clamp(COLOR, 0.0, 1.0); vec2 ua = (clamp(UV, 0.005, 0.995) + vec2(1.0, 1.0)) * 0.5; vec3 t = texture(petala_t, ua).rgb; float lod = max(textureQueryLod(petala_t, ua).x, 0.0); float ep = exp2(min(lod, 5.0)) / 2048.0; vec2 inc = vec2(texture(petala_t, ua - vec2(ep, 0.0)).b - texture(petala_t, ua + vec2(ep, 0.0)).b, texture(petala_t, ua - vec2(0.0, ep)).b - texture(petala_t, ua + vec2(0.0, ep)).b) * 2.0; vec4 q = texture(ruido_t, UV * vec2(0.6, 0.8) + acaso * 5.0);
	vec3 c = mix(vec3(0.060, 0.150, 0.022), vec3(0.140, 0.260, 0.035), clamp(acaso * 0.7 + q.r * 0.5, 0.0, 1.0)) * tinta; c = mix(c, vec3(0.34, 0.37, 0.15), t.r * 0.55); c *= 0.66 + 0.50 * t.b; float bor = max(abs(UV.x * 2.0 - 1.0), smoothstep(0.7, 1.0, UV.y)); float am = smoothstep(0.75, 1.05, bor + (q.g - 0.5) * 0.9 + (acaso - 0.6) * 0.5); c = mix(c, vec3(0.42, 0.30, 0.07), am * 0.75); float pin = smoothstep(0.70, 0.80, texture(ruido_t, UV * vec2(1.9, 2.3) + acaso * 9.0).a); c = mix(c, vec3(0.15, 0.075, 0.03), pin * 0.7); if (!FRONT_FACING) c = mix(c, vec3(dot(c, vec3(0.35))) * vec3(1.05, 1.15, 0.82), 0.45) * 1.15;
	vec2 a = acorda(wp); c = vico(c, a.x) * mix(0.5, 1.0, cv.b); vec3 N = FRONT_FACING ? NORMAL : -NORMAL; NORMAL = relevo(N, VERTEX, UV, clamp(inc * 0.5 + 0.5, 0.0, 1.0), FRONT_FACING ? 1.0 : -1.0); ALBEDO = c; ROUGHNESS = 0.60; SPECULAR = 0.36; AO = cv.b; AO_LIGHT_AFFECT = 0.25; BACKLIGHT = mix(vec3(0.95, 1.0, 0.30), vec3(1.0, 0.75, 0.25), am) * (1.0 - t.r * 0.45) * (1.0 - pin * 0.7) * (0.55 + 0.4 * t.g); EMISSION = OURO * (0.3 + t.r * 2.2) * a.y * 0.9;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
#include "res://shaders/campo_luz.gdshaderinc"
