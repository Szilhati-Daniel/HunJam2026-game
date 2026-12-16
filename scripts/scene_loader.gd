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

func load_death_scene() -> Node:
	return load("res://scenes/death_screen.tscn").instantiate()

func change(new_scene: Node):
	get_tree().change_scene_to_node(new_scene)
	await get_tree().scene_changed

func load_scene(trigger: ExitTrigger) -> Node:
	var new_scene = load(trigger.to_scene).instantiate()
	return new_scene
	
func change_scene(new_scene: Node, trigger: ExitTrigger):
	var target_pos_name := trigger.target_pos_name
	var black_screen := get_black_screen(get_tree().current_scene)
	await play_exit_animation(get_tree().current_scene, trigger, black_screen)
	
	get_tree().change_scene_to_node(new_scene)
	await get_tree().scene_changed
	
	var target := new_scene.get_node(target_pos_name) as ExitTrigger
	black_screen = get_black_screen(new_scene)
	black_screen.visible = true
	await get_tree().create_timer(0.1).timeout
	await play_enter_animation(new_scene, target, black_screen)
	new_scene.loaded = true
	print(get_tree().current_scene.loaded)

func play_exit_animation(scene: Node, trigger: ExitTrigger, black_screen: ColorRect):
	var black_screen_ap := show_black_screen(black_screen)
	var scene_ap = scene.play_exit(trigger)
	
	if black_screen_ap.is_playing():
		await black_screen_ap.animation_finished
	if scene_ap.is_playing():
		await scene_ap.animation_finished

func play_enter_animation(scene: Node, target: ExitTrigger, black_screen: ColorRect):
	var black_screen_ap := hide_black_screen(black_screen)
	var scene_ap = scene.play_enter(target)
	await black_screen_ap.animation_finished
	await scene_ap.animation_finished

func get_black_screen(scene: Node) -> ColorRect:
	return scene.get_node("CanvasLayer/BlackScreen")

func show_black_screen(black_screen: ColorRect) -> AnimationPlayer:
	black_screen.visible = true
	var animation_player := black_screen.get_node("AnimationPlayer")
	animation_player.play("fade_in")
	return animation_player

func hide_black_screen(black_screen: ColorRect) -> AnimationPlayer:
	var animation_player := black_screen.get_node("AnimationPlayer")
	animation_player.play("fade_out")
	return animation_player
	
