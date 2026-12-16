class_name ExitTrigger
extends Node3D

enum Direction {
	UP,
	DOWN,
	RIGHT,
	LEFT
}

@export var target_pos_name: String
@export_file("*.tscn") var to_scene: String
@export var exit_direction: Direction

func get_enter_plus_vector() -> Vector3:
	var dir := get_opposite_direction()
	var offset = 1.51
	
	if dir == Direction.UP:
		return Vector3(0, 0, -offset)
	if dir == Direction.DOWN:
		return Vector3(0, 0, offset)
	if dir == Direction.RIGHT:
		return Vector3(offset, 0, 0)
	if dir == Direction.LEFT:
		return Vector3(-offset, 0, 0)
	return Vector3(0, 0, 0)

func get_opposite_direction() -> Direction:
	var dir := exit_direction
	if dir == Direction.UP:
		return Direction.DOWN
	if dir == Direction.DOWN:
		return Direction.UP
	if dir == Direction.RIGHT:
		return Direction.LEFT
	if dir == Direction.LEFT:
		return Direction.RIGHT
	return Direction.UP
