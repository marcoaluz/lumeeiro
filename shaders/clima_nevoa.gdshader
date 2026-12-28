shader_type fog;
// Névoa que mora no chão: empoça nas baixadas, enrola nos bancos de ruído, guarda o âmbar das flores acesas.
uniform sampler2D relevo_tex : filter_linear, repeat_disable;   // R altura, G altura média ao redor
uniform sampler2D ruido_tex : filter_linear_mipmap, repeat_enable;
uniform float meio_lado = 288.0;
uniform float baixa = 0.05;
uniform float espessura = 4.5;
uniform float bancos = 0.012;
uniform vec3 cor : source_color = vec3(0.6, 0.8, 0.85);
uniform vec4 flores[5];          // xyz, acesa 0..1
uniform vec3 flor_cor : source_color = vec3(1.0, 0.70, 0.28);
uniform float flor_e = 1.0;
uniform float vento = 0.0;
uniform float geral = 0.004;      // névoa do ar todo, que abre um claro em volta da câmera
uniform vec3 cam = vec3(0.0);
float h31(vec3 p) { p = fract(p * 0.1031); p += dot(p, p.zyx + 31.32); return fract((p.x + p.y) * p.z); }
void fog() {
	vec3 p = WORLD_POSITION; vec2 r = textureLod(relevo_tex, p.xz / (meio_lado * 2.0) + 0.5, 0.0).rg; float alt = p.y - r.r; float baixada = smoothstep(-1.5, 5.0, r.g - r.r);
	vec2 q = p.xz + vec2(p.y * 0.7, -p.y * 0.5); vec2 v = vec2(vento * 0.9, vento * 0.35);
	float n = textureLod(ruido_tex, (q + v) / 118.0, 1.0).r * 0.6 + textureLod(ruido_tex, (q * 1.0 - v * 0.6) / 47.0, 1.0).b * 0.4;
	float nu = smoothstep(0.24, 0.78, n); float esp = espessura * (0.55 + 1.5 * baixada) * (0.5 + nu);
	float d = baixa * exp(-max(alt, 0.0) / esp) * (0.25 + 0.75 * nu) * (0.35 + 1.15 * baixada) * step(-3.0, alt);
	d += bancos * smoothstep(0.42, 0.85, n) * exp(-max(alt - 6.0, 0.0) / 34.0);
	float a = 0.0; for (int i = 0; i < 5; i++) if (flores[i].w > 0.0) { float k = distance(p, flores[i].xyz); a += flores[i].w * (exp(-k / 8.0) * 1.7 + exp(-k / 26.0) * 0.38); }
	d = d * mix(0.45, 1.0, smoothstep(5.0, 30.0, distance(p, cam))) + geral * smoothstep(8.0, 46.0, distance(p, cam)) * (0.6 + 0.8 * n);
	d += a * flor_e * 0.004;
	DENSITY = max(d + (h31(p * 7.3 + fract(TIME) * 91.0) - 0.5) / 1024.0, 0.0); ALBEDO = mix(cor, flor_cor, clamp(a * 0.5, 0.0, 0.6)); EMISSION = flor_cor * min(a * flor_e * 0.36, 2.0);
}
