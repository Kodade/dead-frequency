extends Node3D


const WRECK := Vector3(5, -1, -1)
const BUOY := Vector3(-6, 0, 0)


func in_range(origin: Vector3, contact: Vector3, radius: float) -> bool:
	return radius >= 0 and origin.distance_to(contact) <= radius


func block(center: Vector3, size: Vector3, color: Color) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	var finish := StandardMaterial3D.new()
	finish.albedo_color = color
	finish.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mesh.material = finish
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.position = center
	add_child(part)


func _ready() -> void:
	block(BUOY, Vector3(0.35, 1, 0.35), Color("ffd890"))
	block(WRECK, Vector3(3, 0.65, 1.8), Color("487d81"))
	block(WRECK + Vector3.UP * 0.6, Vector3(1, 0.6, 1), Color("619b98"))
	for ring in [1.5, 3.0, 4.5]:
		for i in range(64):
			var angle := TAU * i / 64.0
			var point: Vector3 = Vector3(cos(angle), 0, sin(angle)) * ring
			block(point, Vector3(0.075, 0.05, 0.075), Color("58daa8"))
	block(Vector3.ZERO, Vector3(1.7, 0.42, 0.6), Color("88ffcd"))
	block(Vector3(0, 0.35, 0), Vector3(0.5, 0.3, 0.3), Color("d6fff3"))
