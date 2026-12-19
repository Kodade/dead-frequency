extends SceneTree


func _initialize() -> void:
	var icon := ProjectSettings.get_setting("application/config/icon", "") as String
	if icon.is_empty() or not ResourceLoader.exists(icon, "Texture2D"):
		push_error("Missing application icon")
		quit(1)
		return
	var scene := load("res://scenes/main.tscn") as PackedScene
	var main := scene.instantiate()
	root.add_child(main)
	await process_frame
	var study := main.get_node("Study")
	if not root.get_camera_3d() or study.get_child_count() < 3:
		push_error("Missing geometry or active camera")
		quit(1)
		return
	var probe := Vector3(3, -4, 0)
	if not study.in_range(Vector3.ZERO, probe, 5.0) or study.in_range(Vector3.ZERO, probe, 4.99):
		push_error("Expected sonar range to include depth and the pulse boundary")
		quit(1)
		return
	if study.in_range(Vector3.ZERO, study.WRECK, 4.5):
		push_error("Wreck should start outside the illustrated sweep")
		quit(1)
		return
	quit(0)
