class_name User
extends RefCounted

var name: String
var latitude: float
var longitude: float
var is_online: bool
var server_port: int = -1

func _to_string() -> String:
	return "{\"name\":\"%s\",\"latitude\":%f,\"longitude\":%f,\"is_online\":%s,\"server_port\":%d}" % \
			[name, latitude, longitude, is_online, server_port]

static func from_dict(dict) -> User:
	var user = User.new()
	user.name = dict["name"]
	user.latitude = dict["latitude"]
	user.longitude = dict["longitude"]
	user.is_online = dict["is_online"]
	user.server_port = dict["server_port"]
	return user
