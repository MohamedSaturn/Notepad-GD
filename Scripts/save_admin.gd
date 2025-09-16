extends Node
class_name SaveAndLoadManager

@onready var theme_admin: ThemeAdmin = %ThemeAdmin
@onready var tabbar_advence: TabbarAdvance = %TabbarAdvence
@onready var tab_container: NPPTabContainer = %TabContainer
@onready var root: NPPRoot = $".."

var data_path :String
@export var data_file_name :String

func _ready() -> void:
	data_path = OS.get_user_data_dir().path_join(data_file_name)

func save_tab_content(title:String,id:int,content:String):
	var tab_content = []
	tab_content.append(title)
	tab_content.append(id)
	tab_content.append(content)
	return tab_content

func save_data(path:String=data_path):
	var config = ConfigFile.new()
	var tabs_data = []
	for tab_control in tab_container.get_children():
		if tab_control is NPPTextEdit :
			var tab_path = tab_control.path
			var tab_index = tab_control.get_index()
			var tab_text = tab_control.text
			var tab_title = tabbar_advence.get_tab_title(tab_index)
			if FileAccess.file_exists(tab_control.path) :
				root.save_file(tab_index)
				tabs_data.append(save_tab_content(tab_title,tab_index,tab_path))
			else :
				tabs_data.append(save_tab_content(tab_title,tab_index,tab_text))
	config.set_value('data','tabs',[])
	config.set_value('data','tabs',tabs_data)
	config.set_value('data','current_tab',tab_container.current_tab)
	config.save(data_path)
	print(tabs_data)

func load_data(path:String=data_path):
	var config = ConfigFile.new()
	config.load(data_path)
	var tabs_data :Array
	if config.get_value('data','tabs'):
		tabs_data = config.get_value('data','tabs')
		var unexisted_paths: Array
		for i in tabs_data.size():
			var tab_data = tabs_data[i]
			var text_and_path :String= tab_data[2]
			if text_and_path.is_absolute_path():
				if FileAccess.file_exists(text_and_path):
					root.Open_file_dialog_selected([text_and_path])
				else : unexisted_paths.append(text_and_path)
			else:root.new_tab('','',text_and_path)
		for t in tab_container.get_tab_count():
			var tab_data = tabs_data[t]
			var title = tab_data[0]
			var index = tab_data[1]
			var text_and_path = tab_data[2]
			tabbar_advence.name_tab(index,title)
			var tab_path = tab_container.get_tab_control(index).path
			if FileAccess.file_exists(tab_path):
				var tab_node = tabbar_advence.get_tab(index) as TabbarAdvBtn
				tab_node.tab_file_saved()
		print_rich('[color=light_green][b]There are ' +
		str(unexisted_paths) + ' unexisted files')
		var current_tab :int = config.get_value('data','current_tab')
		if current_tab:
			tabbar_advence.set_current_tab(current_tab)
		else: tabbar_advence.set_current_tab(0)
	else: root.new_tab()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_data(data_path)

func _on_showdatafile_pressed() -> void:
	OS.shell_show_in_file_manager(data_path)
