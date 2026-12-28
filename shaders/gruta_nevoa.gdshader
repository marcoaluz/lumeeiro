shader_type fog;
// Névoa da gruta: fria, parada, mais densa rente ao chão; cada poça de cristal a tinge (até 16 drusas mais perto da câmera).
uniform sampler2D relevo_tex : filter_linear, repeat_disable; uniform sampler2D ruido_tex : filter_linear_mipmap, repeat_enable;
uniform float meio_lado = 288.0; uniform float baixa = 0.03; uniform float geral = 0.006; uniform vec3 cor : source_color = vec3(0.5, 0.6, 0.8); uniform vec4 pocas[16]; uniform vec4 pocas_cor[16]; uniform vec4 flores[5]; uniform vec3 flor_cor : source_color = vec3(1.0, 0.75, 0.45); uniform float flor_e = 1.0; uniform float poca_e = 1.0; uniform float vento = 0.0; uniform vec3 cam = vec3(0.0);
float h31(vec3 p) { p = fract(p * 0.1031); p += dot(p, p.zyx + 31.32); return fract((p.x + p.y) * p.z); }
void fog() {
	vec3 p = WORLD_POSITION; vec2 r = textureLod(relevo_tex, p.xz / (meio_lado * 2.0) + 0.5, 0.0).rg; float alt = p.y - r.r; vec2 v = vec2(vento * 0.35, vento * 0.2); float n = textureLod(ruido_tex, (p.xz + v + p.y * 0.6) / 74.0, 1.0).r * 0.6 + textureLod(ruido_tex, (p.xz - v * 0.6 - p.y) / 31.0, 1.0).b * 0.4; float nu = smoothstep(0.22, 0.80, n);
	float d = baixa * exp(-max(alt, 0.0) / 5.0) * (0.3 + nu) * step(-3.0, alt) + geral * (0.35 + 1.1 * nu); vec3 e = vec3(0.0); for (int i = 0; i < 16; i++) { if (pocas[i].w <= 0.0) break; float k = distance(p, pocas[i].xyz); float g = exp(-k / (pocas[i].w * 0.58)); e += pocas_cor[i].rgb * pocas_cor[i].a * g; }
	e *= poca_e * (0.35 + 0.9 * nu); float a = 0.0; for (int i = 0; i < 3; i++) if (flores[i].w > 0.0) { float k = distance(p, flores[i].xyz); a += flores[i].w * (exp(-k / 8.0) * 1.7 + exp(-k / 26.0) * 0.38); }
	d = d * mix(0.35, 1.0, smoothstep(4.0, 24.0, distance(p, cam))); d += a * flor_e * 0.004; DENSITY = max(d + (h31(p * 7.3 + fract(TIME) * 91.0) - 0.5) / 1024.0, 0.0); ALBEDO = mix(cor, flor_cor, clamp(a * 0.4, 0.0, 0.5)); EMISSION = min(e + flor_cor * a * flor_e * 0.30, vec3(6.0));
}
