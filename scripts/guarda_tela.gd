class_name GuardaTela
extends CompositorEffect
## Limpa pixels inválidos da cena antes do brilho e do desfoque (ver shaders/guarda.glsl). Custa uma passada simples por quadro.
static var contar := false; static var ruins := 0; static var estouros := 0; static var negativos := 0; static var onde := Vector2i.ZERO  # só para os testes
var _rd: RenderingDevice; var _sh: RID; var _pipe: RID; var _buf: RID
func _init() -> void:
	effect_callback_type = CompositorEffect.EFFECT_CALLBACK_TYPE_POST_TRANSPARENT; access_resolved_color = true; RenderingServer.call_on_render_thread(_prepara)
func _prepara() -> void:
	_rd = RenderingServer.get_rendering_device(); if _rd == null: return
	var f: RDShaderFile = load("res://shaders/guarda.glsl"); _sh = _rd.shader_create_from_spirv(f.get_spirv()); _pipe = _rd.compute_pipeline_create(_sh); var z := PackedByteArray(); z.resize(32); _buf = _rd.storage_buffer_create(32, z)
func _notification(q: int) -> void:
	if q == NOTIFICATION_PREDELETE and _rd != null:
		if _buf.is_valid(): _rd.free_rid(_buf)
		if _sh.is_valid(): _rd.free_rid(_sh)
func _render_callback(_tipo: int, dados: RenderData) -> void:
	if _rd == null or not _pipe.is_valid(): return
	var b := dados.get_render_scene_buffers() as RenderSceneBuffersRD; if b == null: return
	var t := b.get_internal_size(); if t.x == 0 or t.y == 0: return
	var pc := PackedInt32Array([t.x, t.y]).to_byte_array(); pc.append_array(PackedFloat32Array([120.0, 1.0 if contar else 0.0]).to_byte_array())
	for v in b.get_view_count():
		var u := RDUniform.new(); u.uniform_type = RenderingDevice.UNIFORM_TYPE_IMAGE; u.binding = 0; u.add_id(b.get_color_layer(v)); var s := RDUniform.new(); s.uniform_type = RenderingDevice.UNIFORM_TYPE_STORAGE_BUFFER; s.binding = 1; s.add_id(_buf)
		var c := UniformSetCacheRD.get_cache(_sh, 0, [u, s]); var l := _rd.compute_list_begin(); _rd.compute_list_bind_compute_pipeline(l, _pipe); _rd.compute_list_bind_uniform_set(l, c, 0); _rd.compute_list_set_push_constant(l, pc, pc.size()); _rd.compute_list_dispatch(l, ceili(t.x / 8.0), ceili(t.y / 8.0), 1); _rd.compute_list_end()
	if contar: var d := _rd.buffer_get_data(_buf).to_int32_array(); ruins = d[0]; onde = Vector2i(d[1], d[2]); estouros = d[3]; negativos = d[4]
