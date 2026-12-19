extends Control

const Dive = preload("res://scripts/dive.gd")
const GREEN := Color("75ffaa")
const ORANGE := Color("ff6a25")
const AMBER := Color("ffcb65")
const WHITE := Color("e1ece2")
const GLASS := Color("92b7b6")
const INK := Color("031014eb")
const CENTER := Vector2(141, 579)
@onready var dive: Dive = $"../.."


func _process(_delta: float) -> void:
	queue_redraw()


func label(at: Vector2, value: String, pixels := 16, color := WHITE, align := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	var font := ThemeDB.fallback_font
	var width := font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, pixels).x
	at.x -= width * align / 2.0
	draw_string_outline(font, at, value, HORIZONTAL_ALIGNMENT_LEFT, -1, pixels, 5, INK)
	draw_string(font, at, value, HORIZONTAL_ALIGNMENT_LEFT, -1, pixels, color)


func diamond(at: Vector2, radius: float, stale: bool) -> void:
	var points := PackedVector2Array()
	for direction in [Vector2.UP, Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT, Vector2.UP]:
		points.append(at + direction * radius)
	if stale:
		for i in 4:
			draw_line(points[i], points[i].lerp(points[i + 1], 0.68), AMBER, 3, true)
	else:
		draw_colored_polygon(points, GREEN)


func flat(v: Vector3) -> Vector2:
	return Vector2(v.x, v.z)


func scope(point: Vector3) -> Vector2:
	return CENTER + (flat(point - dive.sub.position) * 11).limit_length(91)


func draw_scope() -> void:
	var sonar := dive.sonar
	draw_circle(CENTER, 103, INK)
	for radius in [44, 88, 102]:
		draw_arc(CENTER, radius, 0, TAU, 96, Color("356766"), 1.5, true)
	for i in 48:
		var axis := Vector2.RIGHT.rotated(i * TAU / 48)
		draw_line(CENTER + axis * 99, CENTER + axis * (89 if i % 4 == 0 else 95), GLASS)
	var forward := flat(dive.sub.basis.x)
	draw_line(CENTER, CENTER + forward * 19, ORANGE, 4, true)
	draw_circle(CENTER, 4, ORANGE)
	var status := "Listening"
	var reading := "—.— m"
	var age := "8 m sweep"
	var color := GLASS
	if sonar.travelling:
		var center := scope(sonar.origin)
		var radius := sonar.radius * 11
		for i in 96:
			var point := center + Vector2.RIGHT.rotated(TAU * i / 96) * radius
			if point.distance_to(CENTER) < 99:
				draw_line(point, center + Vector2.RIGHT.rotated(TAU * (i + 1) / 96) * radius, GREEN, 2, true)
		status = "Ping out"
	if sonar.sample:
		var sample := sonar.sample
		var stale := sonar.stale(dive.tick)
		color = AMBER if stale else GREEN
		status = "Stale return" if stale else "Fresh return"
		reading = "%.1f m" % sample.distance
		age = "Age %.1f s   ·   Depth %.1f m" % [(dive.tick - sample.tick) / 60.0, absf(sample.point.y)]
		diamond(scope(sample.point), 8, stale)
		var screen := dive.camera.unproject_position(sample.point)
		diamond(screen, 12, stale)

	label(Vector2(266, 570), status, 18, color)
	label(Vector2(266, 615), reading, 36)
	label(Vector2(266, 646), age, 16, GLASS)


func _draw() -> void:
	if not dive.sub:
		return
	var sub := dive.sub
	var seconds := ceili((dive.RESERVE - dive.tick) / 60.0)
	var destination := dive.BUOY if dive.recovered else Vector3(4, -4, 0)
	var offset := destination - sub.position
	var bearing := flat(offset)
	var guide := "Buoy" if dive.recovered else "Wreck"
	var tip := "W/S  Thrust     A/D  Turn     E  Dive     Q  Rise"
	if dive.recovered and bearing.length() < 1.7:
		tip = "Q  ·  Rise to the surface"
	elif not dive.recovered and bearing.length() < 5:
		tip = "Space  ·  Locate the recorder"
		if dive.sonar.sample:
			tip = "F  ·  Recover the recorder" if dive.can_recover() else "Approach the diamond at 4 m depth"
	for i in 3:
		draw_rect(Rect2(38 + 8 * i, 39, 4, 16), ORANGE)
	label(Vector2(72, 54), "DIVE 01    /    BLIND WATER", 16, GLASS)
	label(Vector2(38, 96), "Return to buoy" if dive.recovered else "Recover the recorder", 30)
	label(Vector2(38, 128), tip)
	label(Vector2(1230, 54), "DEPTH    Q ↑   E ↓", 16, GLASS, 2)
	label(Vector2(1230, 98), "%.1f m" % absf(minf(0, sub.position.y)), 36, WHITE, 2)
	draw_rect(Rect2(1238, 66, 4, 34), ORANGE)
	label(Vector2(1242, 130), "Oxygen   %d s" % seconds, 18, AMBER if seconds <= 20 else WHITE, 2)
	# Surface chart shows only the known approach, never the hidden contact.
	var direction := bearing.normalized()
	var marker := dive.camera.unproject_position(sub.position) + direction * 200
	if bearing.length() > 1.6 and (dive.recovered or not dive.sonar.sample):
		draw_polyline(PackedVector2Array([marker - direction.rotated(0.6) * 14, marker,
			marker - direction.rotated(-0.6) * 14]), WHITE, 3, true)
		label(marker + Vector2(0, 26), "%s  ·  %.1f m across" % [guide, bearing.length()], 16, WHITE, 1)
	draw_scope()
	label(Vector2(1242, 598), "THRUST    %+.0f%%" % (dive.thrust * 100), 18, GLASS, 2)
	label(Vector2(1242, 642), "F  ·  Recover" if dive.can_recover() else "Space  ·  Ping", 24, GREEN, 2)
	label(Vector2(1242, 680), "Esc  ·  Pause", 16, GLASS, 2)
	if dive.state != Dive.State.DIVING:
		draw_rect(Rect2(0, 0, 1280, 720), Color("031014aa"))
		draw_rect(Rect2(360, 270, 560, 180), INK)
		var headings := ["", "Dive paused", "Dive aborted", "Out of oxygen", "Recorder secured"]
		label(Vector2(640, 349), headings[dive.state], 36, WHITE, 1)
		var action := "Esc  Resume      B  Abort" if dive.state == Dive.State.PAUSED else "R  ·  Retry"
		label(Vector2(640, 403), action, 22, GREEN, 1)
