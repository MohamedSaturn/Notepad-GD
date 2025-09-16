extends PopupMenu
class_name TabPopup

@onready var tab_container: TabContainer = %TabContainer
@onready var tabbar_advence: TabbarAdvance = %TabbarAdvence

var current_tab :NPPTextEdit
var copy_submenu :PopupMenu

func get_copy_submenu():
	print_rich('[u]copy submenu was used')
	return copy_submenu


func set_shortcut(
	menu:PopupMenu ,
	id:int ,event ,
	ctrl:bool=false ,
	shift:bool=false ,
	alt:bool=false ,
	global:bool=false) -> void:
	
	var shortcut = Shortcut.new()
	var inputeventkey = InputEventKey.new()
	inputeventkey.set_keycode(event)
	inputeventkey.ctrl_pressed = ctrl
	inputeventkey.alt_pressed = alt
	inputeventkey.shift_pressed = shift
	shortcut.set_events([inputeventkey])
	menu.set_item_shortcut(id,shortcut,global)


func _ready():
	current_tab = tab_container.get_current_tab_control()
	add_item('Close',0)
	set_shortcut(self,0,KEY_W,true)
	add_separator()
	add_item('Save',2)
	set_shortcut(self,2,KEY_S,true)
	add_item('Save As...',3)
	set_shortcut(self,3,KEY_S,true,true)
	add_item('Rename',4)
	set_shortcut(self,4,KEY_R,true)
	add_separator()
	add_item('Show In File Manager',6)
	var copy_menu = PopupMenu.new()
	copy_submenu = copy_menu
	add_submenu_node_item('Copy To Clipboard',copy_menu,7)
	copy_menu.about_to_popup.connect(on_copy_submenu_about_to_popup)
	copy_menu.popup_hide.connect(on_copy_submenu_popup_hide)
	copy_menu.id_pressed.connect(on_copy_id_pressed)
	copy_menu.add_item('Copy Base Name',0)
	copy_menu.add_item('Copy Path',1)
	copy_menu.add_item('Copy File Directory path',2)

func on_copy_submenu_popup_hide():
	current_tab = tab_container.get_current_tab_control()
	disable_items(true)

func on_copy_submenu_about_to_popup():
	current_tab = tab_container.get_current_tab_control()
	if current_tab.path.is_absolute_path():
		disable_items(false)

func disable_items(disabled :bool):
	copy_submenu.set_item_disabled(1,disabled)
	copy_submenu.set_item_disabled(2,disabled)

func copy_to_clipboard(text):
	DisplayServer.clipboard_set(text)

#
#func move_tab(from:int ,to:int):
	#tab_bar.move_tab(from,to)
	#var cur_tab :NPPTextEdit = tab_container.get_tab_control(from)
	#tab_container.move_child(cur_tab,to)


#func on_move_id_pressed(id):
	#match id:
		#0:
			#move_tab(tab_bar.current_tab,0)
		#1:
			#move_tab(tab_bar.current_tab,tab_bar.tab_count-2)
#

func on_copy_id_pressed(id):
	var file_name :String = tab_container.get_tab_title(tab_container.current_tab)
	var path :String = current_tab.path
	var dir_path :String = current_tab.path.get_base_dir()
	
	match id :
		0:
			copy_to_clipboard(file_name)
		1:
			copy_to_clipboard(path)
		2:
			copy_to_clipboard(dir_path)

func _on_popup_hide() -> void:
	tabbar_advence.set_current_tab(tab_container.current_tab)
	set_item_disabled(6,false)

func _on_about_to_popup() -> void:
	tabbar_advence.set_current_tab(tab_container.current_tab)
	var path :String = \
	tab_container.get_tab_control(tab_container.current_tab).path
	if path == '':
		set_item_disabled(6,true)
