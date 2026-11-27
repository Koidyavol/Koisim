extends Control

const BG = Color("#111827")
const PANEL = Color("#1f2937")
const ACCENT = Color("#7c9cff")
const TEXT = Color("#f3f4f6")
const MUTED = Color("#9ca3af")

var nama_input: LineEdit
var gender_choice := "Laki-laki"
var status_label: Label

func _ready():
	build_creation_screen()

func build_creation_screen():
	clear_screen()
	var root = VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 24)
	root.add_theme_color_override("font_color", TEXT)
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
	male.pressed.connect(func(): set_gender("Laki-laki", male, female))
	genders.add_child(male)
	var female = Button.new()
	female.text = "Perempuan"
	female.custom_minimum_size = Vector2(0, 64)
	female.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	female.add_theme_font_size_override("font_size", 20)
	female.pressed.connect(func(): set_gender("Perempuan", male, female))
	genders.add_child(female)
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
	create_button.add_theme_color_override("font_color", TEXT)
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
	show_summary(n, gender_choice)

func show_summary(n: String, g: String):
	clear_screen()
	var root = VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 24)
	root.add_theme_constant_override("margin_left", 40)
	root.add_theme_constant_override("margin_right", 40)
	root.add_theme_constant_override("margin_top", 60)
	root.add_theme_constant_override("margin_bottom", 60)
	add_child(root)
	var heading = Label.new()
	heading.text = "Karakter berhasil dibuat!"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 30)
	heading.add_theme_color_override("font_color", ACCENT)
	root.add_child(heading)
	var card = PanelContainer.new()
	card.add_theme_stylebox_override("panel", panel_style(PANEL, 24))
	card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(card)
	var details = VBoxContainer.new()
	details.add_theme_constant_override("separation", 20)
	card.add_child(details)
	var name_display = Label.new()
	name_display.text = "Nama\n" + n
	name_display.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_display.add_theme_font_size_override("font_size", 28)
	details.add_child(name_display)
	var gender_display = Label.new()
	gender_display.text = "Jenis kelamin\n" + g
	gender_display.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	gender_display.add_theme_font_size_override("font_size", 24)
	details.add_child(gender_display)
	var note = Label.new()
	note.text = "Karakter siap memulai kehidupan."
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.add_theme_font_size_override("font_size", 18)
	details.add_child(note)
	var back = Button.new()
	back.text = "Kembali"
	back.custom_minimum_size.y = 68
	back.add_theme_font_size_override("font_size", 22)
	back.pressed.connect(build_creation_screen)
	root.add_child(back)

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
