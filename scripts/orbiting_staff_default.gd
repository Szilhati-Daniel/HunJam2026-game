extends Area3D

@export var orbit_radius : float = 2.0
@export var orbit_speed : float = 2.0
@export var base_height : float = 1.5
@export var attack_cooldown : float = 0.4
@export var damage : float = 25
@export var homing_radius : float = 2.5    # from player to target's edge
@export var homing_angle : float = 60.0    # degrees to each side of facing
@export var self_boink_angle : float = 45.0 # 45 = a 90 degree window behind
@export var reach : float = 1.0            # pivot to staff head when horizontal
@export var lunge_time : float = 0.08
@export var return_time : float = 0.2
@export var hit_stop : float = 0.05

var angle : float = 0.0
var can_attack : bool = true
var can_damage : bool = false

var target : Node3D
var swing_dir : Vector3
var strike_pos : Vector3
var lunge_weight : float = 0.0
var lunge_tween : Tween

@onready var player : Node3D = get_parent()

func _process(delta: float) -> void:
	angle += orbit_speed * delta
	position = Vector3(cos(angle) * orbit_radius, base_height, sin(angle) * orbit_radius * 0.75)

	if is_instance_valid(target):
		var to_head := reach + get_radius(target) * 0.5
		strike_pos = target.global_position - swing_dir * to_head
		strike_pos.y = global_position.y

	if lunge_weight != 0.0:
		global_position = global_position.lerp(strike_pos, lunge_weight)

func _physics_process(_delta: float) -> void:
	if not can_damage:
		return
	# Polling also catches bodies that were already overlapping
	var bodies := get_overlapping_bodies()
	if is_instance_valid(target) and target in bodies:
		hit(target)
		return
	for body in bodies:
		if body != player and body.has_method("damaged_by_player"):
			hit(body)
			return

func boink(direction : Vector3) -> void:
	direction.y = 0.0
	if not can_attack or direction == Vector3.ZERO:
		return
	can_attack = false
	swing_dir = direction.normalized()

	target = player if is_behind_player() else get_homing_node(direction)
	if target != null:
		tween_lunge(1.0, lunge_time, Tween.EASE_OUT)

	can_damage = true
	if abs(direction.x) > 0:
		$AnimationPlayer.play("boink-right" if direction.x > 0 else "boink-left")
	else:
		$AnimationPlayer.play("boink-towards" if direction.z > 0 else "boink-away")

	await $AnimationPlayer.animation_finished
	can_damage = false
	target = null
	tween_lunge(0.0, return_time, Tween.EASE_IN_OUT)
	await get_tree().create_timer(attack_cooldown).timeout
	can_attack = true

func is_behind_player() -> bool:
	var offset := global_position - player.global_position
	offset.y = 0.0
	return offset.normalized().dot(-swing_dir) >= cos(deg_to_rad(self_boink_angle))

func get_homing_node(direction: Vector3) -> Node3D:
	var best : Node3D = null
	var best_score := INF
	for node in get_tree().get_nodes_in_group("boinkable"):
		if node == player:
			continue
		if direction.x > 0:
			if node.global_position.x < global_position.x:
				continue
		elif direction.x < 0:
			if node.global_position.x > global_position.x:
				continue
		elif direction.z > 0:
			if node.global_position.z < global_position.z:
				continue
		elif direction.z < 0:
			if node.global_position.z > global_position.z:
				continue
		var offset : Vector3 = node.global_position - player.global_position
		offset.y = 0.0
		var distance := offset.length() - get_radius(node)
		var off_angle := rad_to_deg(swing_dir.angle_to(offset))
		if distance > homing_radius or off_angle > homing_angle:
			continue
		# Prefer targets that are both close and well aimed at
		var score := distance / homing_radius + off_angle / homing_angle
		if score < best_score:
			best_score = score
			best = node
	return best

func get_radius(body : Node3D) -> float:
	for child in body.get_children():
		if child is CollisionShape3D:
			var shape : Shape3D = child.shape
			var size : float = child.global_basis.get_scale().x
			if shape is SphereShape3D or shape is CapsuleShape3D or shape is CylinderShape3D:
				return shape.radius * size
			if shape is BoxShape3D:
				return min(shape.size.x, shape.size.z) * 0.5 * size
	return 0.0

func tween_lunge(to : float, time : float, ease_type : Tween.EaseType) -> void:
	if lunge_tween:
		lunge_tween.kill()
	lunge_tween = create_tween()
	lunge_tween.tween_property(self, "lunge_weight", to, time).set_trans(Tween.TRANS_CUBIC).set_ease(ease_type)

func hit(body : Node3D) -> void:
	can_damage = false
	if body.has_method("damaged_by_player"):
		body.damaged_by_player(damage)
	if body != player and body.has_method("apply_knockback"):
		body.apply_knockback(player.global_position)
	if body.has_method("get_boinked"):
		body.get_boinked()
