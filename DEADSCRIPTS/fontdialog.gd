extends FileDialog


@onready var hotlabel = %hotlabel
@onready var animation_player = %AnimationPlayer
@onready var fontname = %"change font"
@onready var tab_container = %TabContainer


var FONT_NAME = ProjectSettings.get_setting('gui/theme/custom_font').get_file()

func _ready():
	file_mode = FileDialog.FILE_MODE_OPEN_FILE
	access = FileDialog.ACCESS_FILESYSTEM
	filters = ["*.ttf", "*.otf" , "; Font Files"]
	
	#fontname.text = Scene.FONT + FONT_NAME.substr(0, FONT_NAME.length() - 4)


func _on_file_selected(path):
	
	if tab_container.get_tab_count() != 0:
		#tab_container.get_current_tab_control().remove_theme_font_override("font")
		var font = FontFile.new()
		font.load_dynamic_font(path)
		tab_container.get_current_tab_control().add_theme_font_override("font", font)
		var font_name = path.get_file()
		
	else : 
		pass

func _on_close_requested():
	hide()

func _on_button_pressed():
	popup()

func _on_animation_player_animation_finished(anim_name): 
	anim_name = animation_player.get_animation("start scene")
