class_name PlayerEnterTarget
extends Node3D

enum Direction {
	UP,
	DOWN,
	RIGHT,
	LEFT
}

@export var exit_direction: Direction

func get_opposite_direction(dir: Direction) -> Direction:
	if dir == Direction.UP:
		return Direction.DOWN
	if dir == Direction.DOWN:
		return Direction.UP
	if dir == Direction.RIGHT:
		return Direction.LEFT
	if dir == Direction.LEFT:
		return Direction.RIGHT
	return Direction.UP
