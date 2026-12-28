shader_type fog;
// Bruma dourada do campo: fina, mora nas baixadas e guarda a luz das flores acesas.
uniform sampler2D relevo_tex : filter_linear, repeat_disable;   // R altura, G altura média ao redor
uniform sampler2D ruido_tex : filter_linear_mipmap, repeat_enable;
uniform float meio_lado = 288.0; uniform float baixa = 0.02; uniform vec3 cor : source_color = vec3(1.0, 0.95, 0.85); uniform vec4 flores[5]; uniform vec3 flor_cor : source_color = vec3(1.0, 0.62, 0.20); uniform float flor_e = 1.0; uniform float vento = 0.0; uniform float geral = 0.003; uniform vec3 cam = vec3(0.0);
float h31(vec3 p) { p = fract(p * 0.1031); p += dot(p, p.zyx + 31.32); return fract((p.x + p.y) * p.z); }
void fog() {
	vec3 p = WORLD_POSITION; vec2 r = textureLod(relevo_tex, p.xz / (meio_lado * 2.0) + 0.5, 0.0).rg; float alt = p.y - r.r; float baixada = smoothstep(-1.5, 5.0, r.g - r.r); vec2 v = vec2(vento * 1.6, vento * 0.7); float n = textureLod(ruido_tex, (p.xz + v) / 118.0, 1.0).r * 0.6 + textureLod(ruido_tex, (p.xz - v * 0.6 + p.y) / 47.0, 1.0).b * 0.4;
	float d = baixa * exp(-max(alt, 0.0) / (6.0 + 5.0 * baixada)) * (0.35 + 1.0 * smoothstep(0.25, 0.8, n)) * (0.5 + baixada) * step(-3.0, alt); float a = 0.0; for (int i = 0; i < 3; i++) if (flores[i].w > 0.0) { float k = distance(p, flores[i].xyz); a += flores[i].w * (exp(-k / 7.0) * 1.7 + exp(-k / 22.0) * 0.40); }
	d = d * mix(0.35, 1.0, smoothstep(6.0, 34.0, distance(p, cam))) + geral * smoothstep(8.0, 60.0, distance(p, cam)) * (0.6 + 0.8 * n); d += a * flor_e * 0.004;
	DENSITY = max(d + (h31(p * 7.3 + fract(TIME) * 91.0) - 0.5) / 1024.0, 0.0); ALBEDO = mix(cor, flor_cor, clamp(a * 0.5, 0.0, 0.6)); EMISSION = flor_cor * min(a * flor_e * 0.7, 4.0);
}
