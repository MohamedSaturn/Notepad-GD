extends VBoxContainer

var app_name = ProjectSettings.get_setting("application/config/name")
var app_version = ProjectSettings.get_setting("application/config/version")
var always_on_top = ProjectSettings.get_setting("display/window/size/always_on_top")


func _ready() -> void:
	%AppNameLabel.text = app_name+" "+app_version
