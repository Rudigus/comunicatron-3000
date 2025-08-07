extends CenterContainer

@onready var name_input: LineEdit = $VBoxContainer/VBoxContainer2/VBoxContainer/NameInput
@onready var latitude_input: FloatInput = $VBoxContainer/VBoxContainer2/VBoxContainer2/LatitudeInput
@onready var longitude_input: FloatInput = $VBoxContainer/VBoxContainer2/VBoxContainer3/LongitudeInput
@onready var online_toggle: CheckButton = $VBoxContainer/VBoxContainer2/OnlineToggle

var main_screen = preload("res://scenes/main_screen.tscn")

func _on_button_pressed() -> void:
	var user = User.new()
	if name_input.text != "":
		user.name = name_input.text
	else:
		user.name = "Anônimo"
	user.latitude = latitude_input.value
	user.longitude = longitude_input.value
	user.is_online = online_toggle.button_pressed
	Globals.local_user = user
	get_tree().change_scene_to_packed(main_screen)
