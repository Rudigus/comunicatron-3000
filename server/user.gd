class_name User
extends RefCounted

var name: String
var latitude: float
var longitude: float
var is_online: bool
var server_port: int = -1
var network_id: int = -1

func _to_string() -> String:
	return "{\"name\":\"%s\",\"latitude\":%f,\"longitude\":%f,\"is_online\":%s,\"server_port\":%d,\"network_id\":%d}" % \
			[name, latitude, longitude, is_online, server_port, network_id]

static func from_dict(dict) -> User:
	var user = User.new()
	user.name = dict["name"]
	user.latitude = dict["latitude"]
	user.longitude = dict["longitude"]
	user.is_online = dict["is_online"]
	user.server_port = dict["server_port"]
	user.network_id = dict["network_id"]
	return user
