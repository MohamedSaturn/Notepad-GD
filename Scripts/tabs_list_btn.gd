extends MenuButton

@onready var tabbar_advence: TabbarAdvance = %TabbarAdvence
@onready var tab_container: NPPTabContainer = %TabContainer
var popup : PopupMenu

func _ready() -> void:
	popup = get_popup()
	popup.id_pressed.connect(item_selected)
	popup.about_to_popup.connect(_on_about_to_popup)

func _on_about_to_popup() -> void:
	popup.clear()
	var tabs = tabbar_advence.get_child_count()
	for i in tabs-1 :
		var tab_node : TabbarAdvBtn = tabbar_advence.get_child(i)
		if tab_node != %AddtabBtn:
			var tab_title = tab_node.get_label().text
			popup.add_item(tab_title)
			print_rich('[color=gray][b]Added item to tab list ',tab_title,' ',i)

func item_selected(id):
	tabbar_advence.set_current_tab(id)

func _on_pressed() -> void:
	_on_about_to_popup()
