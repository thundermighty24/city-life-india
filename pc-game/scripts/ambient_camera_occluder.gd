extends AnimatableBody3D
class_name AmbientCameraOccluder

@export var bounds_size := Vector3(1.0, 1.0, 1.0)
@export var center_height := 0.5


func _ready() -> void:
	# Layer 4 is reserved for the player capsule and SpringArm camera collision.
	# This proxy never pushes other traffic actors or changes their handling.
	collision_layer = 8
	collision_mask = 0
	sync_to_physics = true
	add_to_group("ambient_vehicle_camera_occluders")
	var shape := CollisionShape3D.new()
	shape.name = "CameraOccluderShape"
	var box := BoxShape3D.new()
	box.size = bounds_size
	shape.shape = box
	shape.position.y = center_height
	add_child(shape)
