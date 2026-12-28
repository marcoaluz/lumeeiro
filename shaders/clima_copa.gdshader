shader_type spatial;
// Copa só de sombra: recorta o luar em feixes. Também leva a sombra do Urutau.
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, ambient_light_disabled;
#include "res://shaders/clima_comum.gdshaderinc"
varying vec3 mundo;
void vertex() { mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	if (copa_posto(mundo.xz, 0.0) > copa_corte_em(mundo.xz) && copa_ave_em(mundo.xz) < 0.5) discard;
	ALBEDO = vec3(0.0);
}
