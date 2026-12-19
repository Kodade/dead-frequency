extends Node3D

const Sonar = preload("res://scripts/sonar.gd")
const BUOY := Vector3(-6, 0, -1.3)
const LAUNCH := Vector3(-6, 0, 0)
const RECORDER := Vector3(5, -4, 0)
const RESERVE := 120 * Sonar.HZ
enum State { DIVING, PAUSED, ABORTED, EMPTY, SAFE }

@onready var sub: CharacterBody3D = $Sub
@onready var camera: Camera3D = $Camera3D
var sonar := Sonar.new()
var state := State.DIVING
var tick := 0
var recovered := false
var thrust := 0.0
var request_ping := false
var request_recovery := false


func _ready() -> void:
	sub.position = LAUNCH
	camera.position = LAUNCH + Vector3(2, 14, 12)
	get_window().focus_exited.connect(pause)


func pause() -> void:
	if state == State.DIVING:
		state = State.PAUSED
		request_ping = false
		request_recovery = false


func _unhandled_key_input(event: InputEvent) -> void:
	if not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_ESCAPE:
			if state == State.PAUSED:
				state = State.DIVING
			else:
				pause()
		KEY_B:
			if state == State.PAUSED:
				state = State.ABORTED
		KEY_R:
			if state in [State.EMPTY, State.ABORTED, State.SAFE]:
				get_tree().reload_current_scene()
		KEY_SPACE:
			request_ping = state == State.DIVING
		KEY_F:
			request_recovery = can_recover()


func can_recover() -> bool:
	return (state == State.DIVING and not recovered and sonar.sample != null
		and sub.position.distance_to(RECORDER) <= 1.6)


func _physics_process(delta: float) -> void:
	if state != State.DIVING:
		return
	tick += 1
	var turn := int(Input.is_key_pressed(KEY_A)) - int(Input.is_key_pressed(KEY_D))
	var lift := int(Input.is_key_pressed(KEY_Q)) - int(Input.is_key_pressed(KEY_E))
	thrust = int(Input.is_key_pressed(KEY_W)) - int(Input.is_key_pressed(KEY_S))
	sub.rotate_y(turn * 1.65 * delta)
	var target := sub.basis.x * thrust * 3.6 + Vector3.UP * lift * 2.4
	sub.velocity = sub.velocity.move_toward(target, (6.0 if target.is_zero_approx() else 9.0) * delta)
	sub.move_and_slide()
	var follow := sub.position + Vector3(0, 14, 12) + sub.basis.x * 2
	camera.position = camera.position.lerp(follow, 1.0 - exp(-4 * delta))

	if request_ping:
		sonar.ping(sub.position, tick)
	sonar.advance(tick, BUOY if recovered else RECORDER)
	if request_recovery and can_recover():
		recovered = true
		sonar = Sonar.new()
	request_ping = false
	request_recovery = false

	# Crossing the surface on the final usable tick counts.
	if recovered and sub.position.y >= -0.2 and sub.position.distance_to(BUOY) <= 1.8:
		state = State.SAFE
	elif tick >= RESERVE:
		state = State.EMPTY
