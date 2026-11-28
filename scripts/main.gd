extends Control

const BG = Color("#111827")
const PANEL = Color("#1f2937")
const ACCENT = Color("#7c9cff")
const MUTED = Color("#9ca3af")
const NPC_NAMES = ["Haruto Sato","Yui Tanaka","Ren Suzuki","Aoi Nakamura","Sora Watanabe","Hina Kobayashi","Riku Ito","Mei Yamamoto","Kaito Mori","Akari Kato"]
const SCHOOL_IMAGE = "res://assets/sekolah/sma/sma.jpg"

var nama_input: LineEdit
var status_label: Label
var gender_choice = "Laki-laki"
var player_name = ""
var player_gender = ""
var npc_turn = 1
var school_action_used = false
var school_attendance = 0
var school_club = "Belum ikut"
var school_tasks = []
var school_scores = {"Matematika":60,"Bahasa":65,"Sains":60,"Sejarah":60,"Ekonomi":60}
var school_subjects = ["Matematika","Bahasa","Sains","Sejarah","Ekonomi"]
var school_log = "Belum ada aktivitas."
var school_event_today = "Belum dimulai"
var npc_activities = []
var npc_school_activities = []
var npc_portrait_paths = []

func _ready():
	for i in range(NPC_NAMES.size()):
		npc_portrait_paths.append("res://assets/npc/portraits/npc_" + str(i+1) + ".svg")
	build_creation_screen()

func clear_screen():
	for child in get_children():
		remove_child(child)
		child.queue_free()

func panel_style(color: Color = PANEL, radius: int = 12) -> StyleBoxFlat:
	var s = StyleBoxFlat.new()
	s.bg_color = color
	s.corner_radius_top_left = radius
	s.corner_radius_top_right = radius
	s.corner_radius_bottom_left = radius
	s.corner_radius_bottom_right = radius
	s.content_margin_left = 12
	s.content_margin_right = 12
	s.content_margin_top = 12
	s.content_margin_bottom = 12
	return s

func build_creation_screen():
	clear_screen()
	var root = VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 16)
	root.add_theme_constant_override("margin_left", 24)
	root.add_theme_constant_override("margin_right", 24)
	root.add_theme_constant_override("margin_top", 32)
	root.add_theme_constant_override("margin_bottom", 32)
	add_child(root)
	var title = Label.new()
	title.text = "KOI LIFE"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 32)
	title.add_theme_color_override("font_color", ACCENT)
	root.add_child(title)
	var subtitle = Label.new()
	subtitle.text = "Buat karakter baru"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(subtitle)
	nama_input = LineEdit.new()
	nama_input.placeholder_text = "Nama karakter"
	nama_input.custom_minimum_size.y = 56
	root.add_child(nama_input)
	var gender = OptionButton.new()
	gender.add_item("Laki-laki")
	gender.add_item("Perempuan")
	gender.custom_minimum_size.y = 56
	root.add_child(gender)
	status_label = Label.new()
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(status_label)
	var start = Button.new()
	start.text = "Mulai kehidupan"
	start.custom_minimum_size.y = 64
	start.pressed.connect(func():
		var n = nama_input.text.strip_edges()
		if n.is_empty():
			status_label.text = "Isi nama karakter terlebih dahulu."
			return
		player_name = n
		player_gender = gender.get_item_text(gender.selected)
		show_main_menu()
	)
	root.add_child(start)

func add_stat_bar(parent: Control, stat_name: String, value: int, color: Color):
	var label = Label.new()
	label.text = stat_name + "  " + str(value) + "%"
	parent.add_child(label)
	var bar = ProgressBar.new()
	bar.max_value = 100
	bar.value = value
	bar.custom_minimum_size.y = 18
	bar.show_percentage = false
	parent.add_child(bar)

func show_main_menu():
	clear_screen()
	var scroll = ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(scroll)
	var root = VBoxContainer.new()
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.add_theme_constant_override("separation", 12)
	root.add_theme_constant_override("margin_left", 16)
	root.add_theme_constant_override("margin_right", 16)
	root.add_theme_constant_override("margin_top", 16)
	root.add_theme_constant_override("margin_bottom", 16)
	scroll.add_child(root)
	var header = Label.new()
	header.text = player_name + "\nUmur 15 • " + player_gender + " • Kelas 10 • Turn " + str(npc_turn)
	header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	header.add_theme_font_size_override("font_size", 22)
	root.add_child(header)
	var turn = Button.new()
	turn.text = "Turn berikutnya"
	turn.custom_minimum_size.y = 52
	turn.pressed.connect(func():
		npc_turn += 1
		school_action_used = false
		school_event_today = ["Kuis mendadak","Tugas kelompok","Festival sekolah","Olahraga antarkelas","Presentasi"][randi()%5]
		show_main_menu()
	)
	root.add_child(turn)
	var school = Button.new()
	school.text = "Sekolah"
	school.custom_minimum_size.y = 52
	school.pressed.connect(show_school_menu)
	root.add_child(school)
	var stats_title = Label.new()
	stats_title.text = "STATISTIK"
	root.add_child(stats_title)
	var stats = VBoxContainer.new()
	root.add_child(stats)
	add_stat_bar(stats,"Kesehatan",100,Color("#ef7373"))
	add_stat_bar(stats,"Kecerdasan",50,ACCENT)
	add_stat_bar(stats,"Kekuatan",50,Color("#f59e0b"))
	add_stat_bar(stats,"Kebahagiaan",75,Color("#f472b6"))
	add_stat_bar(stats,"Karisma",50,Color("#a78bfa"))
	var residents = Label.new()
	residents.text = "WARGA / TEMAN SEKOLAH"
	root.add_child(residents)
	for i in range(NPC_NAMES.size()):
		var card = HBoxContainer.new()
		card.custom_minimum_size.y = 100
		root.add_child(card)
		var portrait = TextureRect.new()
		portrait.custom_minimum_size = Vector2(84, 84)
		portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		if ResourceLoader.exists(npc_portrait_paths[i]):
			portrait.texture = load(npc_portrait_paths[i])
		card.add_child(portrait)
		var b = Button.new()
		b.text = NPC_NAMES[i] + " — Profil"
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size.y = 84
		b.pressed.connect(func(): show_npc_profile(i))
		card.add_child(b)
	var notes = Label.new()
	notes.text = "Catatan: " + school_log + "\nAgenda: " + school_event_today
	notes.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(notes)

func show_school_menu():
	var d = AcceptDialog.new()
	d.title = "SMA Sakura • Kelas 10"
	d.dialog_text = "Hari " + str(npc_turn) + " | Absensi: " + str(school_attendance) + "\nKlub: " + school_club + "\nNilai: " + str(school_scores) + "\nTugas: " + str(school_tasks) + "\nAgenda: " + school_event_today
	d.min_size = Vector2i(340,480)
	var box = VBoxContainer.new()
	d.add_child(box)
	var attend = Button.new()
	attend.text = "Absensi"
	attend.disabled = school_action_used
	attend.pressed.connect(func():
		if school_action_used: return
		school_attendance += 1
		school_action_used = true
		school_log = "Menghadiri sekolah."
		d.hide()
		show_school_menu()
	)
	box.add_child(attend)
	for subject in school_subjects:
		var b = Button.new()
		b.text = "Belajar " + subject
		b.disabled = school_action_used
		b.pressed.connect(func():
			if school_action_used: return
			school_scores[subject] = min(100,school_scores[subject]+randi_range(2,5))
			school_action_used = true
			school_log = "Belajar " + subject
			d.hide()
			show_school_menu()
		)
		box.add_child(b)
	var close = Button.new()
	close.text = "Tutup"
	close.pressed.connect(d.hide)
	box.add_child(close)
	add_child(d)
	d.popup_centered()

func show_npc_profile(index: int):
	var d = AcceptDialog.new()
	d.title = "Profil NPC"
	d.dialog_text = NPC_NAMES[index] + "\nUmur 15 • Kelas 10\nAktivitas: " + (npc_activities[index] if npc_activities.size()>index else "Beraktivitas di sekolah") + "\nAktivitas sekolah: " + (npc_school_activities[index] if npc_school_activities.size()>index else "Belajar")
	var portrait = TextureRect.new()
	portrait.custom_minimum_size = Vector2(180, 180)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if ResourceLoader.exists(npc_portrait_paths[index]):
		portrait.texture = load(npc_portrait_paths[index])
	d.add_child(portrait)
	add_child(d)
	d.popup_centered()

func roll_npc_activities():
	var pool = ["Belajar","Membaca","Olahraga","Berbincang","Mengerjakan tugas","Mengikuti klub","Istirahat","Membantu keluarga","Berjalan di desa","Bermain"]
	pool.shuffle()
	npc_activities = pool
	npc_school_activities = pool.duplicate()
