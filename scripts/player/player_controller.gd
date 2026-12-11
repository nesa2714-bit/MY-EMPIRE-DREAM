extends CharacterBody3D
class_name PlayerController

@export var walk_speed := 3.8
@export var run_speed := 5.8
@export var acceleration := 18.0
@export var look_sensitivity := 0.004

@onready var pivot: Node3D = $CameraPivot
@onready var camera: Camera3D = $CameraPivot/Camera3D

var move_input := Vector2.ZERO
var camera_drag_index := -1
var last_drag := Vector2.ZERO
var first_person := false
var sprinting := false

func _physics_process(delta: float) -> void:
    var input_dir := move_input
    if input_dir.length() < 0.05:
        input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    var basis := pivot.global_transform.basis
    var forward := -basis.z
    var right := basis.x
    var direction := (right * input_dir.x + forward * -input_dir.y)
    direction.y = 0
    direction = direction.normalized()
    var speed := run_speed if sprinting or Input.is_action_pressed("sprint") else walk_speed
    velocity.x = move_toward(velocity.x, direction.x * speed, acceleration * delta)
    velocity.z = move_toward(velocity.z, direction.z * speed, acceleration * delta)
    if not is_on_floor():
        velocity.y -= 9.8 * delta
    else:
        velocity.y = -0.1
    if direction.length() > 0.1:
        look_at(global_position + direction, Vector3.UP)
    move_and_slide()

func set_move_input(value: Vector2) -> void:
    move_input = value.limit_length(1.0)

func toggle_camera_mode() -> void:
    first_person = not first_person
    pivot.position.y = 1.58 if first_person else 1.42
    camera.position = Vector3(0, 0, 0) if first_person else Vector3(0, 0.2, 4.2)
    camera.rotation = Vector3.ZERO if first_person else Vector3(-0.08, 0, 0)

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed and event.position.x > get_viewport().size.x * 0.48:
            camera_drag_index = event.index
            last_drag = event.position
        elif not event.pressed and event.index == camera_drag_index:
            camera_drag_index = -1
    elif event is InputEventScreenDrag and event.index == camera_drag_index:
        var delta: Vector2 = event.position - last_drag
        last_drag = event.position
        pivot.rotate_y(-delta.x * look_sensitivity)
        pivot.rotation.x = clamp(pivot.rotation.x - delta.y * look_sensitivity, -0.75, 0.45)
