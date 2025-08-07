class_name User
extends RefCounted

var name: String
var latitude: float
var longitude: float
var is_online: bool

func _to_string() -> String:
	return "{\"name\":\"%s\",\"latitude\":%f,\"longitude\":%f,\"is_online\":%s}" % \
			[name, latitude, longitude, is_online]

static func from_dict(dict) -> User:
	var user = User.new()
	user.name = dict["name"]
	user.latitude = dict["latitude"]
	user.longitude = dict["longitude"]
	user.is_online = dict["is_online"]
	return user
