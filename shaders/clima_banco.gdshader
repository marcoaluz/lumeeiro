shader_type spatial;
// Banco de névoa rasteira em cartões moles (qualidade 0): acompanha a câmera em ladrilhos e assenta no relevo.
render_mode unshaded, blend_mix, cull_disabled, shadows_disabled, depth_draw_never;
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN (base negativa estoura em algumas placas)
uniform sampler2D ruido_tex : filter_linear_mipmap, repeat_enable;
uniform sampler2D relevo_tex : filter_linear, repeat_disable;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;
uniform float meio_lado = 288.0;
uniform float lado = 190.0;
uniform vec3 cor : source_color = vec3(0.1, 0.2, 0.22);
uniform float dens = 0.5;
uniform float t = 0.0;
varying float a0; varying vec2 sem; varying vec3 vpos;
void vertex() {
	vec4 s = INSTANCE_CUSTOM; vec3 cam = CAMERA_POSITION_WORLD; vec2 b = s.xy * lado + vec2(t * 0.8, t * 0.3) * (0.5 + s.z); vec2 r = mod(b - cam.xz + lado * 0.5, lado) - lado * 0.5; vec2 p = cam.xz + r; vec2 h = textureLod(relevo_tex, p / (meio_lado * 2.0) + 0.5, 0.0).rg; float baixada = smoothstep(-2.0, 4.0, h.g - h.r);
	float tam = 13.0 + 11.0 * s.z; vec3 c = vec3(p.x, h.r + tam * 0.16, p.y); vec4 v = VIEW_MATRIX * vec4(c, 1.0); vec3 up = (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz; v.xyz += vec3(1.0, 0.0, 0.0) * (UV.x - 0.5) * tam * 2.4 + up * (0.5 - UV.y) * tam * 0.72; vpos = v.xyz; sem = s.zw * 13.0;
	a0 = dens * (0.25 + baixada) * smoothstep(0.5, 0.36, length(r) / lado) * smoothstep(5.0, 22.0, length(r)); POSITION = PROJECTION_MATRIX * v;
}
void fragment() {
	vec2 p = UV * 2.0 - 1.0; float n = texture(ruido_tex, UV * vec2(0.34, 0.15) + sem + vec2(t * 0.004, 0.0)).r * 0.6 + texture(ruido_tex, UV * vec2(0.8, 0.36) + sem.yx - vec2(t * 0.006, 0.0)).b * 0.4;
	float m = potz(max(1.0 - dot(p, p), 0.0), 1.3) * smoothstep(0.22, 0.75, n); float z = texture(depth_tex, SCREEN_UV).r; vec4 q = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, z, 1.0); float dz = -q.z / q.w + vpos.z;
	ALBEDO = cor; ALPHA = clamp(m * a0 * smoothstep(0.0, 5.0, dz), 0.0, 1.0);
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(60.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
