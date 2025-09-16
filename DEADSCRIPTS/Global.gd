extends Node

@onready var __tab_container = %TabContainer

var always_on_top = false
var fullscreen = false
var is_sbar_vis = true

var last_current_line = -1


var askto_quit = false

var global_field_text : String


var hot_text = 'file was saved'
var FONT = 'Font:'
