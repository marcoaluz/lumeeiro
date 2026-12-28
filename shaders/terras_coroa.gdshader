shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_never, shadows_disabled, specular_schlick_ggx;
#include "terras_fx.gdshaderinc"
// Lençol que sobe do chão e se rasga em gotas. par = (tempo 0..1, raio, altura, semente); modo: 0 coroa d'água, 1 coluna d'água, 2 coroa de terra
uniform sampler2D ruido : filter_linear_mipmap, repeat_enable; instance uniform vec4 par = vec4(0.0, 1.0, 1.0, 0.0); instance uniform float modo = 0.0; varying vec2 v_uv; varying float v_ponta;
float dedo(float u, float s) { float a = u * 6.28318; return 0.55 + 0.25 * sin(a * 11.0 + s * 9.0) * sin(a * 3.0 + s * 4.0) + 0.30 * potz(0.5 + 0.5 * sin(a * 19.0 + s * 13.0 + sin(a * 4.0) * 1.5), 4.0) + 0.14 * sin(a * 5.0 - s * 3.0); }
vec3 em(float u, float v) {
	float t = par.x, a = u * 6.28318, s = par.w; float sai = 1.0 - potz(1.0 - t, 2.2);
	if (modo > 0.5 && modo < 1.5) { float k = clamp((t - 0.10) / 0.90, 0.0, 1.0); float h = par.z * 4.0 * k * (1.0 - k) * 1.05; float r = par.y * (0.34 * potz(1.0 - v, 2.6) + 0.075 + 0.055 * sin(v * 17.0 - t * 12.0 + s * 9.0) * v + 0.13 * exp(-potz((v - 0.93) / 0.07, 2.0))) * smoothstep(1.0, 0.95, v) * (1.0 - 0.5 * k); float o = sin(v * 5.0 + s * 20.0) * 0.10 * par.y * v; return vec3(cos(a) * r + o, v * h, sin(a) * r + o * 0.6); }
	float d = dedo(u, s); float alt = par.z * 3.6 * t * potz(1.0 - t, 1.15) * (0.55 + 0.75 * d); float r = par.y * (0.22 + 0.78 * sai); float ab = v * v * (0.30 + 0.62 * t) * par.y * (0.5 + 0.5 * d); if (modo > 1.5) { r = par.y * (0.12 + 0.55 * sai); ab = v * par.y * (0.25 + 0.7 * t) * (0.4 + 0.7 * d); alt *= 1.25; } r += ab; return vec3(cos(a) * r, v * alt * (1.0 - 0.25 * v * t), sin(a) * r);
}
void vertex() { vec2 q = UV; vec3 p = em(q.x, q.y); vec3 du = em(q.x + 0.004, q.y) - em(q.x - 0.004, q.y), dv = em(q.x, q.y + 0.02) - em(q.x, q.y - 0.02); VERTEX = p; NORMAL = nrm(cross(dv, du)); v_uv = q; v_ponta = dedo(q.x, par.w); }
void fragment() {
	float t = par.x; vec3 n = FRONT_FACING ? NORMAL : -NORMAL; vec2 q = vec2(v_uv.x * 6.0, v_uv.y * 1.3 - t * 0.9 + par.w); float a = texture(ruido, q).g, b = texture(ruido, q * vec2(2.7, 2.2) + 0.3).b; float rasga = smoothstep(0.10, 0.75, t) * (0.40 + 0.75 * v_uv.y); float som = a * 0.6 + b * 0.5 - rasga * 0.92 + 0.08; float corpo = smoothstep(0.0, 0.07, som); float borda = smoothstep(0.16, 0.0, som) * corpo;
	n = nrm(n + (vec3(a, b, 0.5) - 0.5) * 0.9); NORMAL = n; float c = clamp(abs(dot(n, VIEW)), 0.0, 1.0), fr = potz(1.0 - c, 3.0); float some = smoothstep(1.0, 0.72, t);
	if (modo > 1.5) { float g = 0.55 + 0.9 * b; ALBEDO = vec3(0.17, 0.105, 0.060) * g; ROUGHNESS = 0.95; SPECULAR = 0.1; EMISSION = ALBEDO * vec3(0.10, 0.12, 0.12); ALPHA = clamp(corpo * some * smoothstep(0.0, 0.05, som), 0.0, 1.0); }
	else { float esp = clamp(borda * 0.9 + smoothstep(0.75, 1.0, v_uv.y) * 0.5 * corpo + smoothstep(0.60, 0.72, b) * 0.5, 0.0, 1.0); ALBEDO = mix(vec3(0.07, 0.20, 0.19), vec3(0.86, 0.95, 0.95), esp); ROUGHNESS = mix(0.05, 0.5, esp); SPECULAR = 0.7; BACKLIGHT = vec3(0.35, 0.55, 0.50) * (0.3 + 0.7 * esp); EMISSION = vec3(0.18, 0.42, 0.41) * (0.14 + 0.95 * fr) + vec3(0.32, 0.46, 0.46) * esp * 0.42; ALPHA = clamp(corpo * some * (0.30 + 0.55 * fr + 0.62 * esp), 0.0, 1.0); }
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.05, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
