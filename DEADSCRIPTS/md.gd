extends Window

@onready var item_input = %"item input"
@onready var export_but = %export
@onready var copy_but = %copy
@onready var cancel_but = %cancel
@onready var add_but = %add
@onready var md_content = %"md content"
@onready var tab_container = %TabContainer
@onready var reset_when_close = %"reset when close"

var mark_num = 1

func _ready():
	item_input.grab_focus()

func _process(delta):
	if Input.is_action_just_pressed("add item md"):
		new_item()


func new_item():
	
	var seperator = '.'
	var mark_content = item_input.text
	var mark_id_str = str(mark_num)+seperator+' '
	
	if item_input.text != '':
		if md_content.text == '':
			md_content.text = mark_id_str+mark_content
		else:
			md_content.text +='
'+mark_id_str+mark_content
		mark_num += 1
		item_input.text = ''
		item_input.grab_focus()
		
		
	else : pass
	


func _on_about_to_popup():
	reset()

func _on_add_pressed():
	new_item()

func _on_item_input_text_submitted(new_text):
	new_item()

func _on_close_requested():
	hide()

func _on_cancel_pressed():
	hide()

func _on_copy_pressed():
	DisplayServer.clipboard_set(md_content.text)

func _on_export_pressed():
	
	if md_content.text == '':
		pass
	else:
		var curr_tab = tab_container.get_current_tab_control()
		var last_cur_line = curr_tab.get_selection_line()
		var selected_line_content =  curr_tab.get_line(last_cur_line)
		var NLL = '


'+md_content.text
		tab_container.get_current_tab_control().set_line(
			last_cur_line,
			selected_line_content+'   '+NLL
			)
		


func reset():
	if reset_when_close.button_pressed == true:
		mark_num = 1
		md_content.text = ''
		item_input.text = ''
	else:
		pass

func _on_clear_pressed():
	reset()


func _on_md_content_text_changed():
	if md_content.text == '':
		mark_num = 1
