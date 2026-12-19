extends Node3D

const Dive = preload("res://scripts/dive.gd")
var finishes := {}
var wreck_parts: Array[StaticBody3D] = []


func _process(_delta: float) -> void:
	# Cut away only the steel between the camera and the pilot.
	var pilot: Vector3 = $"../Sub".position
	var eye: Vector3 = pilot + $"../Camera3D".basis.z * 15
	for body in wreck_parts:
		var size: Vector3 = body.get_child(0).shape.size
		var bounds := AABB(body.position - size / 2, size).grow(0.15)
		body.visible = bounds.intersects_segment(pilot, eye) == null


func part(parent: Node3D, mesh: PrimitiveMesh, at: Vector3, color: String) -> MeshInstance3D:
	if not finishes.has(color):
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(color)
		material.roughness = 0.64
		if color in ["fff2c4", "ff3126", "75ffaa"]:
			material.emission_enabled = true
			material.emission = Color(color)
		finishes[color] = material
	mesh.material = finishes[color]
	var item := MeshInstance3D.new()
	item.mesh = mesh
	item.position = at
	parent.add_child(item)
	return item


func oval(parent: Node3D, at: Vector3, dimensions: Vector3, color: String) -> void:
	part(parent, SphereMesh.new(), at, color).scale = dimensions


func box(parent: Node3D, at: Vector3, dimensions: Vector3, color: String) -> void:
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	part(parent, mesh, at, color)


func solid(at: Vector3, dimensions: Vector3, color := "") -> void:
	var body := StaticBody3D.new()
	add_child(body)
	body.position = at
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = dimensions
	collider.shape = shape
	body.add_child(collider)
	if color:
		box(body, Vector3.ZERO, dimensions, color)
		if dimensions.y > 1:
			wreck_parts.append(body)


func _ready() -> void:
	var world := WorldEnvironment.new()
	var sea := Environment.new()
	sea.background_mode = Environment.BG_COLOR
	sea.background_color = Color("031014")
	sea.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	sea.ambient_light_color = Color("91bac2")
	sea.ambient_light_energy = 0.65
	sea.fog_enabled = true
	sea.fog_light_color = Color("08282f")
	sea.fog_density = 0.045
	sea.fog_depth_begin = 18
	sea.fog_depth_end = 35
	sea.fog_mode = Environment.FOG_MODE_DEPTH
	world.environment = sea
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-56, -38, 0)
	sun.light_energy = 1.4
	add_child(sun)
	build_sub(get_node("../Sub"))
	build_wreck()
	solid(Vector3(0, -8.5, 0), Vector3(34, 1, 24), "0d292d")
	solid(Vector3(0, 1, 0), Vector3(34, 1, 24))
	for side in [-1, 1]:
		solid(Vector3(side * 15.5, -4, 0), Vector3(1, 10, 24))
		solid(Vector3(0, -4, side * 10.5), Vector3(34, 10, 1))
	var buoy := Dive.BUOY
	oval(self, buoy, Vector3(1.1, 0.28, 1.1), "ff6a25")
	box(self, buoy + Vector3.UP * 0.48, Vector3(0.13, 1, 0.13), "e1ece2")
	oval(self, buoy + Vector3.UP, Vector3.ONE * 0.23, "75ffaa")
	box(self, buoy + Vector3.DOWN * 4, Vector3(0.04, 8, 0.04), "668787")
	var rng := RandomNumberGenerator.new()
	rng.seed = 41
	for i in 230:
		var point := Vector3(rng.randf_range(-16, 16), -8, rng.randf_range(-11, 11))
		oval(self, point, Vector3(rng.randf_range(0.2, 1.6), 0.14, 0.7), "224147")
		point.y = rng.randf_range(-7, 0)
		box(self, point, Vector3.ONE * rng.randf_range(0.012, 0.042), "78aaaa")


func build_wreck() -> void:
	# Open approach from the west. Low near rail keeps the hold visible.
	solid(Vector3(6, -6.6, 0), Vector3(9, 2.8, 6), "234550")
	solid(Vector3(6, -4, -2.8), Vector3(9, 2.4, 0.4), "305461")
	solid(Vector3(8.8, -3.8, 0), Vector3(3.4, 2.8, 5.6), "2e5059")
	for i in 7:
		var x := 1.7 + i * 0.84
		box(self, Vector3(x, -5.18, 0), Vector3(0.07, 0.04, 5.9), "678183")
		solid(Vector3(x, -3.9, -2.5), Vector3(0.17, 2.6, 0.26), "85543b")
		solid(Vector3(x, -4.95, 2.7), Vector3(0.17, 0.5, 0.22), "85543b")
	for i in 5:
		box(self, Vector3(7.08, -3, i - 2), Vector3(0.06, 0.46, 0.69), "08171c")
	solid(Vector3(9, -1.6, -1.3), Vector3(1, 1.6, 1), "734632")
	box(self, Vector3(9, -1, -1.3), Vector3(1.02, 0.26, 1.02), "252e30")


func build_sub(sub: Node3D) -> void:
	oval(sub, Vector3.ZERO, Vector3(2.1, 0.45, 0.91), "ff6a25")
	oval(sub, Vector3(0.68, 0, 0), Vector3(0.76, 0.39, 0.82), "092128")
	oval(sub, Vector3(0.78, 0.16, 0.16), Vector3(0.38, 0.13, 0.4), "286272")
	box(sub, Vector3(-0.24, 0.4, 0), Vector3(0.52, 0.31, 0.44), "c24a12")
	box(sub, Vector3(-0.3, 0.65, 0), Vector3(0.045, 0.33, 0.045), "14252a")
	oval(sub, Vector3(-0.3, 0.84, 0), Vector3.ONE * 0.12, "ff3126")
	var guard := TorusMesh.new()
	guard.outer_radius = 0.38
	guard.inner_radius = 0.29
	part(sub, guard, Vector3(-1.04, 0, 0), "203538").rotation.z = PI / 2
	box(sub, Vector3(-1.05, 0, 0), Vector3(0.11, 0.54, 0.1), "d69956")
	for side in [-1, 1]:
		box(sub, Vector3(0, -0.38, side * 0.3), Vector3(1.55, 0.11, 0.11), "142529")
		var lens := Vector3(0.81, 0, side * 0.35)
		oval(sub, lens, Vector3.ONE * 0.17, "fff2c4")
		var lamp := SpotLight3D.new()
		sub.add_child(lamp)
		lamp.position = lens
		lamp.rotation_degrees = Vector3(-16, -90, 0)
		lamp.light_color = Color("ffedba")
		lamp.light_energy = 5
		lamp.spot_range = 7
		lamp.spot_angle = 26
		beam(lamp)


func beam(lamp: SpotLight3D) -> void:
	# Fade the lamp volume toward its wide end. The spot lights illuminate steel.
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	material.vertex_color_use_as_albedo = true
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	var cone := ImmediateMesh.new()
	cone.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP, material)
	for i in 25:
		var ray := Vector3.RIGHT.rotated(Vector3.BACK, TAU * i / 24)
		cone.surface_set_color(Color(1, 0.86, 0.53, 0.15))
		cone.surface_add_vertex(ray * 0.07)
		cone.surface_set_color(Color(0.4, 0.87, 1, 0))
		cone.surface_add_vertex(Vector3.FORWARD * 4.6 + ray * 1.2)
	cone.surface_end()
	var volume := MeshInstance3D.new()
	volume.mesh = cone
	lamp.add_child(volume)
