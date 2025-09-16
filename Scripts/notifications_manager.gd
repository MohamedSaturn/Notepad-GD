extends Node
class_name NotificationsManager

@onready var notifications_box: VBoxContainer = %NotificationsBox
@export var hide_speed_scale :float = 1

func add_notification(text:String,path:String=''):
	var notification :Notificator = preload("res://Scenes/notificator.tscn").instantiate()
	notifications_box.add_child(notification)
	
	var anim_player :AnimationPlayer = notification.get_anim_player()
	var label : RichTextLabel= notification.get_label()
	var menu_btn :MenuButton = notification.get_menu_btn()
	var popup :PopupMenu = notification.get_menu()
	
	notification.path = path
	label.text = text
	notification.hide_timer = hide_speed_scale
	#anim_player.speed_scale = notification.hide_timer
	anim_player.play('popup')
	notification.value = 100
	
	popup.add_item('Copy')
	if path.is_absolute_path() :
		popup.add_separator()
		popup.add_item('Copy Path')
		popup.add_item('Show Path In File Manager')
	
	popup.focus_entered.connect(func():
		anim_player.speed_scale = 0
		)
	
	popup.focus_exited.connect(func():
		anim_player.speed_scale = notification.hide_timer
		)
	
	popup.id_pressed.connect(func(id):
		anim_player.speed_scale = notification.hide_timer
		match id:
			0:
				notification.copy(text)
			2:
				notification.copy(path)
			3:
				notification.open_file_in_file_manager(path)
		)
