class_name ServerAPI
extends Node

signal should_update_user(id: int, user: User)

@rpc("any_peer", "call_remote", "reliable")
func get_user(user_json: String):
	var user_dict = JSON.parse_string(user_json)
	emit_signal("should_update_user", multiplayer.get_remote_sender_id(), User.from_dict(user_dict))

@rpc("authority", "call_remote", "reliable")
func update_contact_list(user_dict_json: String):
	pass
