shader_type spatial;
render_mode cull_disabled;
// Folha de capim. COR r = altura 0..1, g = acaso, b = oclusão, a = secura. custom: x acaso, y palha da moita.
#include "res://shaders/campo_comum.gdshaderinc"
uniform float some = 90.0; uniform float de = 0.0; uniform float mole = 1.0;
varying vec3 wp; varying float acaso; varying float palha; varying float vt;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz; float dd = distance(o, olho); float k = smoothstep(some, some * 0.74, dd) * (de > 0.0 ? smoothstep(de * 0.72, de, dd) : 1.0); VERTEX *= k; wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; float e = length(MODEL_MATRIX[1].xyz) * k; float h = clamp(COLOR.r, 0.0, 1.0); acaso = fract(INSTANCE_CUSTOM.x + COLOR.g); palha = INSTANCE_CUSTOM.y;
	vt = rajada(o.xz); float w = h * h * min(e, 14.0) * mole; float t = relogio * (1.5 + acaso * 0.8) + acaso * 9.0; vec3 d = vec3(0.86, -0.22, 0.42) * (0.05 + 0.24 * vt) * w + vec3(sin(t), 0.0, cos(t * 0.83)) * (0.012 + 0.030 * vt) * w + foge(wp, h * min(e * 0.4, 2.0)); wp += d; VERTEX += (inverse(MODEL_MATRIX) * vec4(d, 0.0)).xyz;
}
void fragment() {
	if (!IN_SHADOW_PASS && vaza(wp, FRAGCOORD.xy)) discard;
	vec4 cv = clamp(COLOR, 0.0, 1.0); vec4 q = texture(ruido_t, wp.xz * 0.011); float d = distance(wp, olho); vec2 a = acorda(wp);
	vec3 esc = vec3(0.045, 0.125, 0.020), viv = vec3(0.140, 0.290, 0.030), lim = vec3(0.300, 0.420, 0.045), pal = vec3(0.560, 0.420, 0.170); vec3 c = mix(esc, viv, smoothstep(0.0, 0.65, acaso + (q.r - 0.5) * 0.8)); c = mix(c, lim, smoothstep(0.62, 1.0, acaso) * 0.75);
	float sc = clamp(cv.a * 0.9 + palha * 0.55 + (q.g - 0.60) * 0.8 + smoothstep(0.70, 1.0, cv.r) * (0.25 + 0.5 * fract(acaso * 7.3)) - 0.42, 0.0, 1.0); c = mix(c, pal * mix(0.75, 1.15, fract(acaso * 3.1)), smoothstep(0.15, 0.75, sc)); c *= mix(vec3(0.72, 0.70, 0.62), vec3(1.0), smoothstep(0.0, 0.45, cv.r));
	float x = UV.x * 2.0 - 1.0; float fw = fwidth(UV.x); float fio = 0.5 + 0.5 * cos(x * 26.0 + acaso * 6.0); fio = mix(fio, 0.5, smoothstep(0.03, 0.12, fw)); float mestra = exp(-x * x * 90.0) * smoothstep(0.25, 0.05, fw); c *= 0.86 + 0.24 * fio; c = mix(c, c * vec3(1.5, 1.4, 1.3) + 0.02, mestra * 0.55); float man = smoothstep(0.62, 0.80, texture(ruido_t, UV * vec2(0.13, 0.9) + acaso * 3.0).a); c = mix(c, vec3(0.34, 0.17, 0.06), man * 0.55 * step(0.45, acaso));
	vec3 N = FRONT_FACING ? NORMAL : -NORMAL; float ao = cv.b; c = vico(c, a.x) * mix(0.34, 1.0, ao); ALBEDO = c; NORMAL = N; ROUGHNESS = 0.52; SPECULAR = 0.38; BACKLIGHT = mix(vec3(0.86, 1.0, 0.28), vec3(1.0, 0.82, 0.46), smoothstep(0.2, 0.8, sc)) * mix(0.35, 0.95, ao) * (1.0 - mestra * 0.5) * (0.8 + 0.2 * fio) * (1.0 - man * 0.5); AO = ao; AO_LIGHT_AFFECT = 0.25;
	EMISSION = OURO * (0.25 + cv.r * cv.r * 1.9) * a.y * 1.15 + OURO * a.x * smoothstep(0.80, 1.0, cv.r) * 0.05;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
#include "res://shaders/campo_luz.gdshaderinc"
