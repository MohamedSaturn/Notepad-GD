extends HBoxContainer

@onready var tab_container = %TabContainer
@onready var characters_label: Label = %CharactersLabel
@onready var selected_charas: Label = %SelectedCharas
@onready var lines_label: Label = %Lines
@onready var line_and_column: Label = %LineAndColumn
@onready var app_name: Label = %AppName


func _process(delta):
	$VSeparator3.visible = selected_charas.visible
	if tab_container.get_tab_count() != 0:
		var currenttab :NPPTextEdit = tab_container.get_current_tab_control()
		characters_label.text = "Characters: " + str(currenttab.text.length()+1)
	else: 
		pass
	var tab_cont :CodeEdit = tab_container.get_current_tab_control()
	if tab_container.get_tab_count() !=0:
		var col = str(tab_cont.get_caret_column()+1)
		var line = str(tab_cont.get_caret_line() +1)
		var lines = str(tab_cont.get_line_count())
		var sep = ' , '
		line_and_column.text = 'Line: '+ line + sep + 'Column: '+col
		
		var selected_lenght = tab_cont.get_selected_text().length()
		
		if selected_lenght != 0 :
			selected_charas.visible = true
			selected_charas.text = (
				"Selected: "+str(selected_lenght)
			)
		else:
			selected_charas.visible = false
			#selected_col.text = ''
		
		lines_label.text = "Lines: "+lines
		
		
	else:
		pass


func _on_lines_pressed() -> void:
	var cur_tab :NPPTextEdit = tab_container.get_current_tab_control()
	cur_tab.get_goto_dialog().show()


func _on_charecters_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed :
			pass ##Find Dialog


func _on_selected_col_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed :
			var current_tab : NPPTextEdit = tab_container.get_current_tab_control()
			current_tab.select_all()

func _on_lines_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed :
			var current_tab : NPPTextEdit = tab_container.get_current_tab_control()
			current_tab.popup_go_to_dialog()

func _on_app_name_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed :
			%AboutDialog.popup()

func _on_line_and_column_gui_input(event: InputEvent) -> void:
	pass
