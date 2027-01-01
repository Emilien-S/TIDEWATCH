extends CharacterBody3D

@export var walk_speed: float = 5.0
@export var acceleration: float = 18.0
@export var gravity: float = 22.0

var camera_yaw: float = 0.0
var first_person: bool = false
var move_input: Vector2 = Vector2.ZERO
var anim_time: float = 0.0

@onready var pivot: Node3D = $CameraPivot
@onready var body_visual: Node3D = $BodyVisual
@onready var arm: SpringArm3D = $CameraPivot/SpringArm3D

func _ready() -> void:
    pivot.rotation.y = camera_yaw
    _apply_camera_mode()

func _physics_process(delta: float) -> void:
    anim_time += delta
    var keyboard := Vector2.ZERO
    if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
        keyboard.x -= 1.0
    if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
        keyboard.x += 1.0
    if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):
        keyboard.y -= 1.0
    if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):
        keyboard.y += 1.0
    var input_vec := move_input if move_input.length() > 0.05 else keyboard
    if input_vec.length() > 1.0:
        input_vec = input_vec.normalized()
    var direction := Basis(Vector3.UP, camera_yaw) * Vector3(input_vec.x, 0.0, input_vec.y)
    direction.y = 0.0
    var target := direction * walk_speed
    velocity.x = move_toward(velocity.x, target.x, acceleration * delta)
    velocity.z = move_toward(velocity.z, target.z, acceleration * delta)
    if not is_on_floor():
        velocity.y -= gravity * delta
    else:
        velocity.y = 0.0
    move_and_slide()
    var moving := direction.length() > 0.15
    if moving and not first_person:
        body_visual.rotation.y = atan2(direction.x, direction.z)
    _animate_character(moving, delta)

func _animate_character(moving: bool, delta: float) -> void:
    var speed := 9.0 if moving else 2.0
    var amount := 0.62 if moving else 0.05
    var swing := sin(anim_time * speed) * amount
    var arm_l := body_visual.get_node_or_null("ArmLeft")
    var arm_r := body_visual.get_node_or_null("ArmRight")
    var leg_l := body_visual.get_node_or_null("LegLeft")
    var leg_r := body_visual.get_node_or_null("LegRight")
    if arm_l: arm_l.rotation.x = swing
    if arm_r: arm_r.rotation.x = -swing
    if leg_l: leg_l.rotation.x = -swing
    if leg_r: leg_r.rotation.x = swing

func rotate_camera(amount: float) -> void:
    camera_yaw = wrapf(camera_yaw + amount, -TAU, TAU)
    pivot.rotation.y = camera_yaw

func toggle_camera() -> void:
    first_person = not first_person
    _apply_camera_mode()

func _apply_camera_mode() -> void:
    body_visual.visible = not first_person
    arm.spring_length = 0.18 if first_person else 5.2
    pivot.position.y = 1.58 if first_person else 1.45

func set_move_axis(axis: Vector2) -> void:
    move_input = axis
