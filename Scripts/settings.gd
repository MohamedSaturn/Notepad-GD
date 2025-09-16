extends Window
class_name Prefrences

@onready var settings_tab_container: TabContainer = %SettingsTabContainer
@onready var item_list_settings: ItemList = %ItemListSettings
@onready var tab_container: NPPTabContainer = %TabContainer

@export var text_edit : PackedScene
@export var global_theme : Theme

func _ready() -> void:
	select_tab(0)

func _process(delta: float) -> void:
	var current_tab : NPPTextEdit = tab_container.get_current_tab_control()
	current_tab.minimap_draw = %MiniMapBtn.button_pressed
	current_tab.minimap_width = %MiniMapWith.value
	current_tab.gutters_draw_line_numbers = %HideLineNumber.button_pressed
	current_tab.drag_and_drop_selection_enabled = %DragAndDropBtn.button_pressed
	current_tab.scroll_v_scroll_speed = %ScroolVerticalSpeed.value
	current_tab.scroll_smooth = %SmoothScroolBtn.button_pressed
	current_tab.placeholder_text = %PlaceholderText.text

func select_tab(tab:int):
	settings_tab_container.current_tab = tab

func _on_item_list_settings_item_selected(index: int) -> void:
	select_tab(index)

func _on_close_requested() -> void:
	hide()

func _on_setting_btn_pressed() -> void:
	popup()

@onready var actionbar_container: = %ActionBarBoxContainer

func _on_check_box_toggled(toggled_on: bool) -> void:
	%TopContainer.vertical = toggled_on
	actionbar_container.vertical = !toggled_on
	for child in actionbar_container.get_children():
		if child.is_in_group('vsep'):
			child.visible = toggled_on
		elif child.is_in_group('hsep'):
			child.visible = !toggled_on

func _on_hide_actions_bar_toggled(toggled_on: bool) -> void:
	%ActbarHiderPref.visible = toggled_on

func _on_hide_status_bar_toggled(toggled_on: bool) -> void:
	%StatsbarHiderPref.visible = toggled_on

func _on_actions_label_mouse_entered() -> void:
	%PreviewActionsBar.show()

func _on_actions_label_mouse_exited() -> void:
	%PreviewActionsBar.hide()

func _on_stats_label_mouse_entered() -> void:
	%PreviewStatsBar.show()

func _on_stats_label_mouse_exited() -> void:
	%PreviewStatsBar.hide()

@onready var theme_admin: ThemeAdmin = %ThemeAdmin

func _on_color_picker_button_popup_closed() -> void:
	var color = %ColorPickerButton.color
	theme_admin.select_accent_color(color)

func _on_use_win_colors_pressed() -> void:
	var win_accent_color :Color = DisplayServer.get_accent_color()
	set_new_color(win_accent_color)

func set_new_color(color:Color):
	%ColorPickerButton.color = color
	theme_admin.select_accent_color(color)

func _on_spin_box_value_changed(value: float) -> void:
	theme_admin.select_corner_radius(value)


func _on_spacing_value_changed(value: float) -> void:
	theme_admin.select_spacing(value)

@onready var addtab_btn: Button = %AddtabBtn

func _on_vertical_tab_toggled(toggled_on: bool) -> void:
	%VBoxContainer.vertical = !toggled_on
	%TabbarAdvence.vertical = toggled_on
	if toggled_on == true:
		addtab_btn.text = 'Add Tab'
	else :
		addtab_btn.text = ''


func _on_show_add_tab_btn_toggled(toggled_on: bool) -> void:
	addtab_btn.visible = toggled_on


func _on_general_tab_pressed() -> void:
	select_tab(0)


func _on_theme_tab_pressed() -> void:
	select_tab(1)


func _on_text_edit_tab_pressed() -> void:
	select_tab(2)


func _on_windw_corner_radius_value_changed(value: float) -> void:
	theme_admin.set_window_corner_radius(value)


func _on_app_font_size_value_changed(value: float) -> void:
	$"../..".theme.default_font_size = value


func _on_notifications_tab_pressed() -> void:
	select_tab(3)

func _on_disable_notifi_toggled(toggled_on: bool) -> void:
	%NotificationsBox.visible = toggled_on

func _on_preview_notifi_pressed() -> void:
	%NotificationsManager.add_notification('[b][u]This is preview')

func _on_right_bottom_pressed() -> void:
	%NotificationsPlace.show()

func _on_right_top_pressed() -> void:
	%NotificationsPlace.hide()

func _on_notifi_speed_scale_value_changed(value: float) -> void:
	%NotificationsManager.hide_speed_scale = value

func _on_color_label_mouse_entered() -> void:
	%NotifiPreview.show()

func _on_color_label_mouse_exited() -> void:
	%NotifiPreview.hide()

func _on_shose_rand_color_pressed() -> void:
	var H = randf_range(0.0, 1)
	var S = randf_range(0.15, 0.85)
	var V = randf_range(0.75, 1)
	var random_color = Color.from_hsv(H,S,V)
	set_new_color(random_color)
