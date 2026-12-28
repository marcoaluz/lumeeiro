shader_type spatial;
render_mode cull_disabled;
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN (base negativa estoura em algumas placas)
// Pétala da Flor-Mãe: mesma curvatura calculada das flores-lampião, mas fechada é um botão vivo, não uma flor murcha. CUSTOM0 = ângulo e dobra (murcha, aberta); CUSTOM1 = azimute, ordem, concavidade; CUSTOM2 = base, babado, acaso.
#include "res://shaders/mata_comum.gdshaderinc"
uniform sampler2D petala_t : repeat_disable, filter_linear_mipmap_anisotropic;
uniform float abertura = 0.0; uniform float vida = 1.0; uniform float rede = 0.0; uniform float fase = 0.0;
uniform vec3 cor_base : source_color; uniform vec3 cor_ponta : source_color; uniform vec3 cor_veia : source_color; uniform vec3 cor_dentro : source_color; uniform float pintas = 0.0;
varying vec3 wp; varying float ab; varying float sv; varying float cai; varying vec4 cc;
vec3 forma(vec2 p, vec4 k0, vec4 k1, vec4 k2, float L, float a, float t) {
	float s = clamp(p.y / L, 0.0, 1.0); float murcho = 1.0 - a; float ph = mix(k0.x, k0.z, a), kp = mix(k0.y, k0.w, a); kp += 0.10 * sin(t * 0.8 + k2.w * 6.28) * (0.3 + 0.7 * a) + (1.0 - vida) * a * 0.9 * -sin(t * 7.0 + k2.w * 20.0) * 0.12 - (1.0 - vida) * a * 0.45; if (abs(kp) < 0.02) kp = 0.02;
	float an = ph + kp * s; vec2 c = vec2(sin(an) - sin(ph), cos(ph) - cos(an)) / kp * L; vec2 nn = vec2(-sin(an), cos(an)); float cup = mix(k1.z, k1.w, a) * 0.42; float larg = p.x * mix(0.80, 1.0, a); float be = cup * larg; float x = abs(cup) < 0.01 ? larg : sin(be) / cup; float y = abs(cup) < 0.01 ? 0.0 : (1.0 - cos(be)) / cup;
	float bo = s * s * abs(p.x) / 3.0; y += k2.z * bo * sin(p.y * 2.3 + sign(p.x) * 1.3 + k2.w * 9.0) * 0.6; y -= murcho * 0.05 * cos(p.x * 5.5) * s;
	vec3 v = vec3(k2.x + c.x + nn.x * y, k2.y + c.y + nn.y * y, x); float q = k1.x; return vec3(v.x * cos(q) - v.z * sin(q), v.y, v.x * sin(q) + v.z * cos(q));
}
void vertex() {
	float o = CUSTOM1.y * 0.62; ab = smoothstep(o, o + 0.38, abertura); float L = UV2.x; float t = relogio + fase; vec2 p = vec2(VERTEX.x, VERTEX.z); vec3 v = forma(p, CUSTOM0, CUSTOM1, CUSTOM2, L, ab, t), dx = forma(p + vec2(0.03, 0.0), CUSTOM0, CUSTOM1, CUSTOM2, L, ab, t), dy = forma(p + vec2(0.0, 0.03), CUSTOM0, CUSTOM1, CUSTOM2, L, ab, t);
	NORMAL = seguro(cross(dx - v, dy - v), vec3(0.0, 1.0, 0.0)); cai = smoothstep(0.0, 0.16, (1.0 - vida) * 0.62 - CUSTOM2.w * 0.95 - 0.02) * step(0.5, abertura); float g = cai * cai; v.y = mix(v.y, 0.4 + v.y * 0.06, g); v.xz *= 1.0 + 0.5 * g; v.x += sin(g * 7.0 + CUSTOM2.w * 9.0) * g * 1.2; sv = VERTEX.z / L; cc = COLOR; VERTEX = v; wp = (MODEL_MATRIX * vec4(v, 1.0)).xyz; vec3 d = foge(wp, sv * 0.8); VERTEX += d; wp += d;
}
void fragment() {
	if (!IN_SHADOW_PASS && vaza(wp, FRAGCOORD.xy)) discard;
	vec3 t = texture(petala_t, UV).rgb; float ve = t.r; float vol = cc.g; float bord = potz(abs(UV.x * 2.0 - 1.0), 3.0); float ar = 0.80 + 0.20 * sin(relogio * 0.9 - sv * 3.0 + cc.b * 2.0); vec3 N = FRONT_FACING ? NORMAL : -NORMAL; vec3 V = VIEW; float ra = 1.0 - clamp(dot(N, V), 0.0, 1.0);
	// por fora marfim com veio verde na base; por dentro ouro que nasce do miolo
	vec3 fora = mix(vec3(0.30, 0.38, 0.20), vec3(0.72, 0.68, 0.60), smoothstep(0.02, 0.38, sv)); fora = mix(fora, vec3(0.78, 0.52, 0.52), smoothstep(0.55, 1.0, sv) * 0.55 + bord * 0.25); vec3 dentro = mix(cor_base, cor_ponta, smoothstep(0.0, 0.85, sv + (cc.b - 0.5) * 0.2)); vec3 c = mix(fora, dentro, clamp(ab * 0.85 + vol * 0.1, 0.0, 1.0)) * mix(0.72, 1.10, t.b); c = mix(c, cor_veia * 0.7, ve * 0.22);
	float cor_viva = smoothstep(0.02, 0.9, abertura); float frente = exp(-quad((sv - (abertura * 1.9 - 0.3)) / 0.12)) * step(0.01, abertura) * smoothstep(1.0, 0.7, abertura); float brecha = (1.0 - ab) * bord * smoothstep(0.1, 0.5, sv) * (0.35 + 0.65 * ar);
	EMISSION = vec3(1.0, 0.58, 0.20) * brecha * 0.20 + cor_veia * ve * (1.0 - 0.5 * sv) * (0.05 + 0.70 * cor_viva) * ar + cor_dentro * potz(max(1.0 - sv, 0.0), 1.8) * cor_viva * 1.05 + c * (0.05 * cor_viva + 0.015) + cor_veia * frente * (0.4 + ve) * 2.2 + vec3(1.0, 0.72, 0.38) * ra * ra * cor_viva * 0.10;
	vec2 dh = vec2(dFdx(t.b * 0.5 - ve * 0.6), dFdy(t.b * 0.5 - ve * 0.6)); vec3 X = dFdx(VERTEX), Y = dFdy(VERTEX); float j = dot(X, cross(Y, N)); N = abs(j) > 1e-12 ? seguro(N - clamp((cross(Y, N) * dh.x + cross(N, X) * dh.y) / j * 0.12, -1.2, 1.2), N) : N; NORMAL = N; ALBEDO = c * mix(0.55, 1.0, cc.r); ROUGHNESS = 0.42; SPECULAR = 0.45; BACKLIGHT = c * mix(0.55, 0.62, ab) * (1.0 - ve * 0.4); AO = cc.r; AO_LIGHT_AFFECT = 0.2;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
