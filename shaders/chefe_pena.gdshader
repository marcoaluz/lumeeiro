shader_type spatial;
render_mode cull_disabled, alpha_to_coverage, diffuse_lambert_wrap, specular_schlick_ggx;
// Penas do Urutau: recorte do atlas, barbas finas de perto, plumas que eriçam e tremem, papo que brilha por dentro.
uniform sampler2D cor : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D relevo : hint_default_white, filter_linear_mipmap_anisotropic, repeat_disable;
uniform float erica = 0.0; uniform float vento = 0.2; uniform float flexao = 0.0; uniform float papo = 0.0; uniform float tempo = 0.0; uniform float some = 0.0; uniform vec3 matiz : source_color = vec3(1.0); uniform float brilho = 1.0;
varying float v_t; varying float v_papo; varying float v_rnd; varying float v_l;
void vertex() {
	float L = CUSTOM0.x; float r = fract(CUSTOM0.y); v_papo = floor(CUSTOM0.y) / 15.0; float f = CUSTOM0.z; float t = CUSTOM0.w; v_t = t; v_rnd = r; v_l = L;
	float e = erica * (0.55 + 0.9 * r); float tt = t * t;
	float trem = sin(tempo * (7.0 + r * 9.0) + r * 40.0) * 0.02 * vento + sin(tempo * 31.0 + r * 60.0) * 0.025 * max(erica - 0.3, 0.0);
	VERTEX += NORMAL * L * f * (max(e, -0.12) * 0.62 * t + trem * tt);
	VERTEX += BINORMAL * L * f * max(e, 0.0) * -0.16 * tt;
	if (L > 4.4) VERTEX += NORMAL * L * tt * (flexao * (0.5 + 0.5 * smoothstep(5.0, 9.5, L)) + sin(tempo * 9.0 + r * 30.0 + t * 3.0) * 0.004 * vento);
}
bool colado(vec3 v, vec2 px) { return fract(52.9829189 * fract(dot(px, vec2(0.06711056, 0.00583715)))) < smoothstep(4.6, 1.8, length(v)); } // some em pontilhado quando passa rente à câmera, para não tapar a tela
void fragment() {
	if (!IN_SHADOW_PASS && colado(VERTEX, FRAGCOORD.xy)) discard;
	vec4 a = texture(cor, UV); vec3 n = texture(relevo, UV).rgb; float dist = length(VERTEX);
	// barbas procedurais: nitidez que a textura não tem, só de muito perto
	float fase = (UV2.y * 2.0 - abs(UV2.x) * 1.15) * 46.0; float w = fwidth(fase); float perto = 1.0 - smoothstep(0.25, 0.9, w); float barba = sin(fase * 6.2831) * perto;
	float bb = sin((UV2.x * 60.0 + UV2.y * 30.0) * 6.2831) * (1.0 - smoothstep(0.1, 0.45, fwidth(UV2.x * 60.0 + UV2.y * 30.0)));
	float ao = COLOR.a * mix(0.30, 1.0, smoothstep(0.0, 0.75, v_t)); 
	vec3 c = a.rgb * COLOR.rgb * matiz * (1.0 + barba * 0.14 + bb * 0.05) * mix(0.55, 1.0, n.b * 1.3) * mix(0.35, 1.0, ao);
	ALBEDO = c * 1.35; ROUGHNESS = 0.82 - 0.14 * smoothstep(5.0, 6.0, v_l); SPECULAR = 0.28; AO = ao; AO_LIGHT_AFFECT = 0.4;
	NORMAL_MAP = vec3(n.rg + vec2(0.0, barba * 0.05), 1.0); NORMAL_MAP_DEPTH = 1.15;
	BACKLIGHT = c * vec3(0.30, 0.25, 0.18) * smoothstep(4.0, 6.0, v_l); RIM = 0.38; RIM_TINT = 0.55;
	float pulso = 0.8 + 0.2 * sin(tempo * 5.0); float veia = smoothstep(0.75, 0.1, abs(UV2.x)) * (1.0 - v_t * 0.75);
	EMISSION = vec3(1.0, 0.44, 0.09) * papo * v_papo * v_papo * pulso * (0.13 + 2.4 * veia * (0.25 + a.r)) * brilho;
	float px = clamp((a.a - 0.42) / max(fwidth(a.a), 0.02) + 0.5, 0.0, 1.0); float al = mix(a.a, px, 0.7);
	if (some > 0.0) { float h = fract(sin(dot(floor(UV * 420.0), vec2(12.9898, 78.233)) + v_rnd * 9.0) * 43758.5); al *= step(some, h * 0.98 + 0.01); }
	ALPHA = al; ALPHA_SCISSOR_THRESHOLD = 0.35; ALPHA_ANTIALIASING_EDGE = 0.3; ALPHA_TEXTURE_COORDINATE = UV * vec2(textureSize(cor, 0));
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
