class_name Notificator
extends ProgressBar

@onready var message = %Message
@onready var menu_btn = %MenuBtn
@onready var close_btn = %CloseBtn
@onready var animation_player = %AnimationPlayer

@export var hide_timer :float= 1
var path :String
var text :String

func get_menu():
	return menu_btn.get_popup()

func get_anim_player():
	return animation_player

func get_label():
	return message

func get_menu_btn():
	return menu_btn

func close_request():
	animation_player.speed_scale = 1.3
	animation_player.play("close")

func remove_notifier():
	queue_free()

func copy(text):
	DisplayServer.clipboard_set(text)

func open_file_in_file_manager(Path):
	OS.shell_show_in_file_manager(Path)

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	match anim_name:
		'start':
			close_request()
		'close':
			remove_notifier()
		'popup':
			animation_player.play("start",-1,hide_timer/2)

func _on_close_btn_pressed() -> void:
	close_request()
