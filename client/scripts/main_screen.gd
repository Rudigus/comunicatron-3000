extends MarginContainer

const SERVER_ADDRESS = "localhost"
const SERVER_PORT = 2232
const rpc_node_name = "RPCNode"
const chat_rpc_node_name = "ChatRPC"

@onready var nome_usuario_label: Label = $CenterContainer/VBoxContainer/NomeUsuarioLabel
@onready var latitude_input: FloatInput = $CenterContainer/VBoxContainer/HBoxContainer2/VBoxContainer/LatitudeInput
@onready var longitude_input: FloatInput = $CenterContainer/VBoxContainer/HBoxContainer2/VBoxContainer2/LongitudeInput
@onready var online_toggle: CheckButton = $CenterContainer/VBoxContainer/HBoxContainer2/OnlineToggle
@onready var range_radius_input: SpinBox = $CenterContainer/VBoxContainer/HBoxContainer2/VBoxContainer3/RangeRadiusInput
@onready var contact_list: VBoxContainer = $CenterContainer/VBoxContainer/PanelContainer/MarginContainer/ContactList
@onready var open_chat_button: Button = $CenterContainer/VBoxContainer/OpenChatButton
@onready var chat: ChatRPC = $Chat

const contact = preload("res://scenes/contact.tscn")

var range_radius: int = 0
var client_api: ClientAPI
var chat_multiplayer: SceneMultiplayer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	nome_usuario_label.text = Globals.local_user.name
	latitude_input.text = str(Globals.local_user.latitude)
	longitude_input.text = str(Globals.local_user.longitude)
	online_toggle.set_pressed_no_signal(Globals.local_user.is_online)
	range_radius = range_radius_input.value
	chat.nome_dono = Globals.local_user.name
	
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
	# Hosting contact messaging server
	if chat_multiplayer == null:
		# Opening to handle other player's chat requests
		self.chat_multiplayer = SceneMultiplayer.new()
		var peer = ENetMultiplayerPeer.new()
		
		var server_created = false
		var port = SERVER_PORT
		while not server_created:
			port += 1
			var error = peer.create_server(port, 2)
			if error == 0:
				server_created = true
		
		self.chat_multiplayer.multiplayer_peer = peer
		Globals.local_user.server_port = port
		var path = "%s/Chat" % self.get_path()
		#chat_multiplayer.root_path = path
		#get_tree().set_multiplayer(chat_multiplayer, path)
		print("Usuário %s criou um servidor na porta %d" \
				% [Globals.local_user.name, port])
	# Connection to the "lobby" server
	var client_peer = ENetMultiplayerPeer.new()
	client_peer.create_client(SERVER_ADDRESS, SERVER_PORT)
	multiplayer.multiplayer_peer = client_peer
	Globals.local_user.network_id = multiplayer.get_unique_id()

func _on_range_radius_input_value_changed(value: float) -> void:
	range_radius = range_radius_input.value

func _add_contact_entry(id: int, user: User, distance: float):
	var node = contact.instantiate()
	node.get_node("HBoxContainer/Name").text = user.name
	if user.is_online:
		node.get_node("HBoxContainer/Status").text = "Online"
	else:
		node.get_node("HBoxContainer/Status").text = "Offline"
	node.set_current_distance(distance, range_radius)
	node.has_been_clicked.connect(contact_has_been_clicked)
	node.user = user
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
		_add_contact_entry(user_key, user, users_distance)

func contact_has_been_clicked(name: String):
	var contact = contact_list.get_node(name) as Contact
	if not contact.is_clicked or not contact.user.is_online \
			or not contact.is_reachable(range_radius):
		open_chat_button.disabled = true
	else:
		open_chat_button.disabled = false
	for child in contact_list.get_children():
		if child.name != name and child.is_clicked:
			child.flip_state()

func get_selected_contact() -> Contact:
	for child in contact_list.get_children():
		if child.is_clicked:
			return child
	return null

func _on_open_chat_button_pressed() -> void:
	if chat.visible:
		chat.visible = false
		chat.remover_todas_mensagens()
		#chat_multiplayer.multiplayer_peer.close()
		return
	var contact = get_selected_contact()
	
	#var peer = ENetMultiplayerPeer.new()
	#var error = peer.create_client(SERVER_ADDRESS, contact.user.server_port)
	#if error != 0:
		#print("Não foi possível se conectar ao contato %s na porta %d." % \
				#[contact.user.name, contact.user.server_port])
		#return
	#self.chat_multiplayer.multiplayer_peer = peer
	chat.id_destinatario = contact.user.network_id
	chat.recuperar_mensagens()
	chat.visible = true
