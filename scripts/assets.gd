extends RefCounted
## Load source assets when running a fresh checkout, without requiring editor import.
## Exported games fall back to Godot's imported resources.
static func texture(path:String) -> Texture2D:
	if imported_available(path):
		var imported=ResourceLoader.load(path) as Texture2D
		if imported!=null:return imported
	if FileAccess.file_exists(path):
		var data=FileAccess.get_file_as_bytes(path)
		var img=Image.new()
		var error=img.load_webp_from_buffer(data) if path.get_extension()=="webp" else img.load_png_from_buffer(data)
		if error==OK and not img.is_empty():return ImageTexture.create_from_image(img)
	push_warning("Odyssey: textura no disponible: "+path)
	return null

static func song(path:String) -> AudioStreamOggVorbis:
	# Prefer updated source so a stale editor cache cannot replay an obsolete soundtrack.
	if FileAccess.file_exists(path):
		var stream=AudioStreamOggVorbis.load_from_file(path)
		if stream!=null:return stream
	if imported_available(path):
		var imported=ResourceLoader.load(path) as AudioStreamOggVorbis
		if imported!=null:return imported
	push_warning("Odyssey: pista no disponible: "+path)
	return null

static func imported_available(path:String) -> bool:
	var meta=ConfigFile.new()
	if meta.load(path+".import")==OK:
		var imported=str(meta.get_value("remap","path",""))
		return not imported.is_empty() and FileAccess.file_exists(imported)
	# In an exported pack, Godot remaps res:// to the packaged resource.
	return not FileAccess.file_exists(path) and ResourceLoader.exists(path)
