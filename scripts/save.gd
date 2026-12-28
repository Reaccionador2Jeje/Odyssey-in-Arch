extends RefCounted
const PATH = "user://odyssey_save.json"
static func write(data: Dictionary, path: String = PATH) -> bool:
	var file = FileAccess.open(path+".tmp",FileAccess.WRITE)
	if not file: return false
	file.store_string(JSON.stringify(data))
	file.close()
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(path+".tmp"),ProjectSettings.globalize_path(path))==OK
static func read(path: String = PATH) -> Dictionary:
	if not FileAccess.file_exists(path): return {}
	var result = JSON.parse_string(FileAccess.get_file_as_string(path))
	if typeof(result)!=TYPE_DICTIONARY: return {}
	if not (int(result.get("version",0)) in [1,2,3,4,5,6,7]): return {}
	return result
