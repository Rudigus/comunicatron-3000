class_name Contact
extends PanelContainer

signal has_been_clicked(name: String)

var normal_color = Color.TRANSPARENT
var clicked_color = Color("565b6e")
var is_clicked = false
var user: User

func _ready():
	# Create a new StyleBoxFlat so we always have a background
	var style = StyleBoxFlat.new()
	style.bg_color = normal_color
	add_theme_stylebox_override("panel", style)

func _gui_input(event):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		flip_state()
		has_been_clicked.emit(self.name)

func flip_state():
	is_clicked = !is_clicked
	var style = get_theme_stylebox("panel") as StyleBoxFlat
	style.bg_color = clicked_color if is_clicked else normal_color
