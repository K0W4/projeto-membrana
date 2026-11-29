class_name Hud
extends Control
## PV, SAN, XP, clock, level, kills and the boss bar. Polls the run every frame
## (a handful of assignments), so no signals are needed.

var run: Run

@onready var _xp: ProgressBar = $XpBar
@onready var _hp: ProgressBar = $HpBar
@onready var _san: ProgressBar = $SanBar
@onready var _boss_bar: ProgressBar = $BossBar
@onready var _time: Label = $TimeLabel
@onready var _level: Label = $LevelLabel
@onready var _kills: Label = $KillsLabel
@onready var _boss_name: Label = $BossName
@onready var _fps: Label = $FpsLabel  ## dev-only, shown with the fps flag


func _ready() -> void:
	_style(_xp, Palette.XP)
	_style(_hp, Palette.HP)
	_style(_san, Palette.SAN)
	_style(_boss_bar, Palette.BOSS)
	_fps.visible = LaunchFlags.current().has("fps")


func _process(_delta: float) -> void:
	if run == null or run.player.health == null:
		return
	var player := run.player
	_hp.max_value = player.health.maximum
	_hp.value = player.health.current
	_san.max_value = player.sanity.maximum
	_san.value = player.sanity.current
	_xp.max_value = Experience.xp_to_next(run.experience.level)
	_xp.value = run.experience.xp
	_time.text = format_time(run.elapsed)
	_level.text = tr("HUD_LEVEL") % run.experience.level
	_kills.text = tr("HUD_KILLS") % run.kills
	var has_boss := run.boss != null
	_boss_bar.visible = has_boss
	_boss_name.visible = has_boss
	if has_boss:
		_boss_bar.max_value = run.boss.data.max_hp
		_boss_bar.value = run.boss.hp
		_boss_name.text = tr(run.boss.data.name_key)
	if _fps.visible:
		_fps.text = "FPS %d | enemies %d | xp %d" % [Engine.get_frames_per_second(), run.enemy_pool.active.size(), run.residue_pool.active.size()]


static func format_time(seconds: float) -> String:
	var total := floori(seconds)
	return "%02d:%02d" % [floori(total / 60.0), total % 60]


static func _flat(color: Color) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = color
	return box


func _style(bar: ProgressBar, fill: Color) -> void:
	bar.show_percentage = false
	bar.add_theme_stylebox_override("fill", _flat(fill))
	bar.add_theme_stylebox_override("background", _flat(Palette.BAR_BACKGROUND))
