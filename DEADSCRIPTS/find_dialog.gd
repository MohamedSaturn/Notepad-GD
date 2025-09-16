extends PanelContainer


signal search_triggered(text: String)
signal replace_triggered(text: String, replacement: String)


@onready var search_line_edit = %FindInput
@onready var replace_line_edit = %ReplaceInput
@onready var find_next_btn = %FindNext
@onready var find_prev_btn = %FindPrevious
@onready var case_sensitive_btn = %CaseSensitive
@onready var whole_words_btn = %WholeWords
@onready var regex_btn = %Regex
@onready var selection_only_btn = %SelectionOnly
@onready var result_label = %ResultLabel
@onready var replace_btn = %Replace
@onready var replace_all_btn = %ReplaceAll
@onready var replace_bar_btn = %ShowRepBar
@onready var replace_bar = %ReplaceBar


var code_edit: CodeEdit
var search_text: String = ""
var current_match_index: int = -1
var matches: Array[Vector2i] = []
var no_match_color = Color.html('#ff6262')
var search_result_color := Color.html('#94cf5112')
var current_match_color := Color.html('#94cf5112') #94cf5126
var dark_main_color_36 :Color
var dark_main_color_66 :Color

func _ready() -> void:
	replace_bar.hide()
	result_label.text = ""
	
	# Configure toggle buttons 
	case_sensitive_btn.toggle_mode = true
	whole_words_btn.toggle_mode = true
	regex_btn.toggle_mode = true
	selection_only_btn.toggle_mode = true
	
	# Connect signals 
	search_line_edit.text_changed.connect(_on_search_text_changed)
	search_line_edit.text_submitted.connect(_on_find_next)
	replace_line_edit.text_submitted.connect(_on_replace_and_find)
	
	case_sensitive_btn.toggled.connect(_on_search_text_changed)
	whole_words_btn.toggled.connect(_on_search_text_changed)
	regex_btn.toggled.connect(_on_search_text_changed)
	selection_only_btn.toggled.connect(_on_search_text_changed)
	
	find_prev_btn.pressed.connect(_on_find_previous)
	find_next_btn.pressed.connect(_on_find_next)
	replace_btn.pressed.connect(_on_replace_current)
	replace_all_btn.pressed.connect(_on_replace_all_pressed)
	
	get_window().size_changed.connect(_on_size_changed)
	_on_size_changed()


func get_sep():
	return h_separator

func set_main_colors(color):
	dark_main_color_36 = color.darkened(0.36)
	dark_main_color_66 = color.darkened(0.66)
	
	get_theme_stylebox("panel").bg_color = dark_main_color_66
	get_theme_stylebox("panel").border_color = dark_main_color_36
	h_separator.modulate = dark_main_color_36.lightened(0.1)
	
	var dark_86 = color.darkened(0.73)
	search_line_edit.get_theme_stylebox("normal").bg_color = dark_86
	replace_line_edit.get_theme_stylebox("normal").bg_color = dark_86


func setup(code_edit_node: CodeEdit) -> void:
	code_edit_node.get_menu().remove_item(11)
	code_edit_node.get_menu().remove_item(12)
	code_edit_node.get_menu().remove_item(13)
	code_edit_node.text_changed.connect(_on_text_changed)


func _on_size_changed():
	var win_size = get_window().get_size_with_decorations()
	custom_minimum_size.x = win_size.x/3


#func _process(delta):
	#
	#%HSeparator.visible = replace_bar.visible
	#if result_label.text == "No matches" :
		#result_label.add_theme_color_override("font_color",no_match_color)
	#else :
		#result_label.add_theme_color_override("font_color",Color.WHITE)


func _input(event: InputEvent) -> void:
	if not visible:
		return
	elif event.is_action_pressed("find_next"): # F3
		_on_find_next()
	elif event.is_action_pressed("find_prev"): # Shift+F3
		_on_find_previous()
	elif event.is_action_pressed("show_replace"): # Ctrl+H
		show_replace_bar(!replace_bar.visible)


@onready var h_separator = %HSeparator

func show_replace_bar(show: bool = true) -> void:
	replace_bar.visible = show
	h_separator.visible = show

func _find_matches_in_text(text: String, from_column: int) -> Array:
	var matches = []
	var search = search_text
	
	if regex_btn.button_pressed:
		var regex = RegEx.new()
		if regex.compile(search) == OK:
			var result = regex.search(text, from_column)
			if result:
				matches.append(result.get_start())
	else:
		if !case_sensitive_btn.button_pressed:
			text = text.to_lower()
			search = search.to_lower()
		
		var pos = from_column
		while true:
			pos = text.find(search, pos)
			if pos == -1:
				break
				
			if whole_words_btn.button_pressed:
				var is_whole_word = true
				if pos > 0:
					var prev_char = text[pos - 1]
					if prev_char.is_alphanumeric() or prev_char == '_':
						is_whole_word = false
				if pos + search.length() < text.length():
					var next_char = text[pos + search.length()]
					if next_char.is_alphanumeric() or next_char == '_':
						is_whole_word = false
				if not is_whole_word:
					pos += 1
					continue
			
			matches.append(pos)
			pos += 1
	
	return matches

func _find_all_matches() -> Array[Vector2i]:
	matches.clear()
	if not code_edit or search_text.is_empty():
		return matches
	
	var from_line = 0
	var to_line = code_edit.get_line_count() - 1
	
	if selection_only_btn.button_pressed:
		from_line = code_edit.get_selection_from_line()
		to_line = code_edit.get_selection_to_line()
	
	for line in range(from_line, to_line + 1):
		var text = code_edit.get_line(line)
		var from_column = 0
		
		if selection_only_btn.button_pressed and line == from_line:
			from_column = code_edit.get_selection_from_column()
		
		var line_matches = _find_matches_in_text(text, from_column)
		for pos in line_matches:
			if selection_only_btn.button_pressed and line == to_line:
				if pos >= code_edit.get_selection_to_column():
					continue
			matches.append(Vector2i(line, pos))
	
	return matches

func _highlight_matches() -> void:
	if not code_edit:
		return
		
	# Clear existing highlights
	for line in range(code_edit.get_line_count()):
		code_edit.set_line_background_color(line, Color(0, 0, 0, 0))  # Reset background color
	
	# Highlight all matches
	for i in range(matches.size()):
		var match_pos = matches[i]
		var color = search_result_color
		if i == current_match_index:
			color = current_match_color
		code_edit.set_line_background_color(match_pos.x, color)


func _update_characters_search() -> void:
	matches = _find_all_matches()
	print(matches)
	current_match_index = -1
	
	if matches.size() > 0:
		result_label.text = str(matches.size()) + " match" + ("es" if matches.size() > 1 else "")
		_on_find_next()
	else:
		result_label.text = "No matches"
		if code_edit:
			code_edit.deselect()
	
	_highlight_matches()


func _on_search_text_changed(_text: String = "") -> void:
	search_text = search_line_edit.text
	_update_characters_search()

func _on_text_changed() -> void:
	_update_characters_search()

func _on_find_next() -> void:
	if matches.is_empty():
		return
		
	current_match_index += 1
	if current_match_index >= matches.size():
		current_match_index = 0
	
	var match_pos = matches[current_match_index]
	code_edit.select(match_pos.x, match_pos.y, match_pos.x, match_pos.y + search_text.length())
	code_edit.set_caret_line(match_pos.x)
	code_edit.set_caret_column(match_pos.y + search_text.length())
	
	_highlight_matches()
	result_label.text = str(current_match_index + 1) + "/" + str(matches.size())

func _on_find_previous() -> void:
	if matches.is_empty():
		return
		
	current_match_index -= 1
	if current_match_index < 0:
		current_match_index = matches.size() - 1
	
	var match_pos = matches[current_match_index]
	code_edit.select(match_pos.x, match_pos.y, match_pos.x, match_pos.y + search_text.length())
	code_edit.set_caret_line(match_pos.x)
	code_edit.set_caret_column(match_pos.y + search_text.length())
	
	_highlight_matches()
	result_label.text = str(current_match_index + 1) + "/" + str(matches.size())

func _on_replace_current() -> void:
	if matches.is_empty() or current_match_index < 0:
		return
		
	var match_pos = matches[current_match_index]
	code_edit.select(match_pos.x, match_pos.y, match_pos.x, match_pos.y + search_text.length())
	code_edit.insert_text_at_caret(replace_line_edit.text)
	_update_characters_search()  # Refresh matches after replace

func _on_replace_and_find() -> void:
	_on_replace_current()
	_on_find_next()

func _on_replace_all_pressed() -> void:
	if matches.is_empty():
		return
	
	code_edit.begin_complex_operation()
	var replaced = 0
	
	# Replace from last to first to maintain text positions
	for i in range(matches.size() - 1, -1, -1):
		var match_pos = matches[i]
		code_edit.select(match_pos.x, match_pos.y, match_pos.x, match_pos.y + search_text.length())
		code_edit.insert_text_at_caret(replace_line_edit.text)
		replaced += 1
	
	code_edit.end_complex_operation()
	
	if replaced > 0:
		result_label.text = str(replaced) + " replacement" + ("s" if replaced > 1 else "")
	
	_update_characters_search()  # Refresh matches after replace all


func _on_close_pressed():
	hide()


func _on_show_rep_bar_toggled(toggled_on):
	show_replace_bar(toggled_on)
