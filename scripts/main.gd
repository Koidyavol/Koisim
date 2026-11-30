extends Control

const BG = Color("#111827")
const PANEL = Color("#1f2937")
const ACCENT = Color("#7c9cff")
const TEXT = Color("#f3f4f6")
const MUTED = Color("#9ca3af")
const NPC_NAMES = ["Haruto Sato", "Yui Tanaka", "Ren Suzuki", "Aoi Nakamura", "Sora Watanabe", "Hina Kobayashi", "Riku Ito", "Mei Yamamoto", "Kaito Mori", "Akari Kato"]
const NPC_IMAGES = [
	"res://assets/prolog/characters/IMG-20261127-WA0133.jpg",
	"res://assets/prolog/characters/IMG-20261127-WA1940.jpg",
	"res://assets/prolog/characters/IMG-20261127-WA2506.jpg",
	"res://assets/prolog/characters/IMG-20261127-WA4275.jpg",
	"res://assets/prolog/characters/IMG-20261127-WA4943.jpg",
	"res://assets/prolog/characters/IMG-20261127-WA5875.jpg",
	"res://assets/prolog/characters/IMG-20261127-WA7158.jpg",
	"res://assets/prolog/characters/IMG-20261127-WA7291.jpg",
	"res://assets/prolog/characters/IMG-20261127-WA9382.jpg",
	"res://assets/prolog/characters/IMG-20261127-WA9882.jpg"
]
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
var player_name := ""
var player_gender := "Laki-laki"
var npc_turn := 1
var npc_activities: Array[String] = []
const SCHOOL_IMAGE = "res://assets/sekolah/sma/sma.jpg"


var player_school_stats = {"Kesehatan":100,"Kecerdasan":50,"Kekuatan":50,"Kebahagiaan":75,"Karisma":50}
var school_attendance = 0
var school_tasks = []
var school_club = "Belum ikut"
var school_subjects = ["Matematika","Bahasa","Sains","Sejarah","Ekonomi"]
var school_subject_scores = {"Matematika":60,"Bahasa":65,"Sains":60,"Sejarah":60,"Ekonomi":60}
var school_log = "Belum ada aktivitas sekolah."

var school_type := "SMA"
var school_major := "Umum"
var school_grade := 10
var school_scores := {"Matematika": 60, "Bahasa": 65, "Sains": 60, "Sejarah": 60, "Ekonomi": 60}
var school_events := ["Guru memberi tugas kelompok", "Ada kuis mendadak", "Persiapan festival sekolah", "Kegiatan olahraga antarkelas", "Presentasi proyek", "Perpustakaan mengadakan kegiatan"]
var npc_schools: Array[Dictionary] = []
var npc_school_activities: Array[String] = []
var school_action_used := false
var school_event_today := ""
var school_activity_choices = ["Belajar Matematika","Belajar Bahasa","Belajar Sains","Belajar Sejarah","Belajar Ekonomi","Mengerjakan tugas","Ikut klub","Istirahat saat jam kosong"]
var activity_pool := ["Belajar di perpustakaan", "Bekerja di toko", "Membantu keluarga", "Berjalan di desa", "Berbelanja di pasar", "Berlatih olahraga", "Memasak di rumah", "Mengunjungi teman", "Bersantai di taman", "Membersihkan rumah", "Membaca buku", "Memancing di sungai", "Menjaga kebun", "Mengikuti kegiatan desa", "Beristirahat di rumah"]

var bg: ColorRect

func _ready():
	RenderingServer.set_default_clear_color(BG)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg = ColorRect.new()
	bg.color = BG
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.z_index = -10
	add_child(bg)
	# Build UI after the root Control has entered the scene tree.
	call_deferred("build_creation_screen")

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
	root.add_theme_constant_override("separation", 24)
	var margin = make_margin(40, 48, 40, 48)
	add_child(margin)
	margin.add_child(root)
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
	root.add_theme_constant_override("separation", 20)
	var margin = make_margin(28, 30, 28, 30)
	add_child(margin)
	margin.add_child(root)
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
	player_name = n
	player_gender = g
	if npc_activities.size() != 10:
		roll_npc_activities()
	if npc_schools.size() != 10:
		initialize_npc_schools()
	clear_screen()
	var scroll = ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(scroll)
	var root = VBoxContainer.new()
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.add_theme_constant_override("separation", 14)
	var margin = make_margin(18, 20, 18, 20)
	margin.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(margin)
	margin.add_child(root)

	var header_row = HBoxContainer.new()
	root.add_child(header_row)
	var header = PanelContainer.new()
	header.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_theme_stylebox_override("panel", panel_style(PANEL, 18))
	header_row.add_child(header)
	var headbox = VBoxContainer.new()
	headbox.add_theme_constant_override("separation", 6)
	header.add_child(headbox)
	var name_label = Label.new()
	name_label.text = n
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.add_theme_font_size_override("font_size", 28)
	name_label.add_theme_color_override("font_color", ACCENT)
	headbox.add_child(name_label)
	var age_label = Label.new()
	age_label.text = "Umur: 15 tahun  |  " + g + " • Kelas 10"
	age_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	age_label.add_theme_font_size_override("font_size", 18)
	headbox.add_child(age_label)
	var turn_button = Button.new()
	turn_button.text = "Turn berikutnya"
	turn_button.custom_minimum_size = Vector2(120, 58)
	turn_button.pressed.connect(next_npc_turn)
	header_row.add_child(turn_button)
	var menu_button = Button.new()
	menu_button.text = "☰"
	menu_button.custom_minimum_size = Vector2(58, 58)
	menu_button.add_theme_font_size_override("font_size", 28)
	header_row.add_child(menu_button)
	var popup = PopupMenu.new()
	popup.add_item("Sekolah", 0)
	popup.add_item("Pekerjaan", 1)
	popup.add_item("Hubungan", 2)
	popup.add_item("Lingkungan", 3)
	popup.add_item("Aktivitas", 4)
	root.add_child(popup)
	menu_button.pressed.connect(func(): popup.popup(Rect2i(Vector2i(menu_button.get_global_position()), Vector2i(220, 0))))
	popup.id_pressed.connect(func(id):
		var choices = ["Sekolah", "Pekerjaan", "Hubungan", "Lingkungan", "Aktivitas"]
		if choices[id] == "Sekolah":
			show_school_menu()
		else:
			show_menu_notice(choices[id])
	)

	var stats_title = Label.new()
	stats_title.text = "STATISTIK"
	stats_title.add_theme_font_size_override("font_size", 24)
	root.add_child(stats_title)
	var stats_panel = PanelContainer.new()
	stats_panel.add_theme_stylebox_override("panel", panel_style(PANEL, 18))
	root.add_child(stats_panel)
	var stats = VBoxContainer.new()
	stats.add_theme_constant_override("separation", 12)
	stats_panel.add_child(stats)
	add_stat_bar(stats, "Kesehatan", 100, Color("#ef7373"))
	add_stat_bar(stats, "Kecerdasan", 50, Color("#7c9cff"))
	add_stat_bar(stats, "Kekuatan", 50, Color("#f59e0b"))
	add_stat_bar(stats, "Kebahagiaan", 75, Color("#f472b6"))
	add_stat_bar(stats, "Karisma", 50, Color("#a78bfa"))


	var npc_title = Label.new()
	npc_title.text = "WARGA DESA"
	npc_title.add_theme_font_size_override("font_size", 22)
	root.add_child(npc_title)
	var npc_panel = PanelContainer.new()
	npc_panel.add_theme_stylebox_override("panel", panel_style(PANEL, 18))
	root.add_child(npc_panel)
	var npc_list = VBoxContainer.new()
	npc_list.add_theme_constant_override("separation", 8)
	npc_panel.add_child(npc_list)
	for i in range(10):
		var npc_row = HBoxContainer.new()
		npc_row.add_theme_constant_override("separation", 10)
		npc_list.add_child(npc_row)
		var portrait = TextureRect.new()
		portrait.custom_minimum_size = Vector2(72, 72)
		portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		var path = NPC_IMAGES[i]
		if ResourceLoader.exists(path): portrait.texture = load(path)
		npc_row.add_child(portrait)
		var info = VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		npc_row.add_child(info)
		var npc_name = Label.new()
		npc_name.text = NPC_NAMES[i]
		npc_name.add_theme_font_size_override("font_size", 18)
		info.add_child(npc_name)
		var desc = Label.new()
		desc.text = "Siswa kelas 10 • 15 tahun"
		desc.add_theme_color_override("font_color", MUTED)
		info.add_child(desc)
		var details = Button.new()
		details.text = "Profil"
		details.pressed.connect(func(): show_npc_profile(i))
		npc_row.add_child(details)

	var notes_title = Label.new()
	notes_title.text = "CATATAN AKTIVITAS"
	notes_title.add_theme_font_size_override("font_size", 22)
	root.add_child(notes_title)
	var notes_panel = PanelContainer.new()
	notes_panel.add_theme_stylebox_override("panel", panel_style(PANEL, 18))
	root.add_child(notes_panel)
	var notes = VBoxContainer.new()
	notes.add_theme_constant_override("separation", 8)
	notes_panel.add_child(notes)
	var note = Label.new()
	note.text = "Turn " + str(npc_turn) + "\n" + "Aktivitas warga diperbarui setiap turn. Tekan Turn berikutnya untuk melihat perubahan."
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.add_theme_font_size_override("font_size", 17)
	notes.add_child(note)

func next_npc_turn():
	npc_turn += 1
	school_action_used = false
	roll_npc_activities()
	roll_school_activities()
	school_event_today = school_events[randi() % school_events.size()]
	show_main_menu(player_name, player_gender)

func roll_npc_activities():
	npc_activities.clear()
	var shuffled = activity_pool.duplicate()
	shuffled.shuffle()
	for i in range(10):
		npc_activities.append(shuffled[i])

func show_npc_profile(index: int):
	var dialog = AcceptDialog.new()
	dialog.title = "Profil Warga"
	dialog.dialog_text = ""
	dialog.min_size = Vector2i(340, 500)
	var box = VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	dialog.add_child(box)
	var portrait = TextureRect.new()
	portrait.custom_minimum_size = Vector2(180, 180)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if ResourceLoader.exists(NPC_IMAGES[index]):
		portrait.texture = load(NPC_IMAGES[index])
	box.add_child(portrait)
	var name_label = Label.new()
	name_label.text = NPC_NAMES[index]
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.add_theme_font_size_override("font_size", 24)
	name_label.add_theme_color_override("font_color", ACCENT)
	box.add_child(name_label)
	var age = Label.new()
	age.text = "Umur: 15 tahun • Kelas 10 • Turn " + str(npc_turn) + "\nSekolah: " + npc_schools[index]["school"] + "\nNilai rata-rata: " + str(npc_schools[index]["scores"]) + "\nEkstrakurikuler: " + npc_schools[index]["club"] + "\nAktivitas sekolah: " + npc_school_activities[index] + "\nAktivitas harian: " + npc_activities[index]
	age.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(age)
	var stats_box = VBoxContainer.new()
	stats_box.add_theme_constant_override("separation", 8)
	box.add_child(stats_box)
	add_stat_bar(stats_box, "Kesehatan", 100, Color("#ef7373"))
	add_stat_bar(stats_box, "Kecerdasan", 40 + index * 3, Color("#7c9cff"))
	add_stat_bar(stats_box, "Kekuatan", 45 + index * 2, Color("#f59e0b"))
	add_stat_bar(stats_box, "Kebahagiaan", 70, Color("#f472b6"))
	add_stat_bar(stats_box, "Karisma", 50 + index, Color("#a78bfa"))
	add_child(dialog)
	dialog.popup_centered()
	dialog.confirmed.connect(func(): dialog.queue_free())

func show_school_menu():
	var dialog = AcceptDialog.new()
	dialog.title = "SMA • Kelas 10"
	dialog.dialog_text = ""
	dialog.min_size = Vector2i(360, 650)
	var box = VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	dialog.add_child(box)
	var intro = Label.new()
	intro.text = "SMA Sakura • Kelas 10\nHari ke-" + str(npc_turn) + " | Kehadiran: " + str(school_attendance) + " hari\nKlub: " + school_club
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(intro)
	var image = TextureRect.new()
	image.custom_minimum_size = Vector2(0,180)
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	if ResourceLoader.exists(SCHOOL_IMAGE): image.texture = load(SCHOOL_IMAGE)
	box.add_child(image)
	var scores = Label.new()
	scores.text = "NILAI\n" + " • ".join(["%s %d" % [k, school_scores[k]] for k in school_scores])
	scores.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(scores)
	var event = Label.new()
	event.text = "Agenda hari ini: " + (school_event_today if school_event_today != "" else "Belum dimulai")
	event.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(event)
	var task_label = Label.new()
	task_label.text = "Tugas: " + ("Tidak ada" if school_tasks.is_empty() else " • ".join(school_tasks))
	task_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(task_label)
	var act = Label.new()
	act.text = "Aktivitas hari ini: " + school_log
	act.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(act)
	var attend = Button.new()
	attend.text = "Masuk sekolah / Absensi"
	attend.disabled = school_action_used
	attend.pressed.connect(func():
		if not school_action_used:
			school_attendance += 1
			school_action_used = true
			school_log = "Menghadiri pelajaran dan mengikuti agenda kelas."
			player_school_stats["Kebahagiaan"] = min(100, player_school_stats["Kebahagiaan"]+1)
			dialog.queue_free()
			show_school_menu())
	box.add_child(attend)
	for subject in school_subjects:
		var study_btn = Button.new()
		study_btn.text = "Belajar " + subject + " (+nilai)"
		study_btn.disabled = school_action_used
		study_btn.pressed.connect(func():
			if not school_action_used:
				school_scores[subject] = min(100, school_scores[subject]+randi_range(2,5))
				player_school_stats["Kecerdasan"] = min(100,player_school_stats["Kecerdasan"]+1)
				school_action_used = true
				school_log = "Belajar " + subject + "."
				dialog.queue_free()
				show_school_menu())
		box.add_child(study_btn)
	var task_btn = Button.new()
	task_btn.text = "Kerjakan tugas"
	task_btn.disabled = school_action_used or school_tasks.is_empty()
	task_btn.pressed.connect(func():
		if not school_action_used and not school_tasks.is_empty():
			school_tasks.pop_front()
			school_scores["Bahasa"] = min(100,school_scores["Bahasa"]+3)
			school_scores["Sains"] = min(100,school_scores["Sains"]+2)
			school_action_used = true
			school_log = "Menyelesaikan tugas sekolah."
			dialog.queue_free()
			show_school_menu())
	box.add_child(task_btn)
	var club_btn = Button.new()
	club_btn.text = "Pilih / ikut ekstrakurikuler"
	club_btn.disabled = school_action_used
	club_btn.pressed.connect(func():
		if not school_action_used:
			school_club = ["Basket","Seni","Musik","Literasi","Sains","Fotografi"][randi()%6]
			player_school_stats["Kebahagiaan"] = min(100,player_school_stats["Kebahagiaan"]+2)
			player_school_stats["Kekuatan"] = min(100,player_school_stats["Kekuatan"]+1)
			school_action_used = true
			school_log = "Mengikuti klub " + school_club + "."
			dialog.queue_free()
			show_school_menu())
	box.add_child(club_btn)
	var classmates = Button.new()
	classmates.text = "Lihat teman sekelas"
	classmates.pressed.connect(func(): dialog.queue_free(); show_classmates())
	box.add_child(classmates)
	var close = Button.new()
	close.text = "Tutup"
	close.pressed.connect(func(): dialog.queue_free())
	box.add_child(close)
	add_child(dialog)
	dialog.popup_centered()

func initialize_npc_schools():
	npc_schools.clear()
	for i in range(10):
		npc_schools.append({"school":"SMA Sakura","scores":{"Matematika":randi_range(50,90),"Bahasa":randi_range(50,90),"Sains":randi_range(50,90)},"club":["Basket","Seni","Musik","Literasi","Sains"][i%5]})
	roll_school_activities()

func roll_school_activities():
	npc_school_activities.clear()
	var actions = ["Belajar di kelas","Mengerjakan tugas","Berlatih klub","Membaca di perpustakaan","Berbincang saat istirahat","Menyiapkan presentasi","Mengikuti olahraga"]
	for i in range(10):
		npc_school_activities.append(actions[randi()%actions.size()])
	if randi()%4 == 0:
		school_tasks.append("Tugas " + school_subjects[randi()%school_subjects.size()])
	if school_tasks.size()>3:
		school_tasks.pop_front()


func make_margin(l: int, t: int, r: int, b: int) -> MarginContainer:
	var m = MarginContainer.new()
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	m.add_theme_constant_override("margin_left", l)
	m.add_theme_constant_override("margin_top", t)
	m.add_theme_constant_override("margin_right", r)
	m.add_theme_constant_override("margin_bottom", b)
	return m

func clear_screen():
	for child in get_children():
		if child == bg:
			continue
		child.queue_free()

func panel_style(color: Color = PANEL, radius: int = 16) -> StyleBoxFlat:
	var style = StyleBoxFlat.new()
	style.bg_color = color
	style.corner_radius_top_left = radius
	style.corner_radius_top_right = radius
	style.corner_radius_bottom_left = radius
	style.corner_radius_bottom_right = radius
	style.content_margin_left = 16
	style.content_margin_right = 16
	style.content_margin_top = 16
	style.content_margin_bottom = 16
	return style

func add_stat_bar(parent: Control, stat_name: String, value: int, color: Color):
	var row = VBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	parent.add_child(row)
	var label = Label.new()
	label.text = stat_name + " • " + str(value) + "%"
	row.add_child(label)
	var bar = ProgressBar.new()
	bar.min_value = 0
	bar.max_value = 100
	bar.value = value
	bar.custom_minimum_size.y = 16
	bar.show_percentage = false
	row.add_child(bar)

func show_classmates():
	show_npc_profile(0)

func show_menu_notice(menu_name: String):
	var dialog = AcceptDialog.new()
	dialog.title = menu_name
	dialog.dialog_text = "Menu " + menu_name + " belum tersedia."
	add_child(dialog)
	dialog.popup_centered()
