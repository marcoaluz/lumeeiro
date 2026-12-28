shader_type spatial;
render_mode cull_disabled;
#ifndef LUME_NRM
#define LUME_NRM
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
#endif
// Perna da lacraia resolvida na placa de vídeo: INSTANCE_CUSTOM.xyz = pé no espaço do quadril, w = brasa. K = (brasa, parte, t, -).
uniform vec3 osso = vec3(1.9, 2.1, 1.1); uniform float tempo = 0.0; uniform float brilho = 1.0; uniform float madeira = 0.0; varying float br; varying float fg; varying float tt;
void vertex() {
	vec3 p = INSTANCE_CUSTOM.xyz; float L = max(length(p), 0.05); vec3 lat = nrm(vec3(p.x, 0.0, p.z) + vec3(1e-4, 0.0, 0.0)); vec3 cima = vec3(0.0, 1.0, 0.0);
	vec3 torn = p + nrm(-lat * 0.30 + cima) * osso.z; float d = clamp(length(torn), 0.1, (osso.x + osso.y) * 0.985); vec3 dir = nrm(torn); float a = clamp((osso.x * osso.x + d * d - osso.y * osso.y) / (2.0 * osso.x * d), -1.0, 1.0); vec3 polo = nrm(cima - dir * dot(cima, dir) + lat * 0.55); vec3 joelho = dir * osso.x * a + polo * osso.x * sqrt(1.0 - a * a); vec3 t2 = dir * d;
	vec3 A, B; if (CUSTOM0.y < 0.5) { A = vec3(0.0); B = joelho; } else if (CUSTOM0.y < 1.5) { A = joelho; B = t2; } else { A = t2; B = p; }
	vec3 e = nrm(B - A); vec3 x = nrm(cross(e, vec3(0.0, 0.0, 1.0) + e.zxy * 0.01)); vec3 y = cross(x, e); float t = CUSTOM0.z; vec3 arq = nrm(cross(cross(e, cima), e) + 1e-4) * sin(t * 3.14159) * 0.07 * length(B - A);
	NORMAL = nrm(x * NORMAL.x + y * NORMAL.y); VERTEX = A + (B - A) * t + arq + x * VERTEX.x + y * VERTEX.y; TANGENT = e; BINORMAL = cross(NORMAL, e); br = CUSTOM0.x; fg = INSTANCE_CUSTOM.w; tt = t;
}
void fragment() { ALBEDO = COLOR.rgb * mix(0.7 + 0.3 * sin(tt * 3.14159), 1.0, madeira); ROUGHNESS = mix(0.28, 0.9, madeira); SPECULAR = mix(0.6, 0.2, madeira); CLEARCOAT = 0.7 * (1.0 - madeira); CLEARCOAT_ROUGHNESS = 0.1; BACKLIGHT = COLOR.rgb * 0.25; EMISSION = vec3(1.0, 0.26, 0.03) * br * br * fg * 0.7 * brilho;
	ALBEDO = clamp(ALBEDO, vec3(0.0), vec3(1.0)); EMISSION = clamp(EMISSION, vec3(0.0), vec3(60.0)); ROUGHNESS = clamp(ROUGHNESS, 0.08, 1.0); BACKLIGHT = clamp(BACKLIGHT, vec3(0.0), vec3(1.0)); // LIMPA: nada inválido, negativo ou estourado sai daqui
}
