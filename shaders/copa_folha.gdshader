shader_type spatial;
render_mode cull_disabled, alpha_to_coverage;
#ifndef LUME_NRM
#define LUME_NRM
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
#endif
// Folhas grandes e lustrosas da Copa: cera que pega a lua, contraluz que acende por trás, rajadas que passam. COR r = balanço, g = acaso, b = oclusão, a = 1 no cabo; UV2.y = espécie.
#include "res://shaders/mata_comum.gdshaderinc"
uniform sampler2D folhas_c : source_color, repeat_disable, filter_linear_mipmap_anisotropic;
uniform sampler2D folhas_r : repeat_disable, filter_linear_mipmap_anisotropic;
uniform float some = 150.0; uniform float mole = 1.0;
uniform vec3 mae_pos = vec3(0.0); uniform float mae = 0.0; uniform float mae_r = 0.0;
varying vec3 wp; varying float acaso; varying vec3 base;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz; base = o; if (some < 9000.0) VERTEX *= smoothstep(some, some * 0.78, distance(o, olho)); wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; float e = min(length(MODEL_MATRIX[1].xyz), 9.0); acaso = fract(INSTANCE_CUSTOM.w * 3.7 + COLOR.g); float raj = 0.55 + 0.9 * smoothstep(0.42, 0.75, textureLod(ruido_t, o.xz / 140.0 - vec2(relogio * 0.030, relogio * 0.012), 0.0).r);
	vec3 d = vento(wp, COLOR.r * e * 0.052 * mole * raj); d.y += sin(relogio * 5.3 + acaso * 40.0 + wp.x) * COLOR.r * COLOR.r * e * 0.010 * raj * mole; d += foge(wp, COLOR.r * min(e * 0.28, 1.6)); wp += d; VERTEX += (inverse(MODEL_MATRIX) * vec4(d, 0.0)).xyz;
}
void fragment() {
	if (!IN_SHADOW_PASS && vaza(wp, FRAGCOORD.xy)) discard;
	vec4 t = texture(folhas_c, UV); vec3 r = texture(folhas_r, UV).rgb; float caule = step(0.5, COLOR.a); float lod = textureQueryLod(folhas_c, UV).x; float al = clamp((t.a * (1.0 + max(lod, 0.0) * 0.22) - 0.5) / max(fwidth(t.a), 0.02) + 0.5, 0.0, 1.0); al = mix(al, 1.0, caule); vec4 q = texture(ruido_t, base.xz * 0.013 + acaso * 0.07); vec3 c = mix(t.rgb, vec3(0.10, 0.11, 0.06), caule); c *= mix(vec3(0.60, 0.82, 0.78), vec3(1.08, 1.05, 0.78), q.r) * mix(0.70, 1.18, acaso);
	vec3 N = FRONT_FACING ? NORMAL : -NORMAL; N = mix(relevo(N, VERTEX, UV * vec2(4.0, 1.0), r.xy, FRONT_FACING ? 1.0 : -1.0), N, caule); vec2 a = acorda(wp); float ao = clamp(COLOR.b, 0.0, 1.0) * smoothstep(-4.0, 3.0, wp.y); c = desbota(c, max(a.x, mae)) * mix(0.30, 1.0, ao); if (!FRONT_FACING) c = mix(c, c * vec3(1.25, 1.25, 1.05), 0.6);
	float dm = distance(wp.xz, mae_pos.xz); float ond = exp(-quad((dm - mae_r) / 10.0)) * mae; float veia = (1.0 - r.b) * (1.0 - caule);
	ALBEDO = c; ALPHA = al; ALPHA_SCISSOR_THRESHOLD = 0.4; ALPHA_ANTIALIASING_EDGE = 0.3; ALPHA_TEXTURE_COORDINATE = UV * vec2(textureSize(folhas_c, 0)); NORMAL = N; ROUGHNESS = (FRONT_FACING ? 0.30 : 0.60) + 0.12 * q.g; SPECULAR = FRONT_FACING ? 0.55 : 0.3; BACKLIGHT = c * r.b * vec3(1.15, 1.15, 0.75) * (1.0 - caule) * mix(0.5, 1.0, ao); AO = ao; AO_LIGHT_AFFECT = 0.25;
	EMISSION = vec3(0.22, 0.50, 0.70) * veia * veia * 0.10 * smoothstep(0.35, 0.75, q.g) * a.x * ao + vec3(1.0, 0.62, 0.22) * ((t.g + 0.1) * (a.y * 0.9 + ond * 1.5) + veia * mae * 0.16 * smoothstep(mae_r, mae_r - 30.0, dm)) * ao;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
