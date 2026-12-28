shader_type spatial;
render_mode cull_disabled;
varying float s;
void vertex() { s = INSTANCE_CUSTOM.x; float k = UV.y; VERTEX.z -= pow(1.0 - k, 2.0) * 0.7; }
void fragment() { vec2 p = vec2(UV.x * 2.0 - 1.0, UV.y); float w = pow(sin(clamp(p.y, 0.02, 0.98) * 3.14159), 0.7) * (0.72 + 0.28 * abs(sin(p.y * 40.0))); if (abs(p.x) > w) discard; vec3 c = mix(vec3(0.03, 0.065, 0.018), vec3(0.055, 0.06, 0.02), s); ALBEDO = c; BACKLIGHT = c * vec3(0.9, 1.0, 0.45); ROUGHNESS = 0.5; SPECULAR = 0.4; if (!FRONT_FACING) NORMAL = -NORMAL; }
