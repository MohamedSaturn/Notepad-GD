extends HBoxContainer

@onready var file_menu: MenuButton = %FileMenu
@onready var edit_menu: MenuButton = %EditMenu
@onready var view_menu: MenuButton = %ViewMenu
@onready var about_menu: MenuButton = %AboutMenu

func set_item_shortcut(
	menu:PopupMenu ,
	id:int ,event ,
	ctrl:bool=false ,
	shift:bool=false ,
	alt:bool=false) -> void:
	var shortcut = Shortcut.new()
	var inputeventkey = InputEventKey.new()
	inputeventkey.set_keycode(event)
	inputeventkey.ctrl_pressed = ctrl
	inputeventkey.alt_pressed = alt
	inputeventkey.shift_pressed = shift
	shortcut.set_events([inputeventkey])
	menu.set_item_shortcut(id,shortcut,false)

func _ready():
	file_menu_items()
	view_menu_items()
	edit_menu_items()
	about_menu_items()

func on_view_id_pressed(id):
	var popup = view_menu.get_popup()
	match id:
		4:
			var window = get_window()
			var item_check = popup.is_item_checked(id)
			
			if window.always_on_top == false:
				window.always_on_top = true
				popup.set_item_text(4,'Disable Always On Top')
			else:
				window.always_on_top = false
				popup.set_item_text(4,'Enable Always On Top')
		5:
			var is_fullscreen = DisplayServer.window_get_mode() \
			== DisplayServer.WINDOW_MODE_FULLSCREEN
			
			if is_fullscreen == true :
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MAXIMIZED)
				popup.set_item_text(5,'Enable Full Screen')
			else:
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
				popup.set_item_text(5,'Disable Full Screen')



func view_menu_items():
	var view_popup :PopupMenu = view_menu.get_popup()
	view_popup.id_pressed.connect(on_view_id_pressed)
	
	
	view_popup.add_item('Zoom in',0)
	set_item_shortcut(view_popup,0,KEY_EQUAL,true)
	view_popup.add_item('Zoom out',1)
	set_item_shortcut(view_popup,1,KEY_MINUS,true)
	view_popup.add_item('Restore Defult Zoom',2)
	set_item_shortcut(view_popup,2,KEY_0,true)
	view_popup.add_separator()
	view_popup.add_item('Enable Always on Top',4)
	view_popup.add_item('Enable Full Screen',5)
	set_item_shortcut(view_popup,5,KEY_F11)
	view_popup.add_separator()
	view_popup.add_item('Enable Focus Mode',7)
	set_item_shortcut(view_popup,7,KEY_F,true,true)


func edit_menu_items():
	var edit_popup = edit_menu.get_popup()
	edit_popup.add_item('Undo',0)
	set_item_shortcut(edit_popup,0,KEY_Z,true)
	edit_popup.add_item('Redo',1)
	set_item_shortcut(edit_popup,1,KEY_Z,true,true)
	edit_popup.add_separator()
	edit_popup.add_item('Cut',3)
	set_item_shortcut(edit_popup,3,KEY_X,true)
	edit_popup.add_item('Copy',4)
	set_item_shortcut(edit_popup,4,KEY_C,true)
	edit_popup.add_item('Paste',5)
	set_item_shortcut(edit_popup,5,KEY_V,true)
	edit_popup.add_separator()
	edit_popup.add_item('Select All',7)
	set_item_shortcut(edit_popup,7,KEY_A,true)
	edit_popup.add_item('Clear',8)
	edit_popup.add_separator()
	edit_popup.add_item('Search In Google',10)
	edit_popup.add_item('Search In Bing(Microsoft)',11)
	edit_popup.add_item('Search In DuckDuckGo',12)
	edit_popup.add_separator()
	edit_popup.add_item('Insert Long Time Date',14)
	edit_popup.add_item('Insert Short Time Date',15)


func about_menu_items():
	var menu : PopupMenu = about_menu.get_popup()
	menu.add_item('Github Page',0)
	menu.add_item('Itch Page',1)
	menu.add_separator()
	menu.add_item('About Notepad Pro',3)
	set_item_shortcut(menu,3,KEY_F1)
	menu.id_pressed.connect(on_help_id_pressed)

func on_help_id_pressed(id):
	match id:
		3:%AboutDialog.popup_centered()

func file_menu_items():
	var menu = file_menu.get_popup() as PopupMenu
	menu.add_item('New Tab',0)
	set_item_shortcut(menu,0,KEY_N,true)
	menu.add_item('Duplicate Tab',1)
	set_item_shortcut(menu,1,KEY_D,true)
	menu.add_item('Open',2)
	set_item_shortcut(menu,2,KEY_O,true)
	menu.add_item('Save',3)
	set_item_shortcut(menu,3,KEY_S,true)
	menu.add_item('Save As...',4)
	set_item_shortcut(menu,4,KEY_S,true,true)
	menu.add_item('Rename Tab',5)
	set_item_shortcut(menu,5,KEY_R,true)
	menu.add_item('About File',6)
	menu.add_separator()
	menu.add_item('Close',8)
	set_item_shortcut(menu,8,KEY_W,true)
	menu.add_item('Close All',9)
	menu.add_separator()
	menu.add_item('Show Last Closed Tabs',11)
	menu.set_item_disabled(11,true)
	menu.add_item('Settings',12)
	menu.add_separator()
	menu.add_item("Quit",14)
	set_item_shortcut(menu,14,KEY_Q,true)
