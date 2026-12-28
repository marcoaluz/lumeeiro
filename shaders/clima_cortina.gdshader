shader_type spatial;
// Cortina de folhagem na borda do vale, de frente para o sol rasante: abre o amanhecer em feixes longos.
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, ambient_light_disabled;
uniform sampler2D copa_tex : filter_linear_mipmap, repeat_enable;
uniform float corte = 0.34;
uniform float t = 0.0;
varying vec2 uv;
void vertex() { uv = VERTEX.xy; }
void fragment() {
	vec2 q = uv / vec2(150.0, 210.0) + vec2(sin(t * 0.3 + uv.y * 0.04), 0.0) * 0.002;
	float alto = smoothstep(150.0, 60.0, uv.y);
	if (texture(copa_tex, q).r > corte * mix(0.55, 1.0, alto)) discard;
	ALBEDO = vec3(0.0);
}
