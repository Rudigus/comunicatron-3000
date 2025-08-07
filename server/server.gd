extends Node

const SERVER_PORT = 2232
const rpc_node_name = "RPCNode"

var user_dict: Dictionary[int, User] = {}
var server_api: ServerAPI

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var node = ServerAPI.new()
	node.name = rpc_node_name
	add_child(node)
	server_api = node
	server_api.should_update_user.connect(_update_user)
	
	var server_peer = ENetMultiplayerPeer.new()
	server_peer.create_server(SERVER_PORT)
	
	multiplayer.multiplayer_peer = server_peer
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)

func get_user_dict_string():
	var user_dict_string = "{"
	for user_id in user_dict.keys():
		user_dict_string += "\"%d\":%s," % [user_id, str(user_dict[user_id])]
	user_dict_string += "}"
	return user_dict_string

func _on_peer_connected(id: int):
	if not user_dict.is_empty():
		server_api.update_contact_list.rpc(get_user_dict_string())
	server_api.get_user.rpc_id(id, "")

func _update_user(id: int, user: User):
	user_dict[id] = user
	server_api.update_contact_list.rpc(get_user_dict_string())

func _on_peer_disconnected(id: int):
	user_dict.erase(id)
	server_api.update_contact_list.rpc(get_user_dict_string())
