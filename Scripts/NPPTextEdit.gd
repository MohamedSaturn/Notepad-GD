class_name NPPTextEdit
extends CodeEdit

signal tab_saved
signal tab_renamed(new_title:String)

@export var path :String = ''
@export var close_after_save :bool = false
@export var title :String = ''

@onready var file_info_dialog :NPPFileInfo = %FileInfoDialog
@onready var go_to_line_dialog:  = %GoToLineDialog
@onready var go_to_line_edit: LineEdit = %GoToLineEdit
@onready var submit_btn: Button = %SubmitBtn
@onready var rename_dialog:  = %RenameDialog
@onready var rename_line_edit: LineEdit = %RenameLineEdit
@onready var submit_new_name_btn: Button = %SubmitNewNameBtn
@onready var cancel_naming_btn: Button = %CancelNamingBtn

var tabbar_advance :TabbarAdvance
var tab_container :NPPTabContainer

func _ready() -> void:
	remove_additinal_items()
	var highlighter = URLHighlighter.new()
	self.syntax_highlighter = highlighter
	mouse_filter = MOUSE_FILTER_PASS

func remove_additinal_items():
	var menu = get_menu() as PopupMenu
	for i in range(20 - 1, -1, -1): # backwards so indices don’t shift
		var text := menu.get_item_text(i)
		if text in ["Text Writing Direction", "Display Control Characters", "Insert Control Character"]:
			menu.remove_item(i)
	var removed := 0
	for i in range(menu.get_item_count() - 1, -1, -1):
		if menu.is_item_separator(i):
			menu.remove_item(i)
			removed += 1
			if removed == 2:
				break

func get_goto_dialog():
	return go_to_line_dialog

func submit(text:String):
	var line = text.to_int()-1
	set_caret_line(line)
	go_to_line_dialog.hide()
	grab_focus()

func _on_go_to_line_edit_text_submitted(new_text: String) -> void:
	submit(new_text)

func _on_submit_btn_pressed() -> void:
	submit(go_to_line_edit.text)

func _on_cancel_btn_pressed() -> void:
	go_to_line_dialog.hide()
	rename_dialog.hide()

func popup_rename():
	var rect = get_global_rect()
	var rect_pos = rect.position
	var POSX = size.x/2  #+ go_to_line_dialog.size.x/2
	var POSY = rect_pos.y/2+43
	rename_dialog.popup(Rect2i(
		POSX,POSY,
		180,6 ))
	var tab_node : TabbarAdvBtn = tabbar_advance.get_tab(tab_container.current_tab)
	var title :String = tab_node.get_tab_label().text
	print_rich('[color=blue][b]Rename dialog was opened[/b][/color]'
	)
	var base_title = title.get_basename().get_file()
	var base_title_lenght = base_title.length()
	rename_line_edit.placeholder_text = title
	rename_line_edit.text = title
	rename_line_edit.select(0,base_title_lenght)
	rename_line_edit.grab_focus()

func submit_new_title():
	var new_title = rename_line_edit.text
	var tab = tab_container.current_tab
	var file_path :String = path
	var new_path: String = new_title
	tabbar_advance.name_tab(get_index(),new_title)
	grab_focus()
	rename_dialog.hide()
	emit_signal("tab_renamed",new_path)
	#var tab_node : TabbarAdvBtn = tabbar_advance.get_tab(tab)
	#tab_node.get_tab_label().text = new_title
	#if file_path.is_absolute_path() :
		#var old_file_path_dir :String = file_path.get_base_dir()
		#var new_file_path :String = old_file_path_dir + '/' + new_title
		#rename_file(path,new_file_path)
		#path = new_file_path
		#new_path = new_file_path

func rename_file(old_path: String, new_path: String) -> bool:
	var dir = DirAccess.open("res://")
	if dir:
		var error = dir.rename(old_path, new_path)
		if error == OK:
			print("File renamed successfully")
			return true
		else:
			print("Error renaming file: ", error)
			return false
	else:
		print("Could not open directory")
		return false

func _on_submit_new_name_btn_pressed() -> void:
	submit_new_title()

func _on_rename_line_edit_text_submitted(new_text: String) -> void:
	submit_new_title()

func has_path():
	if path == '':
		return false
	else :
		return true

func show_file_info():
	file_info_dialog.path = path
	file_info_dialog.setup_file_info()
	file_info_dialog.popup_centered()

func paste_time_and_date(is_larger :bool):
	var current_time = Time.get_time_dict_from_system()
	var current_date = Time.get_date_dict_from_system()
	var time_string ="%02d:%02d" % [current_time.hour, current_time.minute]
	if is_larger == true:
		time_string = "%02d:%02d:%02d" % \
		[current_time.hour, current_time.minute, current_time.second]
	var date_string = "%04d-%02d-%02d" % \
	[current_date.year, current_date.month, current_date.day]
	var today =  time_string + " " + date_string
	insert_text_at_caret(today)

func hide_menus() -> void:
	rename_dialog.hide()
	go_to_line_dialog.hide()
	file_info_dialog.hide()

func _on_focus_entered() -> void:
	hide_menus()

func popup_go_to_dialog():
	var rect = get_global_rect()
	var rect_pos = rect.position
	var POSX = size.x/2  #+ go_to_line_dialog.size.x/2
	var POSY = rect_pos.y/2+43
	go_to_line_dialog.popup(Rect2i(
		POSX,POSY,
		1,1 ))
	print_rich('[color=light_blue][b]POSX = ',POSX,' and POSY = ',POSY,
	' of Go To Line Dialog')
	go_to_line_edit.text = str(get_caret_line()+1)
	go_to_line_edit.grab_focus()

func _on_text_changed() -> void:
	if has_path() == true :
		var tab_node : TabbarAdvBtn = tabbar_advance.get_tab(get_index())
		tab_node.tab_file_changed()

###URL

func _get_word_at_pos(pos: Vector2i) -> String:
	var line_text = get_line(pos.y)
	var parts = line_text.split(" ")
	for part in parts:
		if line_text.find(part) <= pos.x and pos.x <= line_text.find(part) + part.length():
			return part
	return ""

func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.pressed \
		and event.button_index == MOUSE_BUTTON_MIDDLE:
			var pos = get_line_column_at_pos(event.position)
			var word = _get_word_at_pos(pos)
			if word.begins_with("http://") or word.begins_with("https://"):
				OS.shell_open(word) 

class URLHighlighter extends SyntaxHighlighter:
	var url_regex: RegEx
	
	func _init():
		url_regex = RegEx.new()
		url_regex.compile(r"https?://[^\s]+|www\.[^\s]+")
	
	func _get_line_syntax_highlighting(line: int) -> Dictionary:
		var text = get_text_edit().get_line(line)
		var highlighting = {}
		var results = url_regex.search_all(text)
		for result in results:
			var start = result.get_start()
			var end = result.get_end()
			for i in range(start, end):
				highlighting[i] = {
					"color": Color.DODGER_BLUE
				}
		return highlighting
