extends StaticBody3D

enum AltarState {
	NORMAL,
	CANDLE,
	ROPE,
	PAINT,
	FACE
}

@export var state: AltarState = AltarState.NORMAL

@onready var animation_player = get_tree().current_scene.get_node("AnimationPlayer")
@onready var text_box: TextBox = get_tree().current_scene.get_node("CanvasLayer/TextBox")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	update_sprite()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	update_sprite()

func change_altar_state(new_state: AltarState):
	if state == new_state:
		return
	state = new_state
	update_sprite()
	
func update_sprite():
	$Sprites/normal.visible = false
	$Sprites/candle.visible = false
	$Sprites/rope.visible = false
	$Sprites/paint.visible = false
	$Sprites/face.visible = false
	
	match state:
		AltarState.NORMAL:
			$Sprites/normal.visible = true
		AltarState.CANDLE:
			$Sprites/candle.visible = true
		AltarState.ROPE:
			$Sprites/rope.visible = true
		AltarState.PAINT:
			$Sprites/paint.visible = true
		AltarState.FACE:
			$Sprites/face.visible = true

func interact():
	if FlagManager.has_candle and FlagManager.has_paint and FlagManager.has_rope:
		$Interactable.hide_prompt()
		$Interactable.disable()
		animation_player.play("end_cutscene")
	elif text_box.talking:
		text_box.advance_dialogue()
	else:
		var dialogue := get_dialogue()
		text_box.change_dialogue_lines(dialogue)
		text_box.start_dialogue()
		
	
func get_dialogue() -> Array[Array]:
	if not FlagManager.has_candle:
		return get_before_candle_dialogue()
	elif not FlagManager.has_rope:
		return get_before_rope_dialogue()
	else:
		return [["", "You are still not ready."]]
	return [["debug", "This is a bug"]]

func get_before_candle_dialogue() -> Array[Array]:
	if not FlagManager.altar_talk_flags["welcome"]:
		FlagManager.altar_talk_flags["welcome"] = true
		return [
			["", "Welcome child. This little forest has long seen a traveller."],
			["", "We are preparing a bright festival for the creatures around. Would you care to help?"],
			["", "The night needs some lit candles to be around. They are around the abandoned ranch to the left."],
			["", "In your shoes I would watch my step. The place can get dangerous to the unsuspecting."]
		]
	elif FlagManager.entered_level1 and not FlagManager.altar_talk_flags["after_level1"]:
		FlagManager.altar_talk_flags["after_level1"] = true
		return [
			["", "The bunnies give you a hard time? Make an attempt at bonking them with your staff."],
			["", "Be careful though, you can hit yourself."]
		]
	return [
		["", "Hurry up, before dusk, you must acquire all."],
		["", "Preparation takes time."]
	]

func get_before_rope_dialogue() -> Array[Array]:
	if not FlagManager.altar_talk_flags["after_candle"]:
		FlagManager.altar_talk_flags["after_candle"] = true
		return [
			["", "Most don't make it this far. Rest before going south."],
			["", "The tunnels provide little visibility. Prepare for the challenge!"]
		]
	return [
		["", "Hurry up, before dusk, you must acquire all."],
		["", "Preparation takes time."]
	]
