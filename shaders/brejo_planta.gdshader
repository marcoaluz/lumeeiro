shader_type spatial;
render_mode cull_disabled;
// Lâminas, hastes e veludos pintados no vértice. COR rgb, a = translucidez; UV = (través, comprimento); UV2 = (balanço, tipo: 0 lâmina, 1 veludo, 2 haste, 3 folha larga ou pétala).
#include "res://shaders/mata_comum.gdshaderinc"
#include "res://shaders/brejo_onda.gdshaderinc"
uniform float some = 80.0; uniform float boia = 0.0;
varying vec3 wp; varying float acaso; varying float tipo; varying float pe;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz; if (some > 0.0) { VERTEX *= smoothstep(some, some * 0.75, distance(o, olho)); acaso = INSTANCE_CUSTOM.w; } else acaso = fract(sin(dot(floor(VERTEX.xz * 0.12), vec2(12.98, 78.23))) * 437.5); tipo = UV2.y; wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; float e = some > 0.0 ? length(MODEL_MATRIX[1].xyz) : 20.0;
	vec3 d = vento(wp, UV2.x * e * 0.045) + foge(wp, UV2.x * min(e * 0.3, 1.5)); if (boia > 0.0) { vec3 a = aneis(o.xz); d.y += a.x * 1.2 + sin(relogio * 0.9 + o.x) * 0.02; d.xz += -a.yz * UV2.x * e * 0.8; } wp += d; pe = VERTEX.y; VERTEX += (inverse(MODEL_MATRIX) * vec4(d, 0.0)).xyz;
}
void fragment() {
	if (!IN_SHADOW_PASS && vaza(wp, FRAGCOORD.xy)) discard;
	vec4 cv = clamp(COLOR, 0.0, 1.0); vec3 c = pow(cv.rgb, vec3(2.2)); vec4 q = texture(ruido_t, wp.xz * 0.05 + wp.y * 0.07 + acaso); vec4 q2 = texture(ruido_t, UV * vec2(0.30, 1.9) + acaso * 3.0); vec3 N = FRONT_FACING ? NORMAL : -NORMAL; vec3 V = VIEW; float ro = 0.55, sp = 0.4; float nerv = 0.0; float d = distance(wp, olho); float fino = smoothstep(34.0, 8.0, d);
	if (tipo < 0.5) { float k = UV.x * 9.0; float f = abs(fract(k) - 0.5) * 2.0; nerv = smoothstep(0.55, 1.0, f) * fino; float meio = exp(-(UV.x - 0.5) * (UV.x - 0.5) * 420.0); c *= mix(1.0, 0.72, nerv * 0.8) * mix(0.70, 1.22, q2.r) * (1.0 + meio * 0.45); c = mix(c, vec3(0.20, 0.13, 0.05) * (0.6 + q2.g), smoothstep(0.62, 0.95, q2.b + UV.y * 0.32 - 0.12) * 0.8); vec3 lado = dFdx(VERTEX) * dFdx(UV.x) + dFdy(VERTEX) * dFdy(UV.x); float ll = length(lado); if (ll > 1e-9) N = seguro(N + lado / ll * (fract(k) - 0.5) * 0.55 * fino, N); ro = 0.42; }
	else if (tipo < 1.5) { float g = texture(ruido_t, UV * vec2(3.0, 2.2)).a; float g2 = texture(ruido_t, UV * vec2(9.0, 7.0)).a; c *= 0.45 + 0.9 * mix(0.5, g, fino * 0.5 + 0.5) * (0.5 + g2); float ra = 1.0 - clamp(dot(N, V), 0.0, 1.0); c += vec3(0.16, 0.10, 0.05) * ra * ra * 0.9; ro = 0.95; sp = 0.12; N = seguro(N + (vec3(g, g2, 0.5) - 0.5) * 0.5 * fino, N); }
	else if (tipo < 2.5) { c *= mix(0.70, 1.15, q2.r) * (0.85 + 0.15 * sin(UV.x * 56.0) * fino); ro = 0.38; }
	else { float k = (UV.y * 9.0 + abs(UV.x - 0.5) * 7.0); float f = abs(fract(k) - 0.5) * 2.0; float meio = exp(-(UV.x - 0.5) * (UV.x - 0.5) * 300.0); nerv = max(smoothstep(0.80, 1.0, f) * 0.6, meio) * fino; c = mix(c, c * vec3(1.6, 1.45, 1.2), nerv * 0.6) * mix(0.78, 1.18, q2.r); ro = 0.28; sp = 0.5; }
	c *= mix(0.72, 1.18, fract(acaso * 7.3)); vec2 a = acorda(wp); float ch = smoothstep(-0.2, 1.2, wp.y - max(altura_chao(wp.xz), 0.0)); c = desbota(c, a.x) * mix(0.40, 1.0, ch); float mo = smoothstep(0.7, 0.0, wp.y); c *= mix(1.0, 0.55, mo); ALBEDO = c; NORMAL = N; ROUGHNESS = mix(ro, 0.25, mo); SPECULAR = sp; BACKLIGHT = c * cv.a * (1.0 - nerv * 0.5) * 1.15; AO = mix(0.4, 1.0, ch); AO_LIGHT_AFFECT = 0.3;
	EMISSION = vec3(0.16, 0.62, 0.28) * a.x * cv.a * (tipo < 0.5 ? smoothstep(0.80, 1.0, UV.y) * 0.10 : nerv * 0.08) + c * a.x * step(2.5, tipo) * smoothstep(0.62, 0.74, UV2.x) * 0.55 + vec3(1.0, 0.62, 0.22) * a.y * (c + 0.05) * 1.6;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
