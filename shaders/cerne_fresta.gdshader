shader_type spatial;
// Seteira: a rachadura no lenho por onde a lua entra. Uma amêndoa de luz macia, sem contorno: a claridade se espalha pela fibra em volta.
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, depth_draw_never, fog_disabled;
float potz(float a, float b) { return b == 2.0 ? a * a : pow(max(a, 0.0), b); } // potência que nunca vira NaN (base negativa estoura em algumas placas)
uniform sampler2D ruido_tex : filter_linear_mipmap, repeat_enable; uniform vec3 luz_cor : source_color = vec3(0.72, 0.87, 1.0); uniform float forca = 1.0; uniform float apaga = 0.004; varying float d; varying float sem;
void vertex() { sem = fract(MODEL_MATRIX[3].x * 0.137); d = distance((MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz, CAMERA_POSITION_WORLD); }
void fragment() {
	float y = UV.y * 2.0 - 1.0; float x = UV.x * 2.0 - 1.0; float on = 0.10 * sin(y * 2.3 + sem * 6.3) + 0.045 * sin(y * 5.1 + sem * 11.0); float corpo = potz(max(1.0 - y * y, 0.0), 1.25); float w = 0.035 + 0.20 * corpo * (0.80 + 0.20 * sin(y * 3.7 + sem * 9.0)); float e = abs(x - on) / w;
	float nuc = exp(-e * e * 1.6) * corpo; float halo = exp(-e * 0.62) * corpo * 0.22 * smoothstep(1.0, 0.55, abs(x)); float fibra = 0.80 + 0.35 * texture(ruido_tex, vec2(UV.x * 1.6 + sem, UV.y * 0.10)).b;
	ALBEDO = luz_cor * forca * (nuc * 1.55 * fibra + halo) * exp(-d * apaga); ALPHA = 1.0;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(60.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
