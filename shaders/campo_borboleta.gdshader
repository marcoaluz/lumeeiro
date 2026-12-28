shader_type spatial;
render_mode cull_disabled;
// Borboletas ao longe: rondam a cabeça da flor. custom = acasos; UV2 = (lado, parte); UV = desenho da asa.
#include "res://shaders/campo_comum.gdshaderinc"
varying vec3 wp; varying vec4 cu; varying float bate;
void vertex() {
	cu = INSTANCE_CUSTOM; vec3 o = MODEL_MATRIX[3].xyz; float e = length(MODEL_MATRIX[1].xyz); float t = relogio * (0.22 + cu.x * 0.16) + cu.y * 60.0; vec3 p0 = vec3(sin(t) * 6.0 + sin(t * 2.3 + cu.z * 9.0) * 2.4, sin(t * 1.7 + cu.x * 9.0) * 2.0 + sin(t * 6.1) * 0.35, cos(t * 0.9) * 6.0 + cos(t * 2.1) * 2.0); float t1 = t + 0.02; vec3 p1 = vec3(sin(t1) * 6.0 + sin(t1 * 2.3 + cu.z * 9.0) * 2.4, sin(t1 * 1.7 + cu.x * 9.0) * 2.0, cos(t1 * 0.9) * 6.0 + cos(t1 * 2.1) * 2.0); vec3 f = nrm((p1 - p0) * vec3(1.0, 0.3, 1.0));
	bate = sin(relogio * (9.0 + cu.z * 5.0) + cu.x * 40.0) * 0.62 + 0.42; float l = UV2.x * 2.0 - 1.0; float an = bate * (UV2.y > 0.75 ? 1.0 : 0.88); vec3 v = VERTEX; float x = abs(v.x); v = vec3(l * x * cos(an), x * sin(an), v.z); vec3 n = vec3(-l * sin(an), cos(an), 0.0); vec3 r = nrm(cross(f, vec3(0.0, 1.0, 0.0))); vec3 u = cross(r, f); wp = o + p0 + (r * v.x + u * v.y - f * v.z) * e; VERTEX = wp; NORMAL = nrm(r * n.x + u * n.y); MODELVIEW_MATRIX = VIEW_MATRIX; MODELVIEW_NORMAL_MATRIX = mat3(VIEW_MATRIX);
}
void fragment() {
	float k = COLOR.r; float bor = smoothstep(0.80, 0.93, k); vec2 p = UV * 6.0; float raiz = smoothstep(0.55, 0.45, abs(fract(atan(p.y, p.x + 0.01) * 3.2) - 0.5)); float fam = cu.w; vec3 b = fam < 0.4 ? vec3(0.86, 0.52, 0.05) : (fam < 0.7 ? vec3(0.10, 0.30, 0.80) : vec3(0.88, 0.86, 0.76)); vec3 c = mix(b, b * 0.55, (1.0 - raiz) * 0.5); c = mix(c, vec3(0.025, 0.018, 0.020), bor); float pt = smoothstep(0.35, 0.2, length(fract(vec2(COLOR.g * 26.0, k * 11.0 + 0.3)) - 0.5)) * bor; c = mix(c, vec3(0.9, 0.85, 0.7), pt); if (UV2.y < 0.25) c = vec3(0.03, 0.02, 0.015);
	ALBEDO = c; NORMAL = FRONT_FACING ? NORMAL : -NORMAL; ROUGHNESS = 0.6; SPECULAR = 0.3; BACKLIGHT = vec3(1.0, 0.95, 0.8) * (1.0 - bor * 0.8) * step(0.25, UV2.y); EMISSION = vec3(0.0);
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
#include "res://shaders/campo_luz.gdshaderinc"
