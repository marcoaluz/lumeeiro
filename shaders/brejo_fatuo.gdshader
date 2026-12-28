shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, depth_draw_never, fog_disabled;
// Fogo-fátuo: chama fria que paira sobre a água, com halo largo na névoa. CUSTOM: x = acaso, y = tamanho.
uniform float relogio = 0.0; uniform vec3 olho = vec3(0.0); uniform sampler2D ruido_t : repeat_enable, filter_linear_mipmap; uniform vec3 cor : source_color = vec3(0.45, 1.0, 0.38); uniform float seiva = 0.0;
varying float ac; varying float forca; varying float brasa;
void vertex() {
	ac = INSTANCE_CUSTOM.x; float i = float(INSTANCE_ID); vec3 c = MODEL_MATRIX[3].xyz + vec3(sin(relogio * 0.7 + i * 2.0), sin(relogio * 1.1 + i) * 0.5, cos(relogio * 0.6 + i * 1.7)) * 1.2; float d = distance(c, olho); brasa = 0.65 + 0.35 * sin(relogio * (1.7 + ac) + ac * 40.0) * sin(relogio * 0.37 + ac * 9.0); forca = exp(-d * 0.0075) * smoothstep(7.0, 22.0, d) * smoothstep(-0.35, 0.25, sin(relogio * 0.21 + ac * 50.0)); float t = INSTANCE_CUSTOM.y * 15.0; vec4 v = VIEW_MATRIX * vec4(c, 1.0); v.xy += (UV - 0.5) * vec2(1.0, -1.0) * t; POSITION = PROJECTION_MATRIX * v;
}
void fragment() {
	vec2 p = (UV - 0.5) * 2.0; p.y = -p.y; float r = length(p); float n = texture(ruido_t, vec2(p.x * 0.35 + ac * 7.0, p.y * 0.22 - relogio * 0.16)).r - 0.5; float h = (p.y + 0.05) * 5.5; float w = 0.62 * max(1.0 - h * 0.42, 0.0); float chama = exp(-pow(abs(p.x * 11.0 + n * h * 1.9) / max(w, 0.05), 2.0)) * smoothstep(-0.55, 0.15, h) * smoothstep(2.3, 0.2, h);
	float nuc = exp(-r * r * 420.0); vec3 c = cor * (chama * 1.5 + exp(-r * 7.0) * 0.20 + exp(-r * 2.6) * 0.030 * smoothstep(1.0, 0.5, r)) + vec3(0.85, 1.0, 0.72) * (chama * chama * 0.9 + nuc * 1.6); ALBEDO = c * brasa * smoothstep(1.0, 0.75, r); ALPHA = clamp(forca, 0.0, 1.0);
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(60.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
