extends CenterContainer

@onready var latitude_input: FloatInput = $VBoxContainer/HBoxContainer2/VBoxContainer/LatitudeInput
@onready var longitude_input: FloatInput = $VBoxContainer/HBoxContainer2/VBoxContainer2/LongitudeInput
@onready var online_toggle: CheckButton = $VBoxContainer/HBoxContainer2/OnlineToggle
@onready var range_radius_input: SpinBox = $VBoxContainer/HBoxContainer2/VBoxContainer3/RangeRadiusInput

var range_radius: int = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	latitude_input.text = str(Globals.local_user.latitude)
	longitude_input.text = str(Globals.local_user.longitude)
	online_toggle.set_pressed_no_signal(Globals.local_user.isOnline)

func _on_range_radius_input_value_changed(value: float) -> void:
	range_radius = range_radius_input.value
