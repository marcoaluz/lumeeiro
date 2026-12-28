shader_type spatial;
render_mode cull_disabled;
// Cristal que brilha por dentro. COR r = altura, g = acaso da face; UV = (través da face, altura). custom: x acaso, y família.
#include "res://shaders/gruta_comum.gdshaderinc"
uniform float some = 0.0; uniform float unico = 0.0; uniform float familia = 0.0; uniform float acesa = -1.0; uniform float forca_c = 1.0;
varying vec3 wp; varying vec3 lp; varying vec4 cu; varying float tam;
void vertex() { cu = unico > 0.5 ? vec4(0.37, familia, 0.6, 0.4) : INSTANCE_CUSTOM; if (some > 0.0) VERTEX *= smoothstep(some, some * 0.75, distance(MODEL_MATRIX[3].xyz, olho)); wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; vec3 e = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz)); lp = VERTEX * e; tam = e.y; vec3 n = nrm(mat3(MODEL_MATRIX) * (NORMAL / max(e * e, vec3(1e-6)))); NORMAL = nrm(inverse(mat3(MODEL_MATRIX)) * n); }
void fragment() {
	if (!IN_SHADOW_PASS && vaza(wp, FRAGCOORD.xy)) discard;
	vec4 cv = clamp(COLOR, 0.0, 1.0); vec3 N = FRONT_FACING ? NORMAL : -NORMAL; vec3 V = VIEW; float nv = clamp(dot(N, V), 0.0, 1.0); vec3 cor = cor_cristal(cu.y); vec2 a = acorda(wp); float viva = acesa >= 0.0 ? acesa : mix(0.42, 1.0, a.x); viva *= pulsa(cu.x);
	// planos internos: o ruído é lido em duas fundezas ao longo do raio que entra
	vec3 vo = nrm((vec4(-V, 0.0) * VIEW_MATRIX).xyz); vec3 no = nrm((vec4(N, 0.0) * VIEW_MATRIX).xyz); vec3 rf = refract(vo, no, 0.66); if (dot(rf, rf) < 0.01) rf = vo; vec3 p1 = lp + rf * 0.35, p2 = lp + rf * 1.0; float f1 = texture(ruido_t, vec2(p1.x + p1.z * 0.7, p1.y * 0.55) * 0.16 + cu.x).a, f2 = texture(ruido_t, vec2(p2.z - p2.x * 0.6, p2.y * 0.40) * 0.11 + cu.z).r; float frat = smoothstep(0.62, 0.68, f1) * 0.7 + potz(1.0 - abs(f2 - 0.5) * 2.0, 14.0) * 0.8; float nuv = smoothstep(0.30, 0.80, f2);
	float x = abs(UV.x * 2.0 - 1.0); float fw = max(fwidth(UV.x), 1e-4); float are = smoothstep(1.0 - max(0.05, fw * 1.5), 1.0, x) * smoothstep(0.35, 0.06, fw); float alto = cv.r; float fres = potz(1.0 - nv, 3.0); float base = mix(1.0, 0.36, smoothstep(0.0, 0.95, alto)); float centro = potz(nv, 1.5);
	vec3 dentro = cor * (0.10 + 1.55 * centro * base * base * (0.25 + 1.0 * nuv) + 0.55 * frat * (0.3 + centro) * base) * mix(0.75, 1.25, cv.g); dentro += mix(cor, vec3(1.0), 0.25) * (are * 0.40 + frat * are * 0.6) + mix(cor, vec3(1.0), 0.30) * smoothstep(0.86, 1.0, alto) * 0.35;
	vec3 r = reflect(-V, N); vec3 rw = nrm((vec4(r, 0.0) * VIEW_MATRIX).xyz); float cint = smoothstep(0.60, 0.92, texture(ruido_t, rw.xz * 1.3 + rw.y * 0.7 + cv.g * 3.0).r) * (0.15 + fres); float hd = distance(wp, heroi);
	EMISSION = dentro * viva * 2.7 * forca_c + mix(cor, vec3(1.0), 0.6) * cint * 0.45 * (0.35 + viva) + vec3(1.0, 0.62, 0.28) * cint * 1.6 / (1.0 + hd * hd * 0.02) + OURO * a.y * (0.6 + are) * 1.4; ALBEDO = mix(cor * 0.22, vec3(0.30, 0.32, 0.38), 0.35 + 0.3 * fres) * mix(0.6, 1.0, alto); NORMAL = N; ROUGHNESS = 0.10; SPECULAR = 0.75; RIM = 0.0; BACKLIGHT = cor * 0.6;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
