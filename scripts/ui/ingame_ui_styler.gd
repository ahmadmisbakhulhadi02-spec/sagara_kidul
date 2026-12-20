class_name InGameUIStyler
extends RefCounted
## Penyelaras otomatis UI In-Game (Level 1, 2, 3) agar 100% serasi dengan gaya
## flat-vector tropis frosted dark-teal dari Splash Screen, Menu Utama, dan Peta Level:
## - Mengubah TopBar menjadi pil mengambang (floating frosted pills) tanpa mengubah jalur node @onready
## - Menyeragamkan tombol "Buku Petunjuk" berikon buku emas & tombol bulat ☰ di semua 3 level
## - Memasang animasi denyut/kilau pada pil Skor saat poin naik (+25) atau turun (-15 / -10)
## - Menerapkan tema frosted dark-teal, font Cinzel/Poppins, tombol CTA emas, & animasi pop-in pada semua pop-up.

const THEME_SAGARA: Theme = preload("res://resources/sagara_ui_theme.tres")
const FONT_DISPLAY: FontFile = preload("res://assets/fonts/CinzelDecorative-Bold.ttf")
const FONT_SEMI: FontFile = preload("res://assets/fonts/Poppins-SemiBold.ttf")
const FONT_BOLD: FontFile = preload("res://assets/fonts/Poppins-Bold.ttf")
const TEX_BOOK_ICON: Texture2D = preload("res://assets/ui/ui_story_book_icon_hd.png")


static func _make_frosted_pill(bg: Color, border: Color, radius: int = 22, pad_h: float = 18.0, pad_v: float = 8.0, border_w: int = 2) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_width_left = border_w
	sb.border_width_top = border_w
	sb.border_width_right = border_w
	sb.border_width_bottom = border_w
	sb.border_color = border
	sb.corner_radius_top_left = radius
	sb.corner_radius_top_right = radius
	sb.corner_radius_bottom_right = radius
	sb.corner_radius_bottom_left = radius
	sb.content_margin_left = pad_h
	sb.content_margin_right = pad_h
	sb.content_margin_top = pad_v
	sb.content_margin_bottom = pad_v
	sb.shadow_color = Color(0.02, 0.08, 0.10, 0.42)
	sb.shadow_size = 7
	sb.shadow_offset = Vector2(0, 3)
	return sb


static func _make_modal_panel() -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.07, 0.21, 0.24, 0.96)
	sb.border_width_left = 2
	sb.border_width_top = 2
	sb.border_width_right = 2
	sb.border_width_bottom = 2
	sb.border_color = Color(0.92, 0.84, 0.64, 0.80)
	sb.corner_radius_top_left = 22
	sb.corner_radius_top_right = 22
	sb.corner_radius_bottom_right = 22
	sb.corner_radius_bottom_left = 22
	sb.shadow_color = Color(0.02, 0.07, 0.09, 0.65)
	sb.shadow_size = 18
	sb.shadow_offset = Vector2(0, 8)
	return sb


static func _style_gold_cta(btn: Button) -> void:
	if btn == null:
		return
	var normal := _make_frosted_pill(Color(0.84, 0.63, 0.20, 0.98), Color(1.0, 0.93, 0.68, 0.98), 22, 20.0, 9.0, 2)
	var hover := _make_frosted_pill(Color(0.94, 0.74, 0.28, 1.0), Color(1.0, 0.97, 0.80, 1.0), 22, 20.0, 9.0, 2)
	var pressed := _make_frosted_pill(Color(0.70, 0.50, 0.14, 1.0), Color(0.95, 0.82, 0.44, 1.0), 22, 20.0, 9.0, 2)
	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	btn.add_theme_color_override("font_color", Color(0.11, 0.22, 0.22, 1.0))
	btn.add_theme_color_override("font_hover_color", Color(0.08, 0.18, 0.18, 1.0))
	btn.add_theme_color_override("font_pressed_color", Color(0.08, 0.18, 0.18, 1.0))
	btn.add_theme_font_override("font", FONT_BOLD)
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND


static func _style_teal_pill_button(btn: Button, radius: int = 22, pad_h: float = 18.0) -> void:
	if btn == null:
		return
	var normal := _make_frosted_pill(Color(0.11, 0.30, 0.34, 0.92), Color(0.86, 0.90, 0.84, 0.58), radius, pad_h, 8.0, 2)
	var hover := _make_frosted_pill(Color(0.16, 0.41, 0.45, 0.98), Color(0.98, 0.84, 0.40, 0.98), radius, pad_h, 8.0, 2)
	var pressed := _make_frosted_pill(Color(0.08, 0.22, 0.25, 0.98), Color(0.86, 0.72, 0.34, 0.92), radius, pad_h, 8.0, 2)
	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	btn.add_theme_color_override("font_color", Color(0.99, 0.97, 0.92, 1.0))
	btn.add_theme_color_override("font_hover_color", Color(1.0, 0.92, 0.60, 1.0))
	btn.add_theme_font_override("font", FONT_SEMI)
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND


static func _attach_pop_in(panel: Control) -> void:
	if panel == null:
		return
	panel.visibility_changed.connect(func() -> void:
		if not panel.visible or not panel.is_inside_tree():
			return
		panel.modulate.a = 0.0
		panel.scale = Vector2(0.94, 0.94)
		panel.pivot_offset = panel.size * 0.5
		var t := panel.create_tween()
		t.tween_property(panel, "modulate:a", 1.0, 0.16).set_trans(Tween.TRANS_SINE)
		t.parallel().tween_property(panel, "scale", Vector2(1.0, 1.0), 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	)


static func apply_to_level_hud(hud: CanvasLayer, owner_node: Node) -> void:
	if hud == null:
		return

	# 1. Terapkan Theme global ke seluruh anak Control di HUD
	for child in hud.get_children():
		if child is Control:
			(child as Control).theme = THEME_SAGARA

	# 2. Ubah TopBar menjadi bar transparan berisi pil-pil mengambang (floating frosted pills)
	var top_bar: PanelContainer = hud.get_node_or_null("TopBar") as PanelContainer
	if top_bar:
		top_bar.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
		top_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		top_bar.offset_bottom = 70.0

		var margin: MarginContainer = top_bar.get_node_or_null("TopBarMargin") as MarginContainer
		if margin:
			margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
			margin.add_theme_constant_override("margin_left", 20)
			margin.add_theme_constant_override("margin_top", 14)
			margin.add_theme_constant_override("margin_right", 20)
			margin.add_theme_constant_override("margin_bottom", 6)

		var hbox: HBoxContainer = top_bar.get_node_or_null("TopBarMargin/TopBarHBox") as HBoxContainer
		if hbox:
			hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
			hbox.add_theme_constant_override("separation", 12)

			var mission_lbl: Label = hbox.get_node_or_null("MissionLabel") as Label
			if mission_lbl:
				mission_lbl.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
				mission_lbl.custom_minimum_size = Vector2(0, 44)
				mission_lbl.add_theme_stylebox_override("normal", _make_frosted_pill(
					Color(0.08, 0.24, 0.27, 0.90),
					Color(0.93, 0.84, 0.56, 0.72),
					22, 20.0, 8.0, 2
				))
				mission_lbl.add_theme_font_override("font", FONT_BOLD)
				mission_lbl.add_theme_font_size_override("font_size", 15)
				mission_lbl.add_theme_color_override("font_color", Color(0.99, 0.94, 0.78, 1.0))

				# Sisipkan spacer fleksibel antara pil kiri (Misi) & pil kanan (Skor + Petunjuk + Jeda)
				if hbox.get_node_or_null("FloatingSpacer") == null:
					var spacer := Control.new()
					spacer.name = "FloatingSpacer"
					spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
					spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
					hbox.add_child(spacer)
					hbox.move_child(spacer, mission_lbl.get_index() + 1)

			var score_lbl: Label = hbox.get_node_or_null("ScoreLabel") as Label
			if score_lbl:
				score_lbl.custom_minimum_size = Vector2(118, 44)
				score_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				score_lbl.add_theme_stylebox_override("normal", _make_frosted_pill(
					Color(0.09, 0.27, 0.30, 0.92),
					Color(0.95, 0.82, 0.44, 0.80),
					22, 18.0, 8.0, 2
				))
				score_lbl.add_theme_font_override("font", FONT_BOLD)
				score_lbl.add_theme_font_size_override("font_size", 15)
				score_lbl.add_theme_color_override("font_color", Color(0.99, 0.97, 0.90, 1.0))
				_bind_score_pulse(score_lbl, owner_node)

			var hint_btn: Button = hbox.get_node_or_null("HintButton") as Button
			if hint_btn:
				hint_btn.custom_minimum_size = Vector2(182, 44)
				hint_btn.text = "  Buku Petunjuk"
				hint_btn.icon = TEX_BOOK_ICON
				hint_btn.expand_icon = true
				hint_btn.add_theme_font_size_override("font_size", 14)
				_style_teal_pill_button(hint_btn, 22, 16.0)

			var pause_btn: Button = hbox.get_node_or_null("PauseButton") as Button
			if pause_btn:
				pause_btn.custom_minimum_size = Vector2(46, 44)
				pause_btn.text = "☰"
				pause_btn.add_theme_font_size_override("font_size", 19)
				_style_teal_pill_button(pause_btn, 22, 10.0)

	# 3. Poles HintBanner mengambang di bawah layar (Level 2 & 3)
	var hint_banner: PanelContainer = hud.get_node_or_null("HintBannerWrap/HintBanner") as PanelContainer
	if hint_banner:
		hint_banner.add_theme_stylebox_override("panel", _make_frosted_pill(
			Color(0.08, 0.24, 0.27, 0.92),
			Color(0.95, 0.84, 0.48, 0.82),
			20, 22.0, 10.0, 2
		))
		var b_lbl: Label = hint_banner.get_node_or_null("Margin/BannerLabel") as Label
		if b_lbl:
			b_lbl.add_theme_font_override("font", FONT_SEMI)
			b_lbl.add_theme_font_size_override("font_size", 15)
			b_lbl.add_theme_color_override("font_color", Color(0.99, 0.96, 0.86, 1.0))

	# 4. Poles label mata angin Kompas Level 2 (U/T/S/B)
	var compass_dial: Control = hud.get_node_or_null("CompassBox/CompassDial") as Control
	if compass_dial:
		for lbl_name in ["NorthLbl", "SouthLbl", "EastLbl", "WestLbl"]:
			var cl: Label = compass_dial.get_node_or_null(lbl_name) as Label
			if cl:
				cl.add_theme_font_override("font", FONT_BOLD)
				cl.add_theme_color_override("font_outline_color", Color(0.06, 0.18, 0.20, 0.96))
				cl.add_theme_constant_override("outline_size", 4)
				if lbl_name == "SouthLbl":
					cl.add_theme_color_override("font_color", Color(1.0, 0.88, 0.42, 1.0))
				else:
					cl.add_theme_color_override("font_color", Color(0.96, 0.95, 0.88, 0.96))

	# 5. Poles seluruh Modal Pop-up & Kartu Tanaman (PreviewCard, EduCard, AchievementPanel, FinishPanel)
	var modal_paths := [
		"PreviewCenter/PreviewCard",
		"EduCenter/EduCard",
		"AchievementCenter/AchievementPanel",
		"FinishCenter/FinishPanel",
	]
	for p in modal_paths:
		var panel: PanelContainer = hud.get_node_or_null(p) as PanelContainer
		if panel == null:
			continue
		panel.add_theme_stylebox_override("panel", _make_modal_panel())
		_attach_pop_in(panel)
		_polish_modal_children(panel)


static func _polish_modal_children(root: Node) -> void:
	for child in root.get_children():
		if child is Label:
			var lbl := child as Label
			if lbl.name in ["Title", "FinishTitleLabel"]:
				lbl.add_theme_font_override("font", FONT_DISPLAY)
				lbl.add_theme_color_override("font_color", Color(0.99, 0.92, 0.74, 1.0))
				lbl.add_theme_color_override("font_outline_color", Color(0.03, 0.12, 0.14, 0.95))
				lbl.add_theme_constant_override("outline_size", 5)
			elif lbl.name in ["PreviewTitle", "EduTitle"]:
				lbl.add_theme_font_override("font", FONT_BOLD)
				lbl.add_theme_color_override("font_color", Color(0.99, 0.92, 0.72, 1.0))
			elif lbl.name in ["Badge", "EduBadge"]:
				lbl.add_theme_font_override("font", FONT_BOLD)
		elif child is Button:
			var btn := child as Button
			btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			if btn.name in ["ChooseButton", "EduCloseButton", "ReadStoryButton", "NextLevelButton"]:
				_style_gold_cta(btn)
			else:
				_style_teal_pill_button(btn, 22, 18.0)
		_polish_modal_children(child)


static func _bind_score_pulse(score_lbl: Label, owner_node: Node) -> void:
	var state := {"last_score": ScoreManager.get_final_score()}
	var cb := func(new_score: int, _claimed_count: int) -> void:
		if not is_instance_valid(score_lbl) or not is_instance_valid(owner_node):
			return
		var prev: int = int(state["last_score"])
		state["last_score"] = new_score
		if new_score == prev:
			return
		score_lbl.pivot_offset = score_lbl.size * 0.5
		var flash_col := Color(0.65, 1.0, 0.78, 1.0) if new_score > prev else Color(1.0, 0.62, 0.56, 1.0)
		var peak_scale := Vector2(1.14, 1.14) if new_score > prev else Vector2(0.93, 0.93)
		var t := score_lbl.create_tween()
		t.tween_property(score_lbl, "scale", peak_scale, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.parallel().tween_property(score_lbl, "modulate", flash_col, 0.10)
		t.tween_property(score_lbl, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_SINE)
		t.parallel().tween_property(score_lbl, "modulate", Color.WHITE, 0.22)
	ScoreManager.score_changed.connect(cb)
	owner_node.tree_exiting.connect(func() -> void:
		if ScoreManager.score_changed.is_connected(cb):
			ScoreManager.score_changed.disconnect(cb)
	)
