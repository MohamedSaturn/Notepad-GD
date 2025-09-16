extends Node
class_name ThemeAdmin

@export var focus_style_box:StyleBoxFlat
@export var notifications_background :StyleBoxFlat
@export var notifications_fill :StyleBoxFlat
@export var preview_box :StyleBoxFlat 
@export var settings_panel :StyleBoxFlat 
@export var highlight_close_tab_btn:StyleBoxFlat
@export var global_theme :Theme

@onready var tabbar_advence: TabbarAdvance = %TabbarAdvence

func _ready() -> void:
	select_accent_color(DisplayServer.get_accent_color())
	%ColorPickerButton.color = DisplayServer.get_accent_color()
	set_window_corner_radius(5)

func select_accent_color(color:Color):
	
	var mc = color
	var color40 = Color(mc.r, mc.g, mc.b, 0.4)
	var color30 = Color(mc.r, mc.g, mc.b, 0.3)
	var color20 = Color(mc.r, mc.g, mc.b, 0.2)
	var color10 = Color(mc.r, mc.g, mc.b, 0.1)
	
	var light_color50 = color.lightened(0.5)
	var light_color25 = color.lightened(0.25)
	
	##PopupMenu
	global_theme.get_stylebox('hover','PopupMenu').bg_color = color20
	global_theme.set_color('font_hover_color','PopupMenu',light_color50)
	
	##advance tabbar
	var tabbar_theme : Theme =  tabbar_advence.theme
	tabbar_theme.get_stylebox('hover','Button').bg_color = color.darkened(0.7)
	tabbar_theme.get_stylebox('pressed','Button').bg_color = color.darkened(0.6)
	tabbar_theme.get_stylebox('hover_pressed','Button').bg_color = color.darkened(0.5)
	
	
	##TextEdit
	global_theme.set_color('selection_color','TextEdit',color20)
	global_theme.set_color('current_line_color','CodeEdit',color10.lightened(0.4))
	global_theme.set_color('line_number_color','CodeEdit',light_color25)
	
	## Button
	global_theme.get_stylebox('hover','Button').bg_color = color20
	global_theme.set_color('font_hover_color','Button',color.lightened(0.3))
	global_theme.set_color('icon_hover_color','Button',color.lightened(0.3))
	
	global_theme.get_stylebox('pressed','Button').bg_color = color30
	global_theme.set_color('font_pressed_color','Button',color)
	global_theme.set_color('icon_pressed_color','Button',color)
	
	global_theme.get_stylebox('hover_pressed','Button').bg_color = color40
	global_theme.set_color('font_hover_pressed_color','Button',color.lightened(0.2))
	global_theme.set_color('icon_hover_pressed_color','Button',color.lightened(0.2))
	
	##preview
	preview_box.bg_color = color20
	
	##Focus
	focus_style_box.border_color = color
	focus_style_box.bg_color = Color.TRANSPARENT
	focus_style_box.set_expand_margin_all(2)
	
	## LineEdit
	global_theme.set_color('selection_color','LineEdit',color40)
	
	## RichTextLabel
	global_theme.set_color('selection_color','RichTextLabel',color40)
	
	##ln:col
	%SelectedCharas.get_theme_stylebox("normal").bg_color = color20
	
	##tabbar
	global_theme.get_stylebox('tab_selected','TabContainer').bg_color = color40

#
#func change_all_url_colors(color:Color):
	#for node in get_tree().get_nodes_in_group("text_editors"):
		#if node is TextEdit:
			#var highlighter = node.syntax_highlighter as URLHighlighter
			#if highlighter:
				#highlighter.set_url_color(color)
#
func select_corner_radius(pixel:int):
	##Button
	global_theme.get_stylebox('focus','Button').set_corner_radius_all(pixel)
	global_theme.get_stylebox('hover','Button').set_corner_radius_all(pixel)
	global_theme.get_stylebox('pressed','Button').set_corner_radius_all(pixel)
	global_theme.get_stylebox('hover_pressed','Button').set_corner_radius_all(pixel)
	
	##Text edit
	global_theme.get_stylebox('normal','TextEdit').set_corner_radius_all(pixel)
	
	##Focus
	focus_style_box.set_corner_radius_all(pixel)
	
	##preview
	preview_box.set_corner_radius_all(pixel)
	
	##line edit
	global_theme.get_stylebox('focus','LineEdit').set_corner_radius_all(pixel)
	global_theme.get_stylebox('normal','LineEdit').set_corner_radius_all(pixel)
	
	##panel
	global_theme.get_stylebox('panel','PanelContainer').set_corner_radius_all(pixel)
	settings_panel.set_corner_radius_all(pixel)
	
	##advance tab button
	var tabbar_theme : Theme =  tabbar_advence.theme
	tabbar_theme.get_stylebox('normal','Button').set_corner_radius_all(pixel)
	tabbar_theme.get_stylebox('hover','Button').set_corner_radius_all(pixel)
	tabbar_theme.get_stylebox('pressed','Button').set_corner_radius_all(pixel)
	tabbar_theme.get_stylebox('hover_pressed','Button').set_corner_radius_all(pixel)
	
	##close tab button
	highlight_close_tab_btn.set_corner_radius_all(pixel)
	
	##Notifications
	notifications_background.set_corner_radius_all(pixel)
	notifications_fill.corner_radius_bottom_left = pixel
	notifications_fill.corner_radius_top_left = pixel

func set_window_corner_radius(pixel:int):
	##popup menu
	global_theme.get_stylebox('hover','PopupMenu').set_corner_radius_all(pixel)
	global_theme.get_stylebox('panel','PopupMenu').set_corner_radius_all(pixel)
	
	const TEXT_EDIT_PANEL_POPUP : StyleBoxFlat\
	 = preload("res://Asset/Resorce/ThemesStyleBox/TextEditPanelPopup.tres")
	
	TEXT_EDIT_PANEL_POPUP.set_corner_radius_all(pixel)
	
	##window
	global_theme.get_stylebox('embedded_border','Window').set_corner_radius_all(pixel)
	global_theme.get_stylebox('embedded_unfocused_border','Window').set_corner_radius_all(pixel)
	
	##Tooltip
	global_theme.get_stylebox('panel','TooltipPanel').set_corner_radius_all(pixel)

func select_spacing(space:int):
	global_theme.set_constant('margin_left','MarginContainer',space)
	global_theme.set_constant('margin_right','MarginContainer',space)
	global_theme.set_constant('margin_top','MarginContainer',space)
	global_theme.set_constant('margin_bottom','MarginContainer',space)
	global_theme.set_constant('separation','BoxContainer',space)
	global_theme.set_constant('h_separation','FlowContainer',space)
	global_theme.set_constant('v_separation','FlowContainer',space)

func get_accent_color():
	return %ColorPickerButton.color

func get_corner_radius():
	return global_theme.get_stylebox('panel','PanelContainer').corner_radius_top_left

func get_spacing():
	return global_theme.get_constant('margin_left','MarginContainer')
