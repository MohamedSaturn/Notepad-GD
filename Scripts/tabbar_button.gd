extends PanelContainer
class_name TabbarAdvBtn
signal tab_pressed(index:int)
signal tab_closed(index:int)
signal tab_right_clicked(index:int)

var tabcontainer : TabContainer
@onready var label: Label = %Label
@onready var tabbar_button_adv: Button = $TabbarButtonAdv
@onready var texture_rect: TextureRect = %TextureRect
@onready var animation_player: AnimationPlayer = $AnimationPlayer
var tab_popup :PopupMenu

func _process(delta: float) -> void:
	var font_color = $TabbarButtonAdv.get_theme_color("font_color")
	label.add_theme_color_override("font_color",font_color)

func get_button():
	return tabbar_button_adv

func get_label():
	return label

func get_tab_label():
	return label

func get_tab_close_btn():
	return %CloseButtonPanel

func get_close_btn():
	return %CloseButtonPanel

func tab_file_saved():
	var bold_font = load('res://Asset/Fonts/Ubuntu-Bold.ttf')
	label.add_theme_font_override('font',bold_font)

func tab_file_unsaved():
	var reg_font = load('res://Asset/Fonts/Ubuntu-Regular.ttf')
	label.add_theme_font_override('font',reg_font)

func tab_file_changed():
	var bold_italic_font = load('res://Asset/Fonts/Ubuntu-BoldItalic.ttf')
	label.add_theme_font_override('font',bold_italic_font)


func _on_tabbar_button_adv_pressed() -> void:
	emit_signal('tab_pressed',get_index())

func _on_tabbar_button_adv_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_MIDDLE and event.pressed :
			emit_signal('tab_closed',get_index())
		if event.button_index == MOUSE_BUTTON_RIGHT and event.pressed :
			emit_signal('tab_right_clicked',get_index())
		if event.button_index == MOUSE_BUTTON_LEFT and event.double_click :
			var current_tab :NPPTextEdit = tabcontainer.get_current_tab_control()
			current_tab.popup_rename()
			

func _on_mouse_entered() -> void:
	var cur_tab_controle :NPPTextEdit = tabcontainer.get_tab_control(get_index())
	if cur_tab_controle.path == "":
		tabbar_button_adv.tooltip_text = label.text
	else :
		tabbar_button_adv.tooltip_text = cur_tab_controle.path

#func _on_mouse_exited() -> void:
	#if tabbar_button_adv.button_pressed == false :
		#animation_player.play_backwards("close_button")
		#var anim_length : int = \
		#animation_player.get_animation("close_button").length
		#await get_tree().create_timer(anim_length+0.1).timeout.connect(func():
			#animation_player.play("hide_close_btn")
			#)

func _on_close_tab_btn_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed :
			emit_signal('tab_closed',get_index())

func _on_close_tab_btn_mouse_entered() -> void:
	%CloseButtonPanel.self_modulate = Color.WHITE

func _on_close_tab_btn_mouse_exited() -> void:
	%CloseButtonPanel.self_modulate = Color.TRANSPARENT
