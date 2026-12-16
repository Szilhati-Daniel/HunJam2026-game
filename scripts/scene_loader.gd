extends Node

var target_scenes_altar: Dictionary[String, PackedScene] = {
	"toLevel1": preload("res://scenes/level1.tscn"),
	"toLevel2": preload("res://scenes/level2.tscn"),
	"toLevel3": preload("res://scenes/level3.tscn")
}

var target_scenes_level2: Dictionary[String, PackedScene] = {
	"toAltar": preload("res://scenes/altar_scene.tscn")
}

var target_scenes_level1: Dictionary[String, PackedScene] = {
	"toAltar": preload("res://scenes/altar_scene.tscn")
}

var target_scenes_level3: Dictionary[String, PackedScene] = {
	"toAltar": preload("res://scenes/altar_scene.tscn")
}

var target_scenes_everywhere: Dictionary[String, PackedScene] = {
	"death": preload("res://scenes/death_screen.tscn")
}

var target_dictionaries: Dictionary[String, Dictionary] = {
	"altar_scene": target_scenes_altar,
	"level1": target_scenes_level1,
	"level2": target_scenes_level2,
	"level3": target_scenes_level3,
	"everywhere": target_scenes_everywhere
}

func load_scene(scene_name: String, trigger_name: String) -> Node:
	var target_dict = target_dictionaries.get(scene_name)
	if not target_dict.has(trigger_name):
		return
	var new_scene = target_dict.get(trigger_name).instantiate()
	return new_scene
	
func change_scene(new_scene: Node):
	var black_screen := get_black_screen(get_tree().current_scene)
	await show_black_screen(black_screen)
	
	get_tree().change_scene_to_node(new_scene)
	await get_tree().scene_changed
	
	black_screen = get_black_screen(new_scene)
	black_screen.visible = true
	await get_tree().create_timer(0.1).timeout
	await hide_black_screen(black_screen)


func get_black_screen(scene: Node) -> ColorRect:
	return scene.get_node("CanvasLayer/BlackScreen")

func show_black_screen(black_screen: ColorRect):
	black_screen.visible = true
	var animation_player := black_screen.get_node("AnimationPlayer")
	animation_player.play("fade_in")
	await animation_player.animation_finished

func hide_black_screen(black_screen: ColorRect):
	var animation_player := black_screen.get_node("AnimationPlayer")
	animation_player.play("fade_out")
	await animation_player.animation_finished
	black_screen.visible = false
