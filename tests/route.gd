extends SceneTree

const Dive = preload("res://scripts/dive.gd")
var dive: Dive
var failed := false


func check(ok: bool, description: String) -> void:
	if not ok:
		failed = true
		push_error(description)


func key(code: Key, down := true) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = down
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func tap(code: Key) -> void:
	key(code)
	key(code, false)


func wait_ticks(count: int) -> void:
	for i in count:
		await physics_frame


func observe(stage: String) -> void:
	print(stage, " ", dive.tick, " ", dive.sub.position, " fps ", Engine.get_frames_per_second())
	if "--capture" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://" + stage + ".png")
		print(OS.get_user_data_dir())


func _initialize() -> void:
	create_timer(30).timeout.connect(func():
		push_error("Route timed out")
		quit(1)
	)
	change_scene_to_file("res://scenes/main.tscn")
	await scene_changed
	dive = current_scene
	await wait_ticks(10)
	await observe("start")
	tap(KEY_SPACE)
	await wait_ticks(100)
	check(dive.sonar.sample == null, "Buoy ping should miss")
	key(KEY_W)
	key(KEY_E)
	await wait_ticks(92)
	key(KEY_E, false)
	await wait_ticks(28)
	tap(KEY_SPACE)
	await wait_ticks(50)
	key(KEY_W, false)
	var coast := dive.sub.position
	await wait_ticks(10)
	check(dive.thrust == 0 and dive.sub.position.x > coast.x, "Silent drift")
	await wait_ticks(40)
	check(dive.sub.velocity.is_zero_approx(), "Drag should stop the sub")
	await observe("fresh")
	check(dive.can_recover(), "Approach should allow recovery")
	root.focus_exited.emit()
	var frozen := dive.tick
	await wait_ticks(12)
	check(dive.state == Dive.State.PAUSED and dive.tick == frozen, "Focus loss should freeze time")
	tap(KEY_ESCAPE)
	await wait_ticks(80)
	await observe("stale")
	check(dive.sonar.stale(dive.tick), "Stale marker")
	await wait_ticks(130)
	tap(KEY_F)
	await wait_ticks(2)
	check(not dive.recovered and dive.sonar.sample == null, "Expired return cannot recover")
	tap(KEY_SPACE)
	await wait_ticks(25)
	tap(KEY_F)
	await wait_ticks(2)
	check(dive.recovered and dive.sonar.sample == null, "Recovery clears return")
	key(KEY_S)
	key(KEY_Q)
	await wait_ticks(115)
	key(KEY_Q, false)
	await wait_ticks(55)
	key(KEY_S, false)
	await wait_ticks(40)
	await observe("safe")
	check(dive.state == Dive.State.SAFE, "Surface with recorder")
	tap(KEY_R)
	await process_frame
	await process_frame
	dive = current_scene
	check(dive != null and not dive.recovered and dive.tick < 100, "Retry resets dive")
	tap(KEY_ESCAPE)
	tap(KEY_B)
	check(dive.state == Dive.State.ABORTED, "Abort from pause")
	tap(KEY_R)
	await process_frame
	await process_frame
	dive = current_scene
	key(KEY_D)
	await wait_ticks(4)
	key(KEY_D, false)
	check(dive.sub.rotation.y < 0, "Yaw changes heading")
	dive.sub.rotation.y = 0
	dive.sub.position = Vector3(4, -4, 0)
	key(KEY_W)
	await wait_ticks(90)
	key(KEY_W, false)
	check(dive.sub.position.x > 5.8 and dive.sub.position.x < 6.1, "Hull stops at bulkhead")
	dive.tick = Dive.RESERVE - 1
	await wait_ticks(2)
	check(dive.state == Dive.State.EMPTY, "No recorder on final tick")
	tap(KEY_R)
	await process_frame
	await process_frame
	dive = current_scene
	dive.recovered = true
	dive.sub.position = Dive.BUOY + Vector3.DOWN
	tap(KEY_SPACE)
	await wait_ticks(16)
	check(dive.sonar.sample != null and dive.sonar.sample.point == Dive.BUOY, "Return ping finds buoy")
	dive.sub.position = Dive.RECORDER
	check(not dive.can_recover(), "Buoy return cannot trigger a second recovery")
	dive.sub.position = Dive.BUOY + Vector3.DOWN * 0.21
	dive.sub.velocity = Vector3.UP
	dive.tick = Dive.RESERVE - 1
	await wait_ticks(2)
	check(dive.state == Dive.State.SAFE, "Final tick extraction")
	quit(int(failed))
