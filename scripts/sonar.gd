extends RefCounted

const LIMIT := 8.0
const SPEED := 5.0
const HZ := 60

class Sample:
	var point: Vector3
	var distance: float
	var tick: int

	func _init(position: Vector3, metres: float, now: int):
		point = position
		distance = metres
		tick = now

var sample: Sample
var origin: Vector3
var radius := 0.0
var travelling := false
var start_tick: int
var detected := false


func ping(source: Vector3, now: int) -> void:
	if travelling:
		return
	origin = source
	start_tick = now
	radius = 0.0
	travelling = true
	detected = false


func advance(now: int, contact: Vector3) -> void:
	if sample and now - sample.tick >= 4 * HZ:
		sample = null
	if not travelling:
		return
	var previous := radius
	radius = minf(LIMIT, (now - start_tick) * SPEED / HZ)
	var distance := origin.distance_to(contact)
	if not detected and distance >= previous and distance <= radius:
		sample = Sample.new(contact, distance, now)
		detected = true
	travelling = radius < LIMIT


func stale(now: int) -> bool:
	return sample != null and now - sample.tick >= 2 * HZ
