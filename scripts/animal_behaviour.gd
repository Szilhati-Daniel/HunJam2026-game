extends CharacterBody3D

enum Behaviour {
	COWARDLY,
	AGGRESSIVE
}

@export var behaviour : Behaviour = Behaviour.AGGRESSIVE

@export var reaction_distance : float = 6.0
@export var attack_distance : float = 2
@export var movement_speed : float = 4.0
@export var idle_movement_speed : float = 5.0
@export var damage : float = 10.0
@export var attack_cooldown : float = 1.0
@export var health : float = 100.0
@export var idle_min_time : float = 1.0
@export var idle_max_time : float = 3.0
@export var idle_wait_min : float = 1.0
@export var idle_wait_max : float = 4.0
#for when idle center is created:
@export var idle_area_radius : float = 5.0

@export var can_move: bool = true
var facing: String

var idle_timer : float = 0.0
var is_idle_waiting : bool = true
var idle_center_point : Vector3
var has_idle_point : bool = false

var idle_direction : Vector3 = Vector3.ZERO
var last_direction = Vector3(0,0,0) # so its facing down when it spawns

var player : Node3D
var can_attack : bool = true

@onready var face_towards: Sprite3D = $Sprites/Facing_Towards
@onready var face_away: Sprite3D = $Sprites/Facing_Away
@onready var face_left: Sprite3D = $Sprites/Facing_Left
@onready var face_right: Sprite3D = $Sprites/Facing_Right

@onready var attack_sound: AudioStreamPlayer3D = $Sounds/Attack

@export var knockback_strength : float = 12.0
@export var knockback_duration : float = 0.15
var knockback : Vector3 = Vector3.ZERO
var knockback_timer : float = 0.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$AnimationPlayer.play("init")
	
	find_player()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	if knockback_timer > 0.0:
		knockback_timer -= delta
		velocity = knockback
		move_and_slide()
		return
	
	var distance = self.global_position.distance_to(
		player.global_position
	)
	
	if distance < attack_distance - 0.1:
		behaviour = Behaviour.COWARDLY
	elif distance > attack_distance + 0.1:
		behaviour = Behaviour.AGGRESSIVE
	
	if distance > reaction_distance:
		if ! has_idle_point:
			idle_center_point = Vector3(
				randf_range(self.global_position.x-idle_area_radius, self.global_position.x+idle_area_radius),
				0,
				randf_range(self.global_position.z-idle_area_radius, self.global_position.z+idle_area_radius)
			)
			has_idle_point = true
		idle_movement(delta)
		velocity = velocity.normalized() * idle_movement_speed

	else:
		has_idle_point = false
		match behaviour:
			Behaviour.COWARDLY:
				cowardly()
			Behaviour.AGGRESSIVE:
				aggressive(distance)
		velocity = velocity.normalized() * movement_speed
	
	if can_move:
		change_sprite(velocity)
		move_and_slide()

func apply_knockback(from_position : Vector3) -> void:
	var direction := global_position - from_position
	direction.y = 0.0
	knockback = direction.normalized() * knockback_strength
	knockback_timer = knockback_duration

func find_player() -> void:
	var main = get_tree().current_scene
	player = main.get_node_or_null("Player") as Node3D
	
func aggressive(distance : float) -> void:
	if distance <= attack_distance:
		stop_movement()
		attack_player()
	else:
		move_towards_player()

func change_sprite(direction : Vector3) -> void:
	if direction != Vector3.ZERO:
		last_direction = direction
		
	face_towards.visible = false
	face_away.visible = false
	face_left.visible = false
	face_right.visible = false
	
	var movement_angle = Vector2(last_direction.x, last_direction.z).angle()
	var movement_angle_degrees = rad_to_deg(movement_angle)
	
	if movement_angle_degrees >= -45 && movement_angle_degrees < 45:
		face_right.visible = true
		facing = "right"

	elif movement_angle_degrees >= 45 && movement_angle_degrees < 135:
		face_towards.visible = true
		facing = "down"
	elif movement_angle_degrees >= 135 || movement_angle_degrees < -135:
		face_left.visible = true
		facing = "left"
	else:
		face_away.visible = true
		facing = "up"

func cowardly() -> void:
	var direction = (
		self.global_position - player.global_position
	)
	
	self.velocity.x = direction.x
	self.velocity.z = direction.z

func move_towards_player() -> void:
	var direction = (
		player.global_position - self.global_position
	)
	
	self.velocity.x = direction.x
	self.velocity.z = direction.z

func stop_movement() -> void:
	self.velocity.x = 0.0
	self.velocity.z = 0.0

func my_atan(from : Vector3, to : Vector3) -> float:
	if from.x == to.x:
		return PI if from.z<to.z else -PI
	elif from.z == to.z:
		return PI if from.x<to.x else -PI
	else:
		return atan2(to.z - from.z, to.x - from.x)
		
func idle_movement(delta : float) -> void:
	idle_timer -= delta
	if idle_timer <= 0:
		if is_idle_waiting:
			var angle = my_atan(self.global_position, idle_center_point)
			var random_angle = randf_range(angle-PI/4, angle+PI/4)
			idle_direction = Vector3(
			cos(random_angle),
			0,
			sin(random_angle)
			)
			is_idle_waiting = false
			idle_timer = randf_range(idle_min_time, idle_max_time)
		else:
			idle_direction = Vector3.ZERO
			is_idle_waiting = true
			idle_timer = randf_range(idle_wait_min, idle_wait_max)

	self.velocity.x = idle_direction.x * idle_movement_speed
	self.velocity.z = idle_direction.z * idle_movement_speed
	
func attack_player() -> void:
	if not can_attack:
		return
	play_hit_animation()
	attack_sound.play()
	can_attack = false
	player.take_damage(damage)
	await get_tree().create_timer(attack_cooldown).timeout
	can_attack = true
	
func play_hit_animation():
	if !can_move:
		return
	
	var player_pos: Vector3 = player.get_global_position()
	
	#$AnimationPlayer.play("RESET")
	reset_animation()
	if facing == "down" or facing == "up":
		if player_pos.x < global_position.x:
			$AnimationPlayer.play("hit_" + facing + "_left")
		else:
			$AnimationPlayer.play("hit_" + facing + "_right")
	else:
		if player_pos.z < global_position.z:
			$AnimationPlayer.play("hit_" + facing + "_up")
		else:
			$AnimationPlayer.play("hit_" + facing + "_down")

func damaged_by_player(damage : float) -> void:
	health -= damage
	print("Bunny damaged, health: ",health)
	if health > 0:
		return
	else:
		death()
		
func get_boinked():
	reset_animation()
	$AnimationPlayer.play("boink")

func death() -> void:
	#TODO: idk exactly but something needs to be done
	queue_free()
	return

func reset_animation():
	$AnimationPlayer.play("RESET")
	await $AnimationPlayer.animation_finished
