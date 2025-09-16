extends ItemList

signal about_to_popup

@onready var tabbar: TabBar = %TabBar
@onready var tabcontainer: NPPTabContainer = %TabContainer

func _ready() -> void:
	hide()

func _process(delta: float) -> void:
	var selected = get_selected_items()
	if Input.is_action_just_released("ctrl"):
		hide()
		
	if Input.is_action_just_pressed('tab'):
		if Input.is_action_pressed('ctrl'):
			match visible:
				true:
					match Input.is_action_pressed('shift'):
						true:
							if selected[0] == 0:
								move_select(0,tabbar.tab_count-2)
							else :
								select(selected[0]-1)
						false:
							if selected[0] == item_count-2:
								move_select(tabbar.tab_count-2, 0)
							else :
								select(selected[0]+1)
				false:
					popup()

func move_select(start :int ,to :int):
	var selected = get_selected_items()
	if selected[0] == start:
		select(to)

func popup():
	show()
	clear()
	var tab_count = tabbar.tab_count
	for i in tab_count-1:
		var tab_title = tabbar.get_tab_title(i)
		var tab_path = tabcontainer.get_tab_path(i)
		add_item(tab_title)
		if tab_path.is_absolute_path() :
			set_item_text(i,tab_title + ' - ' + tab_path)
	emit_signal('about_to_popup')

func _on_item_selected(index: int) -> void:
	select_tab(index)

func _on_about_to_popup() -> void:
	select(tabbar.current_tab)

func select_tab(idx):
	tabbar.current_tab = idx
	hide()

func _on_item_clicked(
	index: int, at_position: Vector2, mouse_button_index: int
	) -> void:
	select_tab(index)
