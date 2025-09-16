extends VBoxContainer


func create_new_notificator(Text,Path):
	var notificator = preload("res://scenes/notificator.tscn")
	
	notificator.path = Path
	notificator.text = Text
	add_child(notificator)
