extends Control

const BG = Color("#111827")
const PANEL = Color("#1f2937")
const ACCENT = Color("#7c9cff")
const TEXT = Color("#f3f4f6")
const MUTED = Color("#9ca3af")
const PROLOG_IMAGE = "res://assets/prolog/Gemini_Generated_Image_mn12xemn12xemn12.jpeg"

var nama_input: LineEdit
var gender_choice := "Laki-laki"
var status_label: Label
var typing_label: Label
var prolog_text := "Kamu telah pindah ke sebuah desa kecil.\n\nDi tempat yang baru ini, kamu akan memulai kehidupan baru, bertemu orang-orang, dan menentukan jalan hidupmu sendiri."
var revealed := 0
var typing_speed := 35.0
var typing_accum := 0.0
var typing_done := false

func _ready():
	build_creation_screen()

func _process(delta):
	if typing_label and not typing_done:
		typing_accum += delta
		var target = int(typing_accum * typing_speed)
		if target > revealed:
			revealed = min(target, prolog_text.length())
			typing_label.text = prolog_text.substr(0, revealed)
			if revealed >= prolog_text.length():
				typing_done = true

func build_creation_screen():
	clear_screen()
	var root = VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 24)
	root.add_theme_constant_override("margin_left", 40)
	root.add_theme_constant_override("margin_right", 40)
	root.add_theme_constant_override("margin_top", 48)
	root.add_theme_constant_override("margin_bottom", 48)
	add_child(root)
	var title = Label.new()
	title.text = "KOI LIFE"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 38)
	title.add_theme_color_override("font_color", ACCENT)
	root.add_child(title)
	var subtitle = Label.new()
	subtitle.text = "Buat karakter baru"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 24)
	root.add_child(subtitle)
	var panel = PanelContainer.new()
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", panel_style(PANEL, 24))
	root.add_child(panel)
	var form = VBoxContainer.new()
	form.add_theme_constant_override("separation", 18)
	panel.add_child(form)
	var name_label = Label.new()
	name_label.text = "Nama karakter"
	name_label.add_theme_font_size_override("font_size", 20)
	form.add_child(name_label)
	nama_input = LineEdit.new()
	nama_input.placeholder_text = "Masukkan nama..."
	nama_input.custom_minimum_size.y = 64
	nama_input.add_theme_font_size_override("font_size", 22)
	form.add_child(nama_input)
	var gender_label = Label.new()
	gender_label.text = "Jenis kelamin"
	gender_label.add_theme_font_size_override("font_size", 20)
	form.add_child(gender_label)
	var genders = HBoxContainer.new()
	genders.add_theme_constant_override("separation", 12)
	form.add_child(genders)
	var male = Button.new()
	male.text = "Laki-laki"
	male.custom_minimum_size = Vector2(0, 64)
	male.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	male.add_theme_font_size_override("font_size", 20)
	genders.add_child(male)
	var female = Button.new()
	female.text = "Perempuan"
	female.custom_minimum_size = Vector2(0, 64)
	female.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	female.add_theme_font_size_override("font_size", 20)
	genders.add_child(female)
	male.pressed.connect(func(): set_gender("Laki-laki", male, female))
	female.pressed.connect(func(): set_gender("Perempuan", male, female))
	set_gender("Laki-laki", male, female)
	status_label = Label.new()
	status_label.text = ""
	status_label.add_theme_color_override("font_color", Color("#fca5a5"))
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	form.add_child(status_label)
	var create_button = Button.new()
	create_button.text = "Buat Karakter"
	create_button.custom_minimum_size.y = 72
	create_button.add_theme_font_size_override("font_size", 24)
	create_button.add_theme_stylebox_override("normal", panel_style(ACCENT, 16))
	create_button.add_theme_stylebox_override("hover", panel_style(Color("#93b0ff"), 16))
	create_button.pressed.connect(create_character)
	root.add_child(create_button)
	var foot = Label.new()
	foot.text = "Perjalanan hidupmu dimulai di sini."
	foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	foot.add_theme_color_override("font_color", MUTED)
	root.add_child(foot)

func set_gender(value: String, male: Button, female: Button):
	gender_choice = value
	male.add_theme_stylebox_override("normal", panel_style(ACCENT if value == "Laki-laki" else PANEL, 14))
	female.add_theme_stylebox_override("normal", panel_style(ACCENT if value == "Perempuan" else PANEL, 14))

func create_character():
	var n = nama_input.text.strip_edges()
	if n.is_empty():
		status_label.text = "Nama karakter belum diisi."
		return
	show_prolog(n, gender_choice)

func show_prolog(n: String, g: String):
	clear_screen()
	revealed = 0
	typing_accum = 0.0
	typing_done = false
	var root = VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 20)
	root.add_theme_constant_override("margin_left", 28)
	root.add_theme_constant_override("margin_right", 28)
	root.add_theme_constant_override("margin_top", 30)
	root.add_theme_constant_override("margin_bottom", 30)
	add_child(root)
	var image = TextureRect.new()
	image.custom_minimum_size = Vector2(0, 420)
	image.size_flags_vertical = Control.SIZE_EXPAND_FILL
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if ResourceLoader.exists(PROLOG_IMAGE):
		image.texture = load(PROLOG_IMAGE)
	root.add_child(image)
	var story_panel = PanelContainer.new()
	story_panel.add_theme_stylebox_override("panel", panel_style(PANEL, 18))
	root.add_child(story_panel)
	var story_box = VBoxContainer.new()
	story_box.add_theme_constant_override("separation", 14)
	story_panel.add_child(story_box)
	var heading = Label.new()
	heading.text = "Kehidupan Baru"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 26)
	heading.add_theme_color_override("font_color", ACCENT)
	story_box.add_child(heading)
	typing_label = Label.new()
	typing_label.text = ""
	typing_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	typing_label.add_theme_font_size_override("font_size", 20)
	typing_label.custom_minimum_size.y = 140
	story_box.add_child(typing_label)
	var prompt = Label.new()
	prompt.text = "Klik layar untuk melanjutkan"
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.add_theme_color_override("font_color", MUTED)
	root.add_child(prompt)
	var continue_button = Button.new()
	continue_button.text = "Lanjutkan"
	continue_button.custom_minimum_size.y = 68
	continue_button.add_theme_font_size_override("font_size", 22)
	continue_button.pressed.connect(func():
		if not typing_done:
			revealed = prolog_text.length()
			typing_label.text = prolog_text
			typing_done = true
		else:
			show_main_menu(n, g)
	)
	root.add_child(continue_button)

func show_main_menu(n: String, g: String):
	clear_screen()
	var root = VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 24)
	root.add_theme_constant_override("margin_left", 40)
	root.add_theme_constant_override("margin_right", 40)
	root.add_theme_constant_override("margin_top", 60)
	root.add_theme_constant_override("margin_bottom", 60)
	add_child(root)
	var title = Label.new()
	title.text = "KOI LIFE"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 38)
	title.add_theme_color_override("font_color", ACCENT)
	root.add_child(title)
	var welcome = Label.new()
	welcome.text = "Selamat datang, " + n + "!\nDesa barumu menanti."
	welcome.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	welcome.add_theme_font_size_override("font_size", 24)
	root.add_child(welcome)
	var spacer = Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(spacer)
	var menu_label = Label.new()
	menu_label.text = "MENU UTAMA"
	menu_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	menu_label.add_theme_font_size_override("font_size", 28)
	root.add_child(menu_label)
	var start_button = Button.new()
	start_button.text = "Mulai Kehidupan"
	start_button.custom_minimum_size.y = 80
	start_button.add_theme_font_size_override("font_size", 24)
	root.add_child(start_button)
	var profile = Label.new()
	profile.text = "Nama: " + n + "\nJenis kelamin: " + g
	profile.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	profile.add_theme_font_size_override("font_size", 18)
	root.add_child(profile)

func clear_screen():
	for child in get_children():
		child.queue_free()
	var bg = ColorRect.new()
	bg.color = BG
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	bg.move_to_front()

func panel_style(color: Color, radius: int) -> StyleBoxFlat:
	var s = StyleBoxFlat.new()
	s.bg_color = color
	s.corner_radius_top_left = radius
	s.corner_radius_top_right = radius
	s.corner_radius_bottom_left = radius
	s.corner_radius_bottom_right = radius
	s.content_margin_left = 24
	s.content_margin_right = 24
	s.content_margin_top = 24
	s.content_margin_bottom = 24
	return s
