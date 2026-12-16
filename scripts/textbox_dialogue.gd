class_name TextBox
extends Control

signal dialogue_finished

@onready var name_label = $Panel/MarginContainer/VBoxContainer/NameLabel
@onready var dialogue_text = $Panel/MarginContainer/VBoxContainer/DialogueText

var talking = false

var dialogue_lines = [
	["", "Not ready"]
]

var current_line = 0

func _ready():
	visible = false

func start_dialogue():
	current_line = 0
	visible = true
	talking = true
	show_line()

func show_line():
	name_label.text = dialogue_lines[current_line][0]
	dialogue_text.text = dialogue_lines[current_line][1]

func advance_dialogue() -> void:
	if not talking:
		return
		
	current_line += 1

	if current_line >= dialogue_lines.size():
		dialogue_finished.emit()
		visible = false
		talking = false
	else:
		show_line()

func change_dialogue_lines(new_lines: Array) -> void:
	dialogue_lines = new_lines
	current_line = 0
