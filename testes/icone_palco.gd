extends Node3D
## Estúdio do ícone: o besouro do jogo, com luz de retrato e fundo limpo. Depois, ferramentas/icone.py corta e faz os tamanhos.
## godot --resolution 1024x1024 res://testes/icone_palco.tscn -- --saida=PASTA --fotos="nome|forma|pose|x,y,z|alvo x,y,z|abertura|tombo[|cor do meio/cor da borda];..."
## forma como no povo_palco: chifre/casca/asa/lanterna/ouro[/estilo]; pose: paira veloz tiro apagado. --quadros=70 --limpo tira a poeira
var a := {}; var fundo: ShaderMaterial; var cam := Camera3D.new(); var clima: Clima
const FUNDO := "shader_type spatial; render_mode unshaded, fog_disabled, shadows_disabled, cull_disabled; uniform vec3 perto : source_color; uniform vec3 longe : source_color; uniform vec2 meio = vec2(0.5, 0.55); void fragment() { float d = clamp(length(SCREEN_UV - meio) * 1.55, 0.0, 1.0); ALBEDO = mix(perto, longe, smoothstep(0.0, 1.0, d)); }"
func _v(s: String) -> Vector3: var p := s.split_floats(","); return Vector3(p[0], p[1], p[2])
func _luz(pos: Vector3, cor: Color, forca: float, alcance := 9.0) -> void: var l := OmniLight3D.new(); l.position = pos; l.light_color = cor; l.light_energy = forca; l.omni_range = alcance; l.light_size = 0.25; add_child(l)
func _ready() -> void:
	for s in OS.get_cmdline_user_args(): if s.begins_with("--"): a[s.get_slice("=", 0)] = s.substr(s.find("=") + 1) if "=" in s else "1"
	cam.far = 700; cam.near = 0.03; add_child(cam); cam.make_current(); clima = Clima.new(); add_child(clima); clima.montar(cam); clima.qualidade(2)
	var q := MeshInstance3D.new(); var pl := QuadMesh.new(); pl.size = Vector2(60, 60); q.mesh = pl; var sm := ShaderMaterial.new(); sm.shader = Shader.new(); sm.shader.code = FUNDO; sm.set_shader_parameter("perto", Color(String(a.get("--perto", "#1f6a5c")))); sm.set_shader_parameter("longe", Color(String(a.get("--longe", "#04100f")))); q.material_override = sm; fundo = sm; q.position = Vector3(0, 0, -14); cam.add_child(q)
	_luz(Vector3(2.4, 1.6, -3.0), Color("#ffe6c4"), float(a.get("--frente", "2.2"))); _luz(Vector3(-2.2, 1.9, 1.2), Color("#62e6d0"), float(a.get("--contra", "5"))); _luz(Vector3(1.6, -0.9, 0.9), Color("#ffae4a"), float(a.get("--quente", "4")))
	for f: String in String(a.get("--fotos", "a|0/0/0/0/0|paira|1.05,0.36,-2.15|0,0.16,-0.45|26|0")).split(";", false): await _foto(f.split("|"))
	get_tree().quit()
func _foto(c: PackedStringArray) -> void:
	var v := c[1].split("/"); var f := {"ja": true}; var n := ["chifre", "casca", "asa", "lanterna", "ouro"]; for i in 5: f[n[i]] = float(v[mini(i, v.size() - 1)])
	if v.size() > 5: f["estilo"] = v[5]; f["mestre"] = 1.0
	if c.size() > 7: fundo.set_shader_parameter("perto", Color(c[7].get_slice("/", 0))); fundo.set_shader_parameter("longe", Color(c[7].get_slice("/", 1)))
	var ap := c[2] == "apagado"; var vz := c[2] == "veloz"; var h := {"pos": Vector3.ZERO, "vel": Vector3(0, 0, -30.0 if vz else 0.0), "vel_local": Vector3(0, 0, -30.0 if vz else 0.0), "mira": Vector3(0, 0, -1), "lume": 1.0, "vida": 1.0, "aceso": not ap, "brilho": 0.0 if ap else 1.0, "investida": 0.0, "atirando": c[2] == "tiro", "nova": 0.0, "rasante": 0.0, "veloz": 1.0 if vz else 0.0, "morto": 0.0, "t": 1.0, "especial": 0.0}
	var m := HeroiModelo.new(); add_child(m); m.montar(); m.forma(f); cam.fov = float(c[5]); cam.look_at_from_position(_v(c[3]), _v(c[4])); cam.rotate_object_local(Vector3.FORWARD, deg_to_rad(float(c[6])))
	if a.has("--limpo"): for q in get_tree().root.find_children("*", "GPUParticles3D", true, false): q.visible = false # sem poeira, para recortar
	var N := int(a.get("--quadros", "70")); RenderingServer.render_loop_enabled = false
	for i in N + 8:
		if i == N: RenderingServer.render_loop_enabled = true
		h.t += 1 / 60.0; m.mostrar(h, 1 / 60.0); clima.mostrar({"h": {"pos": Vector3.ZERO, "vel": Vector3.ZERO, "brilho": 1.0, "t": i / 60.0}, "cam": cam.global_transform, "t": i / 60.0, "ameaca": 0.0, "prog": 0.2}, 1 / 60.0); await get_tree().process_frame
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/%s.png" % [a.get("--saida", "user://"), c[0]]); print("foto ", c[0]); m.queue_free(); await get_tree().process_frame
