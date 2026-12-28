shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap;
// Língua: tubo grosso e pegajoso dobrado por uma curva de quatro pontos do mundo. UV = (volta, t); CUSTOM0.x = fenda da ponta.
uniform sampler2D rel : filter_linear_mipmap_anisotropic, repeat_enable; uniform vec3 a = vec3(0.0); uniform vec3 b = vec3(0.0, 0.0, -1.0); uniform vec3 c = vec3(0.0, 0.0, -2.0); uniform vec3 d = vec3(0.0, 0.0, -3.0); uniform vec3 cima = vec3(0.0, 1.0, 0.0);
uniform float grossa = 1.0; uniform vec3 tinta : source_color = vec3(1.0); uniform float estica = 0.0; uniform float onda = 0.0; uniform float tempo = 0.0; uniform float brilho = 1.0; varying float tt; varying float comp;
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
float potz(float x, float y) { return y == 2.0 ? x * x : pow(max(x, 0.0), y); } // potência que nunca vira NaN
bool colado(vec3 v, vec2 px) { return fract(52.9829189 * fract(dot(px, vec2(0.06711056, 0.00583715)))) < smoothstep(4.6, 1.8, length(v)); } // some em pontilhado rente à câmera
void vertex() {
	float t = UV.y - (1.0 - CUSTOM0.x) * 0.10; float s = 1.0 - t; vec3 p = a * s * s * s + b * 3.0 * s * s * t + c * 3.0 * s * t * t + d * t * t * t; vec3 e = nrm((b - a) * s * s + (c - b) * 2.0 * s * t + (d - c) * t * t); vec3 x = nrm(cross(e, cima)); vec3 y = cross(x, e);
	comp = length(d - a); float fino = 1.0 - estica * 0.55 * sin(clamp(t, 0.0, 1.0) * 3.14159) * step(t, 0.86); float corda = sin(t * 18.0 - tempo * 40.0) * onda * sin(t * 3.14159); vec3 n = NORMAL; VERTEX = p + (x * VERTEX.x + y * VERTEX.y) * grossa * fino + y * corda; NORMAL = nrm(x * n.x + y * n.y); TANGENT = e; BINORMAL = nrm(cross(NORMAL, e)); tt = t;
}
void fragment() {
	if (!IN_SHADOW_PASS && colado(VERTEX, FRAGCOORD.xy)) discard;
	vec2 u = vec2(UV.x * 2.0, tt * max(comp, 2.0) * 0.32); vec4 r = texture(rel, u * 1.3); vec3 g = vec3(r.rg - 0.5, 0.0); vec3 N = nrm(NORMAL); NORMAL = nrm(N - nrm(BINORMAL) * g.x * 1.5 - nrm(TANGENT) * g.y * 1.5); float nv = clamp(dot(NORMAL, nrm(VIEW)), 0.0, 1.0);
	vec3 k = mix(vec3(0.20, 0.025, 0.030), vec3(0.58, 0.13, 0.12), smoothstep(0.15, 0.85, r.b)); k = mix(k, vec3(0.74, 0.27, 0.23), smoothstep(0.78, 0.92, tt) * 0.5); k *= mix(0.45, 1.0, smoothstep(0.0, 0.16, tt)); float baba = smoothstep(0.45, 0.75, texture(rel, u * 0.4 + vec2(0.0, tempo * 0.05)).b);
	k *= tinta; ALBEDO = k; ROUGHNESS = mix(0.32, 0.12, baba); SPECULAR = 0.6; CLEARCOAT = 0.9; CLEARCOAT_ROUGHNESS = 0.08; BACKLIGHT = vec3(0.35, 0.07, 0.05); RIM = 0.4; RIM_TINT = 0.5; EMISSION = (k * vec3(1.0, 0.45, 0.40) * (0.03 + 0.08 * smoothstep(0.75, 0.95, tt)) + vec3(1.0, 0.45, 0.35) * potz(1.0 - nv, 3.0) * 0.12) * brilho;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
