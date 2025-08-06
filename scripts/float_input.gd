class_name FloatInput
extends LineEdit

@export var min_value: float = 0
@export var max_value: float = 100
@export var default_value: float = 0
var value: float = 0.0 # export as needed

func _ready() -> void:
	self.value = default_value
	_on_LineEdit_text_submitted(str(default_value))
	self.text_submitted.connect(_on_LineEdit_text_submitted)
	self.focus_exited.connect(_on_focus_exited)

func _on_LineEdit_text_submitted(new_text: String) -> void: # "text_changed" signal handler
	if new_text.is_valid_float():
		var new_value = float(new_text)
		if new_value < min_value:
			value = min_value
		elif new_value > max_value:
			value = max_value
		else:
			value = new_value
	self.text = "%.5f" % value

func _on_focus_exited():
	_on_LineEdit_text_submitted(self.text)
