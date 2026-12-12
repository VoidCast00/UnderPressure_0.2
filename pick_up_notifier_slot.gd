class_name PickUpSlot
extends PanelContainer

const HOLD_TIME := 2.5
const FADE_TIME := 0.4
const SLIDE_DIST := 12.0

@export var textureRect: TextureRect
@export var amount: Label
@export var nameLabel: Label

var Amount: int = 1
var texture: Texture2D
var oreType: String
var timer: float = HOLD_TIME

var _leaving := false
var _fade_tween: Tween
var _bump_tween: Tween
var _flash_tween: Tween
var _style: StyleBoxFlat
var _base_color: Color


func _ready() -> void:
	textureRect.texture = texture
	nameLabel.text = oreType.capitalize()
	_update_label()

	# own copy of the panel style, so flashing one row doesn't flash all of them
	_style = get_theme_stylebox("panel").duplicate()
	add_theme_stylebox_override("panel", _style)
	_base_color = _style.bg_color

	# slide in from the left while fading in
	var t := create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(self, "modulate:a", 1.0, 0.15).from(0.0)
	t.tween_property(self, "position:x", 0.0, 0.15).from(-SLIDE_DIST)


func _process(delta: float) -> void:
	if _leaving or _fade_tween:
		return
	timer -= delta
	if timer <= 0.0:
		_fade_out()


func add_one() -> void:
	Amount += 1
	_update_label()
	timer = HOLD_TIME
	# cancel a fade that already started
	if _fade_tween:
		_fade_tween.kill()
		_fade_tween = null
	modulate.a = 1.0
	_bump()
	_flash()


func is_leaving() -> bool:
	return _leaving


func _update_label() -> void:
	amount.text = "x%d" % Amount


func _bump() -> void:
	amount.pivot_offset = amount.size / 2.0
	if _bump_tween:
		_bump_tween.kill()
	amount.scale = Vector2.ONE * 1.25
	_bump_tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_bump_tween.tween_property(amount, "scale", Vector2.ONE, 0.12)


func _flash() -> void:
	if _flash_tween:
		_flash_tween.kill()
	_style.bg_color = _base_color.lightened(0.2)
	_flash_tween = create_tween()
	_flash_tween.tween_property(_style, "bg_color", _base_color, 0.2)


func _fade_out() -> void:
	_fade_tween = create_tween()
	_fade_tween.tween_property(self, "modulate:a", 0.0, FADE_TIME)
	_fade_tween.tween_callback(_collapse)


# swap self for an empty spacer of the same height and shrink it,
# so the slots below slide up instead of jumping
func _collapse() -> void:
	_leaving = true
	var parent := get_parent()
	var spacer := Control.new()
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	spacer.custom_minimum_size.y = size.y
	parent.add_child(spacer)
	parent.move_child(spacer, get_index())
	queue_free()

	var t := spacer.create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(spacer, "custom_minimum_size:y", 0.0, 0.15)
	t.tween_callback(spacer.queue_free)
