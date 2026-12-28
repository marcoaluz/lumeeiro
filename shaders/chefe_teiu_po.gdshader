shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, shadows_disabled, diffuse_lambert_wrap;
// Poeira do Teiú: novelos que nascem onde ele pisa ou cava. INSTANCE_CUSTOM = (hora do nascimento, força, semente, vida).
uniform float tempo = 0.0; uniform vec3 tinta : source_color = vec3(0.72, 0.66, 0.50); uniform float brilho = 1.0; varying float id; varying float vv; varying float fo;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float rd(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() {
	float v = max(INSTANCE_CUSTOM.w, 0.05); id = clamp((tempo - INSTANCE_CUSTOM.x) / v, 0.0, 1.0); fo = INSTANCE_CUSTOM.y; vv = INSTANCE_CUSTOM.z; float s = (0.7 + 2.3 * sqrt(id)) * fo * step(id, 0.999); vec3 c = MODEL_MATRIX[3].xyz + vec3((vv - 0.5) * 2.2, 1.5, (fract(vv * 7.3) - 0.5) * 2.2) * id * fo; vec4 cv = VIEW_MATRIX * vec4(c, 1.0); float a = vv * 6.28 + id * 0.8; vec2 q = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * VERTEX.xy * s; MODELVIEW_MATRIX = mat4(vec4(1, 0, 0, 0), vec4(0, 1, 0, 0), vec4(0, 0, 1, 0), vec4(cv.xyz, 1.0)); VERTEX = vec3(q, 0.0); NORMAL = vec3(0.0, 0.5, 0.86);
}
void fragment() {
	vec2 p = UV * 2.0 - 1.0; float n = rd(p * 2.2 + vv * 40.0) * 0.6 + rd(p * 5.0 - vv * 20.0 + id) * 0.4; float d = length(p); float a = smoothstep(1.0, 0.15, d + (n - 0.5) * 0.9) * smoothstep(0.0, 0.08, id) * (1.0 - id) * (1.0 - id) * 0.55; a *= smoothstep(1.0, 5.0, -VERTEX.z);
	ALBEDO = tinta * (0.7 + 0.5 * n); ROUGHNESS = 1.0; SPECULAR = 0.0; ALPHA = clamp(a, 0.0, 1.0); EMISSION = vec3(0.0) * brilho; BACKLIGHT = tinta * 0.5;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
