#ifndef LUME_NRM
#define LUME_NRM
vec3 nrm(vec3 v) { float l = length(v); return l > 1e-6 ? v / l : vec3(0.0, 1.0, 0.0); } // normalize() de vetor nulo dá conta inválida e pisca a tela
#endif
// Lumeeiro: película fina, reflexo da mata e relevo miúdo, comuns ao herói e aos bichos
uniform sampler2D pelicula : source_color, filter_linear, repeat_disable;
uniform sampler2D reflexo : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D poros : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D racha_tex : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float reflexo_forca = 1.0;
vec3 mata_em_volta(vec3 d, float rug) { vec2 uv = vec2(atan(d.x, -d.z) * 0.1591549, acos(clamp(d.y, -1.0, 1.0)) * 0.3183099); return textureLod(reflexo, uv, rug * 7.0).rgb * 2.0 * reflexo_forca; }
vec3 cor_pelicula(float c, float t) { vec3 f = texture(pelicula, vec2(clamp(c, 0.01, 0.99), clamp(t, 0.02, 0.92))).rgb; float l = dot(f, vec3(0.3, 0.55, 0.15)); return mix(vec3(l), f, 0.84); }
vec4 tri(sampler2D s, vec3 p, vec3 w) { return texture(s, p.zy) * w.x + texture(s, p.xz) * w.y + texture(s, p.xy) * w.z; }
vec3 pesos(vec3 n) { vec3 w = pow(abs(n), vec3(5.0)); return w / max(w.x + w.y + w.z, 1e-6); }
vec3 relevo(vec3 p, vec3 n, vec3 w, float f, out float cav, out float rug) { vec4 a = texture(poros, p.zy), b = texture(poros, p.xz), c = texture(poros, p.xy); vec2 x = (a.xy - 0.5) * w.x, y = (b.xy - 0.5) * w.y, z = (c.xy - 0.5) * w.z; cav = a.b * w.x + b.b * w.y + c.b * w.z; rug = a.a * w.x + b.a * w.y + c.a * w.z; return nrm(n + 2.0 * f * vec3(y.x + z.x, x.y + z.y, x.x + y.y)); }
// hexágonos: devolve (vetor ao centro, distância à borda)
vec3 hexa(vec2 p) { const vec2 s = vec2(1.0, 1.7320508); vec4 c = floor(vec4(p, p - vec2(0.5, 1.0)) / s.xyxy) + 0.5; vec4 h = vec4(p - c.xy * s, p - (c.zw + 0.5) * s); vec2 q = dot(h.xy, h.xy) < dot(h.zw, h.zw) ? h.xy : h.zw; vec2 a = abs(q); return vec3(q, 0.5 - max(a.x, dot(a, s * 0.5))); }
