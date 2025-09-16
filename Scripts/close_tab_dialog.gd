extends Window
class_name CloseTabDialog

signal save_and_close_pressed(tab:int,close_save_file_dialog:SaveAsFileDialog)
signal dont_save_pressed(tab:int)
signal close_dialog_pressed(tab:int)
signal tab_saved(tab:int)

var tabcontainer : TabContainer
var tabbar_advance : TabbarAdvance

@export var tab: int
@export var confirmation_text : String

func _on_save_and_close_pressed() -> void:
	emit_signal('save_and_close_pressed',tab,$SaveFileDialog)
	$SaveFileDialog.popup()
	hide()

func get_label():
	return %Label

func _on_save_file_dialog_file_selected(path: String) -> void:
	var current_tab : NPPTextEdit = tabcontainer.get_current_tab_control()
	
	var file = FileAccess.open(path, FileAccess.WRITE)
	file.open(path ,2)
	current_tab.path = path
	file.store_string(current_tab.text)
	file.close()
	
	var tab : int = tabcontainer.current_tab
	tabbar_advance.rename_tab(tab,path.get_file())
	var tab_node : TabbarAdvBtn = tabbar_advance.get_current_tab_node()
	emit_signal("file_saved",tab)
	#emit_signal('dont_save_pressed')
	emit_signal('tab_saved',tab)
	#create_new_notificator(
		#'File [b]Saved[/b] in: [u] '+path+'[/u]',
		#path
	#)
	#tab_node.tab_file_saved()

func _on_dont_save_pressed() -> void:
	emit_signal('dont_save_pressed',tab)
	queue_free()

func _on_cancel_pressed() -> void:
	emit_signal('close_dialog_pressed',tab)
	queue_free()

func _ready() -> void:
	%SaveAndClose.grab_focus()
	%Label.text = \
	'[b]'+tabbar_advance.get_tab_title(tab)+' [/b]'+confirmation_text

func _on_close_requested() -> void:
	queue_free()
