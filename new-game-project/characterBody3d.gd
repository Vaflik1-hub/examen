extends CharacterBody3D

const WALK_SPEED = 5.0
const RUN_SPEED = 10.0
const JUMP_VELOCITY = 7.0
const MOUSE_SENSITIVITY = 0.003

@onready var camera_pivot = $camerapivot
@onready var camera = $camerapivot/Camera3D

var camera_x_rotation = 0.0

func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _input(event):
	if event is InputEventMouseMotion:
		camera_pivot.rotate_y(-event.relative.x * MOUSE_SENSITIVITY)
		camera_x_rotation += event.relative.y * MOUSE_SENSITIVITY
		camera_x_rotation = clamp(camera_x_rotation, -0.5, 0.5)
		camera_pivot.rotation.x = camera_x_rotation
	
	if event.is_action_pressed("ui_cancel"):
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	
	if event is InputEventMouseButton and event.pressed:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _physics_process(delta):
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	
	var speed = WALK_SPEED
	if Input.is_action_pressed("shift"):
		speed = RUN_SPEED
	
	var input_dir := Vector2.ZERO
	input_dir.x = Input.get_axis("right", "left")
	input_dir.y = Input.get_axis("forward", "backward")
	
	var direction = (camera_pivot.transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	direction.y = 0
	
	if direction:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		velocity.z = move_toward(velocity.z, 0, speed)
	
	if Input.is_action_pressed("sit_down"):
		scale.y = 0.5
	else:
		scale.y = 1.0
	
	move_and_slide()
