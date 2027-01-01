extends ColorRect

signal closed
const PAGES = [
	"¿Te estás divirtiendo?",
	"...",
	"Sí, tú.\nEl que está detrás de la pantalla.",
	"¿Realmente pensaste que nadie se daría cuenta?",
	"Esta copia de Odyssey in Arch no ha podido ser verificada.",
	"Detrás de cada nivel, cada personaje y cada aventura hay personas que dedicaron su tiempo a crearlos.",
	"Y ahora estamos aquí.",
	"...",
	"Me hubiera gustado conocerte en mejores circunstancias.",
	"Consigue una copia oficial.",
	"Quizás entonces podamos volver a jugar.",
	"Adiós, jugador."
]
var page := -1
var elapsed := 0.0
var backdrop := TextureRect.new()
var eyes := TextureRect.new()
var words := Label.new()
var prompt := Label.new()
var tick := AudioStreamPlayer.new()
var impact := AudioStreamPlayer.new()
var hum := AudioStreamPlayer.new()
var muted := false

# Original non-musical effects: relay click, resonant metal and ventilation noise.
func effect(player: AudioStreamPlayer, kind: int, seconds: float, db: float):
	var sound := AudioStreamWAV.new()
	sound.format = AudioStreamWAV.FORMAT_16_BITS
	sound.mix_rate = 22050
	var samples := int(seconds * sound.mix_rate)
	var bytes := PackedByteArray()
	bytes.resize(samples * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 734 + kind
	var low := 0.0
	for i in samples:
		var t := float(i) / sound.mix_rate
		var noise := rng.randf_range(-1.0,1.0)
		low = lerpf(low,noise,0.032)
		var value := noise * exp(-155.0*t)
		if kind == 1:
			value = (0.45*sin(TAU*(98*t-14*t*t))+0.24*sin(2317*t)+0.3*noise*exp(-20*t))*exp(-3.3*t)
		elif kind == 2:
			value = (low*2.0+0.17*sin(TAU*51*t))*(0.6-0.4*cos(TAU*t/seconds))
		bytes.encode_s16(i*2,int(clampf(value,-1,1)*32000))
	sound.data = bytes
	if kind == 2:
		sound.loop_mode = AudioStreamWAV.LOOP_FORWARD
		sound.loop_end = samples
	player.stream = sound
	player.volume_db = db
	add_child(player)

func _ready():
	size = Vector2(960,540)
	color = Color.BLACK
	backdrop.texture = preload("res://scripts/assets.gd").texture("res://assets/gopher.webp")
	backdrop.size = size
	backdrop.modulate.a = 0
	add_child(backdrop)
	if backdrop.texture:
		var crop := AtlasTexture.new()
		crop.atlas = backdrop.texture
		crop.region = Rect2(578,197,204,35)
		eyes.texture = crop
		eyes.position = crop.region.position
		eyes.modulate.a = 0
		add_child(eyes)
	for label in [words,prompt]:
		add_child(label)
		label.add_theme_color_override("font_shadow_color",Color.BLACK)
	words.position = Vector2(38,124)
	words.size = Vector2(353,300)
	words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	words.add_theme_font_size_override("font_size",28)
	prompt.position = Vector2(32,490)
	prompt.add_theme_font_size_override("font_size",20)
	effect(tick,0,0.04,-22)
	effect(impact,1,1.8,-12)
	effect(hum,2,3.0,-15)
	update_prompt()

func update_prompt():
	var action := "Avanzar" if page < PAGES.size() else "Volver"
	prompt.text = "VISTA PREVIA   ·   Enter/A: %s   ·   Esc/B: Salir   ·   M: %s" % [action,"Activar sonido" if muted else "Silenciar"]

func advance():
	elapsed = 0
	page += 1
	if page > PAGES.size():
		closed.emit()
		return
	if page == 0:
		hum.play()
	if page in [0,4,11,12]:
		impact.play()
	words.text = PAGES[page] if page < PAGES.size() else "ERROR 0x0000A7\nCOPIA NO VERIFICADA"
	words.modulate = Color("#ff5858") if page >= PAGES.size()-1 else Color.WHITE
	words.visible_characters = 0
	update_prompt()

func _process(delta):
	elapsed += delta
	if page < 0:
		if elapsed >= 3: advance()
		return
	if page == PAGES.size():
		backdrop.modulate.a = maxf(0,1-elapsed/1.8)
		eyes.modulate.a = clampf(3.2-elapsed,0,1)
		words.visible_characters = -1
		return
	backdrop.modulate.a = 1
	var pace := 0.38 if words.text == "..." else 0.056
	var count := words.get_total_character_count()
	var shown := mini(count,int(elapsed/pace))
	if shown > words.visible_characters and shown % 2 == 1:
		tick.play()
	words.visible_characters = shown
	if elapsed >= count*pace + 2.2:
		advance()

func _input(event):
	if not event.is_pressed() or event.is_echo(): return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		closed.emit()
	elif event is InputEventKey and event.keycode == KEY_M:
		muted = not muted
		for player in [tick,impact,hum]:
			player.volume_db += -80 if muted else 80
		update_prompt()
	elif event.is_action_pressed("ui_accept") or (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT):
		get_viewport().set_input_as_handled()
		if page >= 0 and page < PAGES.size() and words.visible_characters < words.get_total_character_count():
			elapsed = words.get_total_character_count() * (0.38 if words.text == "..." else 0.056)
			words.visible_characters = words.get_total_character_count()
		else:
			advance()
