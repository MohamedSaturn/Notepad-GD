extends PanelContainer
class_name ActionsBar

@onready var root: NPPRoot = $"../../../../../../../.."
@onready var tabbar_advence: TabbarAdvance = %TabbarAdvence
@onready var tabcontainer: TabContainer = %TabContainer
@onready var open_btn: Button = %OpenBtn
@onready var save_btn: Button = %SaveBtn
@onready var save_as_btn: Button = %SaveAsBtn
@onready var save_all_btn: Button = %SaveAllBtn
@onready var rename_btn: Button = %RenameBtn
@onready var gotoline_btn: Button = %GotolineBtn
@onready var cut_btn: Button = %CutBtn
@onready var copy_btn: Button = %CopyBtn
@onready var paste_btn: Button = %PasteBtn
@onready var zoom_in_btn: Button = %ZoomInBtn
@onready var zoom_out_btn: Button = %ZoomOutBtn
@onready var reset_zoom_btn: Button = %ResetZoomBtn
@onready var undo_btn: Button = %UndoBtn
@onready var redo_btn: Button = %RedoBtn

var current_tab_controle :NPPTextEdit
var is_focus_mode = false

func _process(delta: float) -> void:
	current_tab_controle = tabcontainer.get_current_tab_control()
	if current_tab_controle:
		undo_btn.disabled = !current_tab_controle.has_undo()
		redo_btn.disabled = !current_tab_controle.has_redo()

func _on_open_btn_pressed() -> void:
	root.open_file()

func _on_save_btn_pressed() -> void:
	root.save_file(tabcontainer.current_tab)

func _on_save_as_btn_pressed() -> void:
	root.save_as_file()

func _on_save_all_btn_pressed() -> void:
	root.save_all_files()

func _on_rename_btn_pressed() -> void:
	root.open_rename_dialog()

func _on_gotoline_btn_pressed() -> void:
	root.open_goto_dialog()

func _on_cut_btn_pressed() -> void:
	var curtab : NPPTextEdit = tabcontainer.get_current_tab_control()
	curtab.cut()

func _on_copy_btn_pressed() -> void:
	var curtab : NPPTextEdit = tabcontainer.get_current_tab_control()
	curtab.copy()

func _on_paste_btn_pressed() -> void:
	var curtab : NPPTextEdit = tabcontainer.get_current_tab_control()
	curtab.paste()

func _on_zoom_in_btn_pressed() -> void:
	root.zoom_in()

func _on_zoom_out_btn_pressed() -> void:
	root.zoom_out()

func _on_reset_zoom_btn_pressed() -> void:
	root.reset_zoom()

func _on_undo_btn_pressed() -> void:
	if current_tab_controle:
		current_tab_controle.undo()

func _on_redo_btn_pressed() -> void:
	if current_tab_controle:
		current_tab_controle.redo()

func _on_prefrences_btn_pressed() -> void:
	%Prefrences.popup()


func _on_about_btn_2_pressed() -> void:
	%AboutDialog.popup()

@onready var sidebar: ActionsBar = $"."
@onready var down_bar: PanelContainer = %StatusBar
@onready var theme_admin: ThemeAdmin = %ThemeAdmin

var def_sepa_and_marg : int = 6
var def_corner_radius : int = 7


func toggle_focus_mode(toggled_on):
	var view_popup:PopupMenu = %ViewMenu.get_popup()
	if toggled_on == true:
		view_popup.set_item_text(7,'Disable Focus Mode')
		%FocusModeBtn.button_pressed = true
		is_focus_mode = true
		def_corner_radius = theme_admin.get_corner_radius()
		def_sepa_and_marg = theme_admin.get_spacing()
		%ActionsBar.hide()
		%DownBar.hide()
		tabbar_advence.hide()
		var text_panel :StyleBoxFlat = root.theme.get_stylebox('normal','TextEdit')
		const margin : int = 0
		const separation : int = 0
		const corner_radius : int = 0
		text_panel.set_corner_radius_all(corner_radius)
		%MainMarginContainer.add_theme_constant_override("margin_bottom",margin)
		%MainMarginContainer.add_theme_constant_override("margin_top",margin)
		%MainMarginContainer.add_theme_constant_override("margin_right",margin)
		%MainMarginContainer.add_theme_constant_override("margin_left",margin)
		%MainVBox.add_theme_constant_override("separation",separation)
	else :
		view_popup.set_item_text(7,'Enable Focus Mode')
		%FocusModeBtn.button_pressed = false
		is_focus_mode = false
		%ActionsBar.show()
		%DownBar.show()
		tabbar_advence.show()
		var text_panel :StyleBoxFlat = root.theme.get_stylebox('normal','TextEdit')
		text_panel.set_corner_radius_all(def_corner_radius)
		%MainMarginContainer.add_theme_constant_override("margin_bottom",def_sepa_and_marg)
		%MainMarginContainer.add_theme_constant_override("margin_top",def_sepa_and_marg)
		%MainMarginContainer.add_theme_constant_override("margin_right",def_sepa_and_marg)
		%MainMarginContainer.add_theme_constant_override("margin_left",def_sepa_and_marg)
		%MainVBox.add_theme_constant_override("separation",def_sepa_and_marg)

func _on_focus_mode_btn_toggled(toggled_on: bool) -> void:
	toggle_focus_mode(toggled_on)

func _on_goto_btn_pressed() -> void:
	var current_tab :NPPTextEdit = tabcontainer.get_current_tab_control()
	current_tab.popup_go_to_dialog()
