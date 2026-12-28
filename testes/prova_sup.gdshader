shader_type spatial;
render_mode cull_disabled;
uniform vec3 cor : source_color = vec3(0.1); uniform vec3 cor2 : source_color = vec3(0.05, 0.09, 0.02); uniform float musgo = 0.5; uniform float asp = 0.9; uniform float bojo = 0.6; uniform float fino = 0.0; uniform sampler2D n : filter_linear_mipmap, repeat_enable;
varying vec3 w; varying vec3 wn;
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); }
float hh(vec3 p, vec3 b) { vec3 e = vec3(1.0, mix(1.0, 0.22, fino), 1.0); p *= e; return dot(b, vec3(texture(n, p.yz * 0.09).b * 0.6 + texture(n, p.yz * 0.31).r * 0.4, texture(n, p.xz * 0.09).b * 0.6 + texture(n, p.xz * 0.31).r * 0.4, texture(n, p.xy * 0.09).b * 0.6 + texture(n, p.xy * 0.31).r * 0.4)); }
void fragment() { vec3 b = pow(abs(wn), vec3(4.0)); b /= b.x + b.y + b.z; float h = hh(w, b); vec3 g = vec3(hh(w + vec3(0.12, 0, 0), b), hh(w + vec3(0, 0.12, 0), b), hh(w + vec3(0, 0, 0.12), b)) - h; vec3 nn = normalize(wn - g * bojo * 5.0); NORMAL = normalize((VIEW_MATRIX * vec4(nn, 0.0)).xyz); if (!FRONT_FACING) NORMAL = -NORMAL;
	float m = smoothstep(0.35, 0.75, nn.y * 0.5 + h * 0.5 + musgo * 0.4 - 0.2) * step(0.01, musgo); ALBEDO = mix(cor * (0.4 + h), cor2 * (0.5 + h), m); ROUGHNESS = mix(asp, 1.0, m); AO = 0.4 + 0.6 * h; }
