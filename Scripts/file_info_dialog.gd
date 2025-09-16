extends Window
class_name NPPFileInfo

var path :String
var text_edit :NPPTextEdit

@onready var name_label: RichTextLabel = %NameLabel
@onready var rename: Button = %Rename
@onready var path_label: RichTextLabel = %PathLabel
@onready var size_label: RichTextLabel = %SizeLabel
@onready var dir_label: RichTextLabel = %DirLabel
@onready var copy_path: Button = %CopyPath
@onready var info: TabContainer = %Info

func get_file_info(path: String):
	var info = {
		"path": path,
		"name": path.get_file().get_basename(),
		"dir": path.get_base_dir(),
		"size": 0,
		"time": 0
	}
	
	if FileAccess.file_exists(path):
		info.exists = true
		
		var file = FileAccess.open(path, FileAccess.READ)
		info.size = file.get_length()
		file.close()
		
		info.modified_time = FileAccess.get_modified_time(path)
	
	return info

func setup_file_info() -> void:
	var file_info = get_file_info(path)
	if FileAccess.file_exists(path):
		info.current_tab = 0
		name_label.text = file_info.name 
		path_label.text = '[u]' + file_info.path 
		dir_label.text = '[u]' + file_info.dir
		var file_size :int = file_info.size
		size_label.text = str(file_size) + ' Byte' + ('s' if file_size > 1 else '')
	else :
		info.current_tab = 1

func _on_copy_path_pressed() -> void:
	DisplayServer.clipboard_set(path)

func _on_rename_pressed() -> void:
	hide()
	text_edit.popup_rename()

func _on_close_file_info_pressed() -> void:
	hide()

func _on_show_path_pressed() -> void:
	OS.shell_show_in_file_manager(path)
