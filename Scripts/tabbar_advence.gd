extends FlowContainer
class_name TabbarAdvance
signal tab_closed(index:int)
signal tab_added
signal tab_changed(tab:int)

@onready var tab_container: NPPTabContainer = %TabContainer
@onready var tab_popup: TabPopup = %TabPopup


var close_tab_visibity_modes : Array = ['always show','only selected','never']
@export_enum('always show','only selected','never') \
var close_tab_btn_visiblity = 'always show'

var new_tab_title = "New Tab"
var adv_tab_count : int
var current_tab : int

func _process(delta: float) -> void:
	adv_tab_count = get_child_count()

@onready var addtab_btn: Button = %AddtabBtn
var num_of_tabs:int = 1

func add_tab(title:String):
	var tab_node : TabbarAdvBtn = preload("res://Scenes/AdvenceTab.tscn").instantiate()
	add_child(tab_node)
	var index = tab_node.get_index()
	for tab in get_children():
		if tab is TabbarAdvBtn and tab.get_label().text.begins_with(new_tab_title):
			if title == new_tab_title:
				title += ' ' + str(num_of_tabs)
				num_of_tabs +=1
	name_tab(index,title)
	move_child(get_child(adv_tab_count-1),adv_tab_count)
	var tab_button :Button = tab_node.get_button()
	tab_node.tabcontainer = tab_container
	tab_node.tab_popup = tab_popup
	tab_node.tab_pressed.connect(set_current_tab)
	tab_node.tab_closed.connect(on_tab_closed)
	tab_node.tab_right_clicked.connect(on_tab_right_clicked)
	move_child(addtab_btn,get_child_count()-1)
	set_current_tab(tab_container.get_tab_count())

func on_tab_right_clicked(index:int):
	tab_popup.popup()
	tab_popup.position = get_global_mouse_position()
	set_current_tab(index)

func get_tab_title(tab:int):
	var tab_node = get_tab(tab)
	if tab_node is TabbarAdvBtn:
		return tab_node.get_label().text

func set_tab_title(tab:int,new_title:String):
	var tab_node :TabbarAdvBtn = get_child(tab)
	tab_node.get_label().text = new_title

func name_tab(index:int,new_name:String):
	var tab : TabbarAdvBtn = get_child(index)
	var tab_button : Button = tab.get_button()
	if tab.has_method('get_tab_label'):
		var tab_label : Label = tab.get_tab_label()
		tab_label.text = new_name
		tab_container.set_tab_title(index,new_name)
		print(tab.get_tab_label().text)
		print_rich(
		'[color=green][b]Tab was named succesfully of Index : '+str(index)+'[/b][/color]')
	else :
		print_rich(
		'[color=red][b]Error while naming the tab of Index : '+str(index)+'[/b][/color]')
	set_current_tab(index)

@onready var add_tab_btn: Button = $AddtabBtn

func set_current_tab(index:int):
	if get_child(index) != add_tab_btn:
		emit_signal('tab_changed',index)
		var tab_node :TabbarAdvBtn = get_child(index)
		tab_container.current_tab = index
		for i in get_child_count()-1 :
			if get_child(i) != add_tab_btn:
				var tab_btn : TabbarAdvBtn = get_child(i)
				tab_btn.get_button().button_pressed = false
				#var tab_close_btn = tab_node.get_tab_close_btn()
				#if close_tab_btn_visiblity == 'always show':
					#tab_close_btn.show()
				#elif close_tab_btn_visiblity == 'only ':
		var tab_button_node : Button = tab_node.get_button()
		tab_button_node.button_pressed = true
		tab_node.get_tab_close_btn().show()
		tab_close_btn_visiblity_change(close_tab_btn_visiblity)


func get_tab(tab_index:int):
	if get_child(tab_index) is TabbarAdvBtn:
		return get_child(tab_index)
	else :
		print_rich('[color=red][b]Error : [/b]You cant get the add button')

func get_current_tab_node():
	return get_tab(tab_container.current_tab)

func on_tab_closed(index):
	emit_signal('tab_closed',index)

func rename_tab(tab_index:int,new_title:String):
	var tab : TabbarAdvBtn = get_child(tab_index)
	tab.get_tab_label().text = new_title


func tab_close_btn_visiblity_change(mode:String):
	for child in get_children():
		if child != addtab_btn:
			var tab_node : TabbarAdvBtn = child
			var close_btn : PanelContainer = tab_node.get_close_btn()
			match mode:
				'always show':
					close_btn.show()
				'only selected':
					close_btn.hide()
					if tab_node.get_button().button_pressed == true:
						close_btn.show()
				'never':
					close_btn.hide()

func _on_always_show_close_btn_pressed() -> void:
	tab_close_btn_visiblity_change(close_tab_visibity_modes[0])
	close_tab_btn_visiblity = close_tab_visibity_modes[0]

func _on_only_current_close_btn_pressed() -> void:
	tab_close_btn_visiblity_change(close_tab_visibity_modes[1])
	close_tab_btn_visiblity = close_tab_visibity_modes[1]

func _on_never_show_close_btn_pressed() -> void:
	tab_close_btn_visiblity_change(close_tab_visibity_modes[2])
	close_tab_btn_visiblity = close_tab_visibity_modes[2]
