extends SceneTree

const Sonar = preload("res://scripts/sonar.gd")
var failed := false


func check(ok: bool, description: String) -> void:
	if not ok:
		push_error(description)
		failed = true


func _initialize() -> void:
	var icon := ProjectSettings.get_setting("application/config/icon", "") as String
	check(ResourceLoader.exists(icon, "Texture2D"), "Missing application icon")
	var scene := load("res://scenes/main.tscn") as PackedScene
	var main := scene.instantiate()
	root.add_child(main)
	await process_frame
	check(root.get_camera_3d() != null and main.get_node("Water").get_child_count() > 3,
		"Missing geometry or active camera")

	var sonar := Sonar.new()
	sonar.ping(Vector3.ZERO, 0)
	sonar.advance(0, Vector3.ZERO)
	check(sonar.sample != null and sonar.sample.distance == 0, "Origin included")
	sonar.advance(1, Vector3.RIGHT / 12)
	check(sonar.sample.point == Vector3.ZERO and sonar.sample.tick == 0, "No second hit")

	sonar = Sonar.new()
	var wreck := Vector3(5, -1, -1)
	sonar.ping(Vector3.ZERO, 0)
	for tick in range(63):
		sonar.advance(tick, wreck)
		if tick == 54:
			check(sonar.radius == 4.5 and sonar.sample == null, "Short sweep misses")
	check(sonar.sample == null, "Depth must affect range")
	sonar.advance(63, wreck)
	check(sonar.sample != null and is_equal_approx(sonar.sample.distance, sqrt(27)), "3D contact")
	for tick in range(64, 303):
		sonar.advance(tick, Vector3.RIGHT * 6)
	check(sonar.sample.point == wreck and sonar.sample.tick == 63, "Historical position and time")
	check(not sonar.stale(182) and sonar.stale(183), "Stale two seconds after contact")
	sonar.advance(303, Vector3.ZERO)
	check(sonar.sample == null, "Clear four seconds after contact")

	for distance in [8.0, 8.001]:
		sonar = Sonar.new()
		sonar.ping(Vector3.UP, 100)
		var point := Vector3.UP + Vector3.RIGHT * float(distance)
		sonar.advance(195, point)
		check(sonar.sample == null, "Before far edge")
		sonar.advance(196, point)
		check(not sonar.travelling and (sonar.sample != null) == (distance == 8.0), "Inclusive far edge")
	quit(int(failed))
