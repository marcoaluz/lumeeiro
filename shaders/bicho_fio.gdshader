shader_type spatial;
render_mode blend_mix, unshaded, cull_disabled, depth_draw_never, shadows_disabled;
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
// Fio de seda entre dois pontos do mundo, sempre de frente para quem olha. fio_a.w = barriga, fio_b.w = alfa
instance uniform vec4 fio_a = vec4(0.0); instance uniform vec4 fio_b = vec4(0.0, 1.0, 0.0, 0.0); uniform vec3 cor : source_color = vec3(0.86, 0.93, 1.0); uniform float grossura = 0.011;
vec3 em(float u) { vec3 d = fio_b.xyz - fio_a.xyz; return fio_a.xyz + d * u + vec3(0.0, -fio_a.w * 4.0 * u * (1.0 - u), 0.0) + vec3(sin(TIME * 9.0 + u * 17.0), cos(TIME * 7.0 + u * 13.0), sin(TIME * 8.0 + u * 11.0)) * 0.03 * u * (1.0 - u) * 4.0; }
void vertex() { float u = UV.y; vec3 p = em(u), q = em(u + 0.02); float d = distance(p, CAMERA_POSITION_WORLD); vec3 s = nrm(cross(q - p, p - CAMERA_POSITION_WORLD)); p += s * (UV.x - 0.5) * 2.0 * max(grossura, d * 0.0011); POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(p, 1.0); }
void fragment() { float x = clamp(1.0 - abs(UV.x * 2.0 - 1.0), 0.0, 1.0); float gl = 0.55 + 0.45 * smoothstep(0.55, 1.0, sin(UV.y * 60.0 - TIME * 14.0)); ALBEDO = cor * (0.75 + 0.9 * gl); ALPHA = clamp(x * 1.6, 0.0, 1.0) * clamp(fio_b.w, 0.0, 1.0) * (0.35 + 0.65 * gl);
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(60.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
