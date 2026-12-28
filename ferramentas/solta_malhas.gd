extends SceneTree
## Regrava os .res grandes sem a compressão interna do Godot: abrem mais rápido e o zip final fica menor.
## Uso: godot --headless --path . -s res://ferramentas/solta_malhas.gd
func _init() -> void:
	var antes := 0; var n := 0
	for d: String in ["res://assets/malhas", "res://assets/mata", "res://assets/terras/brejo", "res://assets/terras/campo", "res://assets/terras/gruta", "res://assets/terras/copa"]:
		for f: String in DirAccess.get_files_at(d):
			if not f.ends_with(".res"): continue
			var p := d + "/" + f; var a := FileAccess.open(p, FileAccess.READ); var cab := a.get_buffer(4).get_string_from_ascii(); antes = a.get_length(); a.close()
			if cab != "RSCC": continue
			var r: Resource = load(p); var e := ResourceSaver.save(r, p, 0); a = FileAccess.open(p, FileAccess.READ); print("%s %.1f -> %.1f MB %s" % [p, antes / 1e6, a.get_length() / 1e6, error_string(e)]); n += 1
	print("PRONTO ", n); quit()
