class_name LocationHelper
extends Object

static func haversine(lat1, lon1, lat2, lon2):
	var R = 6371000.0 # Radius of Earth in meters
	var phi1 = deg_to_rad(lat1)
	var phi2 = deg_to_rad(lat2)
	var delta_phi = deg_to_rad(lat2 - lat1)
	var delta_lambda = deg_to_rad(lon2 - lon1)

	var a = sin(delta_phi / 2.0) * sin(delta_phi / 2.0) + \
			cos(phi1) * cos(phi2) * \
			sin(delta_lambda / 2.0) * sin(delta_lambda / 2.0)
	var c = 2.0 * atan2(sqrt(a), sqrt(1.0 - a))

	return R * c # Distance in meters
