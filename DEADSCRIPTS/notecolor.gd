extends SyntaxHighlighter

var regex = RegEx.new()

func _init():
	regex.compile("<[^>]+>")

func _get_line_syntax_highlighting(line: int) -> Dictionary:
	var highlights = {}
	var text = get_text_edit().get_line(line)
	
	for result in regex.search_all(text):
		var start = result.get_start()
		var end = result.get_end()
		highlights[start] = create_highlight(start, end)
	return highlights


func create_highlight(start: int, end: int) -> Dictionary:
	return {
		"type": 0,  # You can define different types for different highlight styles
		"start": start,
		"end": end,
		"color": Color(0.837, 0.811, 0.979),  # Change this to your desired highlight color
	}
