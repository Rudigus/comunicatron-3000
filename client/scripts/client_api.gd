class_name ClientAPI
extends Node

signal should_add_contact_entry(user: User)
signal should_update_contact_list(user_dict: Dictionary[int, User])

@rpc("any_peer", "call_remote", "reliable")
func get_user(user_json: String):
	get_user.rpc_id(1, str(Globals.local_user))

@rpc("authority", "call_remote", "reliable")
func update_contact_list(user_dict_json: String):
	var user_dict = JSON.parse_string(user_dict_json)
	var int_keyed_dict: Dictionary[int, User] = {}
	for key in user_dict.keys():
		int_keyed_dict[int(key)] = User.from_dict(user_dict[key])
	emit_signal("should_update_contact_list", int_keyed_dict)
