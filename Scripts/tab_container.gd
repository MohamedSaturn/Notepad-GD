extends TabContainer
class_name NPPTabContainer


func get_tab_path(tab:int):
	var curtab :NPPTextEdit = get_tab_control(tab)
	return curtab.path
