shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap, specular_schlick_ggx;
#ifndef LUME_NRM
#define LUME_NRM
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
#endif
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN (base negativa estoura em algumas placas)
uniform sampler2D asa_tex : source_color, filter_linear_mipmap_anisotropic, repeat_disable; uniform sampler2D ruido : filter_linear_mipmap, repeat_enable; uniform vec3 cor_olho : source_color = vec3(0.60, 0.66, 0.22);
instance uniform vec4 asa = vec4(0.6, 0.1, 0.0, 1.0); // amplitude, ângulo médio, fase da batida, abertura dos olhos falsos
instance uniform vec4 luz = vec4(0.0, 0.0, 0.0, 0.0); // suga, dano, morre, elite
varying vec3 v_p;
void vertex() {
	float lado = sign(UV2.y), d = UV2.x, post = step(1.5, abs(UV2.y)); float a = asa.y + asa.x * sin(asa.z - d * 1.15 - post * 0.35) - luz.z * 1.1; a = clamp(a, -1.25, 1.35) + 0.10 * d * sin(asa.z * 2.0 - d * 3.0); vec3 p = VERTEX; p.x = abs(p.x); float s = sin(a), c = cos(a); vec2 q = p.xy - vec2(0.09, 0.04); p.xy = vec2(q.x * c - q.y * s, q.x * s + q.y * c) + vec2(0.09, 0.04); vec3 n = NORMAL; n.x *= lado; n.xy = vec2(n.x * c - n.y * s, n.x * s + n.y * c); p.x *= lado; n.x *= lado; v_p = VERTEX; VERTEX = p; NORMAL = n;
}
float disco(vec2 uv, vec2 c, float r) { return length((uv - c) * vec2(1.0, 0.62)) / r; }
bool colado(vec3 v, vec2 px) { return fract(52.9829189 * fract(dot(px, vec2(0.06711056, 0.00583715)))) < smoothstep(1.7, 0.7, length(v)); } // rente à câmera some em pontilhado: nunca tapa a tela
void fragment() {
	if (!IN_SHADOW_PASS && colado(VERTEX, FRAGCOORD.xy)) discard;
	vec4 t = texture(asa_tex, UV); float post = step(0.5, UV.x); vec2 uv = vec2(fract(UV.x * 2.0), UV.y); float grao = texture(ruido, UV * vec2(34.0, 17.0)).b, gr2 = texture(ruido, UV * vec2(9.0, 5.0)).g; vec3 col = t.rgb * (0.72 + 0.56 * grao); float ab = asa.w;
	vec2 c0 = mix(vec2(0.55, 0.50), vec2(0.56, 0.52), post); float R = mix(0.150, 0.185, post); float r = disco(uv, c0, R) + (gr2 - 0.5) * 0.07; float fora = smoothstep(1.12, 1.0, r); float pal = abs(uv.y - c0.y) / (R * 1.62) / sqrt(max(1.0 - potz((uv.x - c0.x) / R, 2.0), 0.002)); float aberto = smoothstep(ab * 1.15 + 0.03, ab * 1.15 - 0.05, pal); // pálpebra de escamas
	vec3 iris = mix(cor_olho, vec3(0.95, 0.42, 0.10), smoothstep(0.45, 0.85, r)); iris *= 0.55 + 0.45 * smoothstep(0.2, 0.8, texture(ruido, vec2(atan(uv.y - c0.y, uv.x - c0.x) * 1.3, r * 0.2)).r); float pup = smoothstep(0.40, 0.34, r); iris = mix(iris, vec3(0.006), pup); iris = mix(iris, vec3(0.012, 0.008, 0.010), smoothstep(0.80, 0.86, r)); float br = smoothstep(0.034, 0.018, length((uv - c0 + vec2(0.022, 0.040)) * vec2(1.0, 0.62)));
	vec3 fech = col * 0.55; vec3 olho = mix(fech, iris + br * 0.18, aberto); col = mix(col, olho, fora); float c = clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0); float vel = potz(1.0 - c, 2.2);
	NORMAL = nrm((FRONT_FACING ? NORMAL : -NORMAL) + (vec3(grao, gr2, 0.5) - 0.5) * 0.35); ALBEDO = col; ROUGHNESS = 0.92; SPECULAR = 0.15; BACKLIGHT = col * 0.55; RIM = 0.4; RIM_TINT = 0.5;
	float ol = fora * aberto * (1.0 - smoothstep(0.80, 0.86, r)) * (1.0 - pup); vec3 lz = mix(cor_olho, vec3(1.0, 0.10, 0.04), luz.w * 0.85); EMISSION = col * vec3(0.12, 0.18, 0.21) * (0.7 + 2.4 * vel) + (iris * 0.55 * lz + br * 0.05) * ol * (0.10 + 0.26 * ab + 0.9 * luz.x) * (1.0 - luz.z) + vec3(1.0, 0.8, 0.6) * luz.y * (0.12 + vel) + vec3(1.0, 0.06, 0.03) * luz.w * vel * 0.25;
	float al = t.a; if (luz.z > 0.1) { float q = texture(ruido, UV * 2.0).r; al *= step((luz.z - 0.15) * 1.1, q); EMISSION += vec3(1.0, 0.45, 0.15) * smoothstep(0.08, 0.0, q - (luz.z - 0.15) * 1.1) * 2.0; } ALPHA = al; ALPHA_SCISSOR_THRESHOLD = 0.5; ALPHA_ANTIALIASING_EDGE = 0.2; ALPHA_TEXTURE_COORDINATE = UV * 1024.0;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
