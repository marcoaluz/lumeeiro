shader_type spatial;
render_mode cull_disabled, specular_schlick_ggx;
uniform bool cena = false; uniform float branco = 0.0; uniform vec3 raiz : source_color = vec3(0.06, 0.035, 0.02); uniform vec3 ponta : source_color = vec3(0.50, 0.37, 0.20); uniform float luz = 1.0; uniform float banho = 0.03;
varying float v_h;
void vertex() { v_h = UV.x; vec4 p = MODELVIEW_MATRIX * vec4(VERTEX, 1.0); float px = -p.z * 0.00042; VERTEX += NORMAL * max(0.0, px - 0.0010) * (1.0 - UV.x) ; VERTEX += vec3(sin(TIME * 7.0 + UV.y * 30.0), cos(TIME * 6.0 + UV.y * 50.0), 0.0) * 0.0016 * UV.x * UV.x; }
bool colado(vec3 v, vec2 px) { return fract(52.9829189 * fract(dot(px, vec2(0.06711056, 0.00583715)))) < smoothstep(1.7, 0.7, length(v)); } // rente à câmera some em pontilhado: nunca tapa a tela
void fragment() {
	if (!cena && !IN_SHADOW_PASS && colado(VERTEX, FRAGCOORD.xy)) discard;  vec3 c = mix(raiz, ponta, v_h) * (0.7 + 0.6 * UV.y); ALBEDO = c; ROUGHNESS = 0.55; SPECULAR = 0.4; AO = mix(COLOR.g, 1.0, v_h * 0.7); BACKLIGHT = c * 0.8; RIM = 0.5; RIM_TINT = 0.6; EMISSION = c * vec3(0.10, 0.17, 0.19) * v_h * 0.35 + ponta * vec3(1.0, 0.36, 0.05) * luz * banho;
	EMISSION = mix(EMISSION, vec3(3.3, 2.9, 2.25), smoothstep(0.45, 1.0, branco));
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
