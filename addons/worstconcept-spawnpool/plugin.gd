class_name WCSpawnPoolPlugin
extends Node
const projectsettings_prefix := "addons/wc_spawn_pool/"
static var max_waiting := 16

static func _static_init() -> void:
	if not ProjectSettings.has_setting(projectsettings_prefix+"max_waiting"):
		ProjectSettings.set_setting(projectsettings_prefix+"max_waiting", 16)
	ProjectSettings.set_initial_value(projectsettings_prefix+"max_waiting", 16)
	max_waiting = ProjectSettings.get_setting_with_override(projectsettings_prefix+"max_waiting")
