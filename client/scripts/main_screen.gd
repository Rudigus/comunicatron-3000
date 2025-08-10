extends CenterContainer

const SERVER_ADDRESS = "localhost"
const SERVER_PORT = 2232
const rpc_node_name = "RPCNode"

@onready var nome_usuario_label: Label = $VBoxContainer/NomeUsuarioLabel
@onready var latitude_input: FloatInput = $VBoxContainer/HBoxContainer2/VBoxContainer/LatitudeInput
@onready var longitude_input: FloatInput = $VBoxContainer/HBoxContainer2/VBoxContainer2/LongitudeInput
@onready var online_toggle: CheckButton = $VBoxContainer/HBoxContainer2/OnlineToggle
@onready var range_radius_input: SpinBox = $VBoxContainer/HBoxContainer2/VBoxContainer3/RangeRadiusInput
@onready var contact_list: VBoxContainer = $VBoxContainer/PanelContainer/MarginContainer/ContactList

const contact = preload("res://scenes/contact.tscn")

var range_radius: int = 0
var client_api: ClientAPI

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	nome_usuario_label.text = Globals.local_user.name
	latitude_input.text = str(Globals.local_user.latitude)
	longitude_input.text = str(Globals.local_user.longitude)
	online_toggle.set_pressed_no_signal(Globals.local_user.is_online)
	range_radius = range_radius_input.value
	
	latitude_input.text_submitted.connect(_user_did_change)
	longitude_input.text_submitted.connect(_user_did_change)
	online_toggle.toggled.connect(_user_did_change)
	range_radius_input.value_changed.connect(_user_did_change)
	
	var node = ClientAPI.new()
	node.name = rpc_node_name
	add_child(node)
	client_api = node
	client_api.should_add_contact_entry.connect(_add_contact_entry)
	client_api.should_update_contact_list.connect(_update_contact_list)
	
	var client_peer = ENetMultiplayerPeer.new()
	client_peer.create_client(SERVER_ADDRESS, SERVER_PORT)
	multiplayer.multiplayer_peer = client_peer

func _on_range_radius_input_value_changed(value: float) -> void:
	range_radius = range_radius_input.value

func _add_contact_entry(user: User):
	var node = contact.instantiate()
	node.get_node("Name").text = user.name
	if user.is_online:
		node.get_node("Status").text = "Online"
	else:
		node.get_node("Status").text = "Offline"
	contact_list.add_child(node)

func _user_did_change(argument):
	Globals.local_user.latitude = latitude_input.value
	Globals.local_user.longitude = longitude_input.value
	Globals.local_user.is_online = online_toggle.button_pressed
	client_api.get_user.rpc_id(1, str(Globals.local_user))

func _update_contact_list(user_dict: Dictionary[int, User]):
	for child in contact_list.get_children():
		contact_list.remove_child(child)
	for user_key in user_dict.keys():
		if user_key == multiplayer.get_unique_id():
			continue
		var user = user_dict[user_key]
		var users_distance = LocationHelper.haversine(Globals.local_user.latitude, 
				Globals.local_user.longitude, user.latitude, user.longitude)
		if users_distance <= range_radius:
			_add_contact_entry(user)
