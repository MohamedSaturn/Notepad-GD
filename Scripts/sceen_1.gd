extends Control
class_name NPPRoot
signal file_saved(tab:int)
signal file_renamed(new_title:String)

@onready var tabcontainer :NPPTabContainer = %TabContainer
@onready var tabbar_advence: TabbarAdvance = %TabbarAdvence
@onready var actions_bar: ActionsBar = %ActionsBar
@onready var tab_popup: PopupMenu = %TabPopup
@onready var open_file_dialog = %OpenFileDialog
@onready var save_file_dialog = %SaveFileDialog
@onready var edit_menu: MenuButton = %EditMenu
@onready var file_menu: MenuButton = %FileMenu
@onready var view_menu: MenuButton = %ViewMenu

@export var window_min_size = Vector2(600 ,420)
@export var default_font_size := 13
@export var min_font_size := 5
@export var max_font_size := 50
var current_font_size := 13
var created_tab_title = "New Tab"
var app_name = ProjectSettings.get_setting("application/config/name")
var app_version = ProjectSettings.get_setting("application/config/version")
var last_closed_tabs = []

func _ready():
	%SaveAndLoadManager.load_data()
	open_file_dialog.clear_filters()
	open_file_dialog.add_filter("*.txt ; Text Files")
	save_file_dialog.clear_filters()
	save_file_dialog.add_filter("*.txt ; Text Files")
	on_window_size_changed()
	grab_text_edit_focus()
	update_window_title()
	set_tab_undoredo(tabcontainer.get_tab_control(tabcontainer.current_tab))
	%AppName.text = app_name+" "+app_version
	get_tree().root.set_min_size(window_min_size)
	get_tree().root.files_dropped.connect(Open_file_dialog_selected)
	edit_menu.get_popup().id_pressed.connect(edit_id_pressed)
	file_menu.get_popup().id_pressed.connect(file_id_pressed)
	view_menu.get_popup().id_pressed.connect(on_view_id_pressed)
	get_window().size_changed.connect(on_window_size_changed)
	tab_popup.id_pressed.connect(on_tab_popup_id_pressed)

func on_window_size_changed():
	var win_size = get_window().get_size_with_decorations()
	%NotificationsBox.custom_minimum_size.x = win_size.x/3.6

func new_tab(
	Title :String=created_tab_title,
	Path :String='',Content :String=''):
	tabbar_advence.add_tab(Title)
	var npp_text_edit :NPPTextEdit \
	= preload("res://scenes/NPPTextEdit.tscn").instantiate()
	tabcontainer.add_child(npp_text_edit)
	var new_tab_index:int = tabcontainer.get_tab_count()-1
	tabcontainer.current_tab = new_tab_index
	npp_text_edit.tab_container = tabcontainer
	var tab = tabcontainer.current_tab
	npp_text_edit.path = Path
	npp_text_edit.title = Title
	npp_text_edit.text = Content
	npp_text_edit.tabbar_advance = tabbar_advence
	npp_text_edit.tab_renamed.connect(_on_file_renamed)
	tabcontainer.set_tab_title(new_tab_index,Title)
	npp_text_edit.text_changed.connect(_on_text_changed)
	set_tab_undoredo(tabcontainer.get_tab_control(tab))
	tabbar_advence.set_current_tab(new_tab_index)
	update_window_title()

func _process(delta):
	update_window_title()
	default_font_size = %TextEditFontSize.value
	inputs()

func grab_text_edit_focus():
	tabcontainer.get_current_tab_control().grab_focus()

func inputs():
	if Input.is_action_just_pressed("fontsize up"):
		zoom_in()
	elif Input.is_action_just_pressed("fontsize down"):
		zoom_out()
	if Input.is_action_just_pressed('tab'):
		var current_tab = tabcontainer.current_tab
		if Input.is_action_pressed("ctrl") and \
		!Input.is_action_pressed("shift") :
			if current_tab != tabcontainer.get_tab_count()-1:
				tabbar_advence.set_current_tab(current_tab+1)
		if Input.is_action_pressed("ctrl") and \
		Input.is_action_pressed("shift") :
			tabbar_advence.set_current_tab(current_tab-1)

func save_closed_tab_data(title:String,content:String,path:String):
	var tab_data = [title,content,path]
	last_closed_tabs.append(tab_data)

func file_id_pressed(id):
	var current_tab = tabcontainer.current_tab
	var current_tab_controle :NPPTextEdit = tabcontainer.get_tab_control(current_tab)
	match id:
		0:new_tab()
		1:duplicate_tab()
		2:open_file()
		3:save_file(tabcontainer.current_tab)
		4:save_as_file()
		5:open_rename_dialog()
		6:current_tab_controle.show_file_info()
		8:close_tab(current_tab)
		9:close_all_tabs()
		11:pass ##last closed tabs
		12:%Prefrences.popup_centered()
		14:quit_request()

func on_view_id_pressed(id):
	match id:
		0:zoom_in()
		1:zoom_out()
		2:restore_defult_zoom()
		7:
			var view_popup:PopupMenu = view_menu.get_popup()
			if actions_bar.is_focus_mode == true:
				actions_bar.toggle_focus_mode(false)
			else :
				actions_bar.toggle_focus_mode(true)
				view_popup.set_item_text(7,'Disable Focus Mode')


func edit_id_pressed(id):
	var cur_tab_control :NPPTextEdit= tabcontainer.get_current_tab_control()
	var selected_text = cur_tab_control.get_selected_text()
	match id:
		0:cur_tab_control.undo()
		1:cur_tab_control.redo()
		3:cur_tab_control.cut()
		4:cur_tab_control.copy()
		7:cur_tab_control.select_all()
		8:cur_tab_control.clear()
		10:search_in_browser('https://www.google.com/search?q='+selected_text)
		11:search_in_browser('https://www.bing.com/search?q='+selected_text)
		12:search_in_browser('https://duckduckgo.com/?t=h_&q='+selected_text+'&ia=web')
		14:cur_tab_control.paste_time_and_date(true)
		15:cur_tab_control.paste_time_and_date(false)

func on_tab_popup_id_pressed(id):
	var tab : int = tabcontainer.current_tab
	match id:
		0:close_tab(tab)
		2:save_file(tab)
		3:save_as_file()
		4:open_rename_dialog()
		6:
			var path :String = tabcontainer.get_current_tab_control().path
			OS.shell_show_in_file_manager(path)

func quit_request():
	auto_save_data()
	get_tree().quit()

func _notification(what):
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		quit_request()
		get_tree().set_auto_accept_quit(false)

func auto_save_data():
	pass

func close_other_tabs(current_tab):
	var current_tab_node : TabbarAdvBtn\
	= tabbar_advence.get_child(current_tab)
	for i in tabbar_advence.get_child_count():
		var tab_node = tabbar_advence.get_child(1)
		if tab_node != %AddtabBtn or current_tab_node :
			pass

func hide_menus():
	file_menu.hide()

func zoom_in():
	set_current_tab_font_size(current_font_size + 2)

func zoom_out():
	set_current_tab_font_size(current_font_size - 2)

func restore_defult_zoom():
	set_current_tab_font_size(default_font_size)

func set_current_tab_font_size(font_size: int):
	font_size = clamp(font_size, min_font_size, max_font_size)
	current_font_size = font_size
	var current_tab :NPPTextEdit = tabcontainer.get_current_tab_control()
	current_tab.add_theme_font_size_override("font_size", current_font_size)
	print('FONT SIZE = ',current_font_size)

func open_file():
	open_file_dialog.popup()

func save_as_file():
	save_file_dialog.popup()

func set_tab_undoredo(tab_control :NPPTextEdit):
	var edit_popup :PopupMenu = edit_menu.get_popup()
	var tab_popup :PopupMenu = tab_control.get_menu()
	
	edit_popup.set_item_disabled(0,!tab_control.has_undo())
	edit_popup.set_item_disabled(1,!tab_control.has_redo())

func _on_text_changed():
	var cur_tab :NPPTextEdit = tabcontainer.get_current_tab_control()
	
	set_tab_undoredo(cur_tab)
	%CharactersLabel.text = "Characters " + str(cur_tab.text.length()+1)

func save_file(tab :int):
	var control_tab :CodeEdit = tabcontainer.get_tab_control(tab)
	var path :String = control_tab.path
	if path.is_empty():
		save_as_file()
	else:
		emit_signal("file_saved",tab)
		var file = FileAccess.open(path,FileAccess.WRITE)
		file.open(path,FileAccess.WRITE)
		file.store_string(control_tab.text)
		file.close()
		create_new_notificator(
			'File [b]Saved',
			path
		)
		var tab_node : TabbarAdvBtn = tabbar_advence.get_tab(tab)
		tab_node.tab_file_saved()

func _on_quit_pressed():
	hide_menus()
	get_tree().quit()

func search_in_browser(url :String):
	OS.shell_open(url)

func update_window_title():
	var tab = tabcontainer.current_tab
	var tab_control :NPPTextEdit= tabcontainer.get_tab_control(tab)
	var path = tab_control.path
	var text :String
	if tab_control.has_path():
		text = tab_control.path
	else: text = tabbar_advence.get_tab_title(tab)
	var separation = ' - '
	DisplayServer.window_set_title(text + separation + app_name)

func duplicate_tab(tab:int=tabcontainer.current_tab):
	var tab_control: NPPTextEdit = tabcontainer.get_tab_control(tab)
	var tab_node : TabbarAdvBtn = tabbar_advence.get_tab(tab)
	var tab_text : String = tabbar_advence.get_tab_title(tab)
	new_tab('Copy of '+tab_text,'',tab_control.text)


func Open_file_dialog_selected(paths: PackedStringArray) -> void:
	for i in range(paths.size()):
		var path = paths[i]
		var file_name = path.get_file()
		
		var file = FileAccess.open(path,FileAccess.READ)
		file.open(path,FileAccess.READ)
		var content = file.get_as_text()
		
		new_tab(file_name,path,content)
		var tab_node : TabbarAdvBtn = tabbar_advence.get_current_tab_node()
		tab_node.tab_file_saved()
	update_window_title()


func Save_file_dialog_selected(Path:String):
	var current_tab : NPPTextEdit = tabcontainer.get_current_tab_control()
	
	var file = FileAccess.open(Path, FileAccess.WRITE)
	file.open(Path ,2)
	current_tab.path = Path
	file.store_string(current_tab.text)
	file.close()
	
	var tab : int = tabcontainer.current_tab
	tabbar_advence.rename_tab(tab,Path.get_file())
	var tab_node : TabbarAdvBtn = tabbar_advence.get_current_tab_node()
	emit_signal("file_saved",tab)
	create_new_notificator(
		'File [b]Saved[/b] in: [u] '+Path+'[/u]',
		Path
	)
	tab_node.tab_file_saved()
	update_window_title()

func _on_new_pressed():
	new_tab()

func reset_tab(tab:int):
	var tab_node : NPPTextEdit = tabcontainer.get_current_tab_control()
	tabbar_advence.rename_tab(tab,created_tab_title)
	tab_node.text = ''
	tabbar_advence.set_current_tab(tab)

func close_tab(tab:int):
	var cur_controle_tab = tabcontainer.get_tab_control(tab)
	var path :String = cur_controle_tab.path
	if path.is_absolute_path() : 
		## File exist and cloase the tab
		print_rich('[color=cyan][b]Tab have a saved file')
		if tabcontainer.get_tab_count() == 1:
			## If there are only one tab reset it
			print_rich('[color=cyan][b]Tab'+str(tab)+'was reset it')
			reset_tab(tab)
		else :
			## If there are more than one
			remove_tab_org(tab)
			tabbar_advence.set_current_tab(tab+1)
	else:
		## File does not exixt and ask the user to save it
		add_close_tab_dialog(tab)

func add_close_tab_dialog(closed_tab:int):
	var close_tab_dialog :CloseTabDialog =\
	preload("res://Scenes/close_tab_dialog.tscn").instantiate()
	close_tab_dialog.tab = closed_tab
	var text_tab :String = tabbar_advence.get_tab_title(closed_tab)
	close_tab_dialog.get_label().text \
	= '[b]' + text_tab + 'of index: ' + str(closed_tab) + ' [/b] ' +\
	close_tab_dialog.confirmation_text
	close_tab_dialog.tabbar_advance = tabbar_advence
	close_tab_dialog.tabcontainer = tabcontainer
	$Dialogs.add_child(close_tab_dialog)
	close_tab_dialog.dont_save_pressed.connect(on_dont_save_pressed)
	close_tab_dialog.close_dialog_pressed.connect(func(tab):pass)
	close_tab_dialog.tab_saved.connect(func(tab):
		remove_tab_org(tab)
		close_tab_dialog.queue_free()
		)

func on_save_and_close_pressed(tab:int) -> void:
	var tab_control :NPPTextEdit= tabcontainer.get_tab_control(tab)
	tab_control.close_after_save = true
	save_file(tab)
	remove_tab_org(tab)

func on_dont_save_pressed(tab:int):
	remove_tab_org(tab)

func remove_tab_org(tab:int):
	if tabcontainer.get_tab_count() != 1:
		tabcontainer.remove_child(tabcontainer.get_child(tab))
		tabbar_advence.remove_child(tabbar_advence.get_child(tab))
	else:
		var current_tab :NPPTextEdit= tabcontainer.get_tab_control(tab)
		current_tab.text = ''
		current_tab.path = ''
		var tab_node :TabbarAdvBtn = tabbar_advence.get_tab(tab)
		tab_node.tab_file_unsaved()
		tabbar_advence.set_tab_title(tab,created_tab_title)
	print_rich('[color=light_red][b]Tab closed with index : '+str(tab))
	tabbar_advence.set_current_tab(tab-1)
	

func close_all_tabs():
	var tabs_count = tabcontainer.get_tab_count()
	for t in tabs_count:
		add_close_tab_dialog(t)

func _on_tab_container_tab_changed(tab):
	grab_text_edit_focus()
	set_current_tab_font_size(current_font_size)

func _on_tab_bar_tab_close_pressed(tab):
	close_tab(tab)

func _on_tab_bar_tab_changed(tab):
	var currtab = tabcontainer.get_current_tab_control()
	set_tab_undoredo(tabcontainer.get_tab_control(tab))
	update_window_title()

func _on_close_tab_pressed():
	close_tab(tabcontainer.current_tab)

func open_rename_dialog():
	var current_tab : NPPTextEdit = tabcontainer.get_current_tab_control()
	current_tab.popup_rename()

func _on_close_others_pressed():
	close_other_tabs(tabcontainer.current_tab)

func create_new_notificator(text:String,path:String):
	%NotificationsManager.add_notification(text,path)

func _on_file_renamed(new_path: String) -> void:
	var cur_tab :NPPTextEdit = tabcontainer.get_current_tab_control()
	var new_name = new_path.get_file()
	var index : int = cur_tab.get_index()
	cur_tab.title = new_name
	tabcontainer.set_tab_title(index,new_name)
	tabbar_advence.name_tab(index,new_name)
	#var cur_tab_adv : TabbarAdvBtn = tabbar_advence.get_child(index)
	#cur_tab_adv.get_tab_label().text = new_name
	create_new_notificator(
		'Tab [b]Renamed[/b] to [u]'+new_path.get_basename().get_file(),
		new_path
	)
	update_window_title()


func open_goto_dialog() -> void:
	var cur_tab :NPPTextEdit = tabcontainer.get_current_tab_control()
	cur_tab.get_goto_dialog().visible = true

func move_to_recicle_bin(path:String):
	OS.move_to_trash(path)

func reload_from_disk(tab :int):
	var path :String = tabcontainer.get_current_tab_control().path
	
	var file = FileAccess.open(path,FileAccess.READ)
	file.open(path,FileAccess.READ)
	var cur_tab_control :NPPTextEdit = tabcontainer.get_tab_control(tab)
	cur_tab_control.text = file.get_as_text()
	file.close()

func _on_recicel_bin_confirmed() -> void:
	var path :String = tabcontainer.get_current_tab_control().path
	move_to_recicle_bin(path)

func _on_reload_file_confirmed() -> void:
	reload_from_disk(tabcontainer.current_tab)

func _on_edit_menu_about_to_popup() -> void:
	set_tab_undoredo(tabcontainer.get_current_tab_control())

func _on_set_time_date_pressed() -> void:
	var cur_tab : NPPTextEdit= tabcontainer.get_current_tab_control()
	cur_tab.paste_time_and_date(true)

func _on_tabbar_advence_tab_closed(index: int) -> void:
	close_tab(index)

func _on_addtab_btn_pressed() -> void:
	new_tab()

func _on_toggle_tab_cont_toggled(toggled_on: bool) -> void:
	tabcontainer.tabs_visible = toggled_on
