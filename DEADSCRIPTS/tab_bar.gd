extends TabBar

@onready var new_rename_dialog = %"rename tab"
@onready var rename = %rename


func rename_dia():
	new_rename_dialog.popup(get_tab_rect(current_tab))
	new_rename_dialog.position.y += 33
	new_rename_dialog.position.x += 38
	rename.text = get_tab_title(current_tab)
	rename.select_all()
	rename.grab_focus()

func _on_tab_bar_gui_input(event):
	# Check if the event is a mouse button event
	if event is InputEventMouseButton:
		var mouse_event = event as InputEventMouseButton
		
		# Check for left mouse button double-click
		if mouse_event.button_index == MOUSE_BUTTON_LEFT and mouse_event.double_click:
			# Get the tab index that was double-clicked
			var tab_index = get_tab_at_point(mouse_event.position)
			
			# Only print 'hi' if a valid tab was double-clicked
			if tab_index != -1:
				rename_dia()
				# Optionally, you can add more actions here
				# For example:
				# print("Double-clicked tab index: ", tab_index)


func get_tab_at_point(point: Vector2) -> int:
	# Calculate tab rects based on configuration
	for i in range(tabs.size()):
		var tab_rect = Rect2(
			i * (tab_width + tab_spacing),  # X position
			0,  # Y position (at the top)
			tab_width,  # Width
			tab_height  # Height
		)
		
		# Check if the point is inside the tab rect
		if tab_rect.has_point(point):
			return i
	
	return -1  # No tab found

func _on_rename_gui_input(event):
	pass # Replace with function body.
