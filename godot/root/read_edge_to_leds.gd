extends Node

## Script for controlling the LED lights by looking at the edge columns of the
## viewport. This works by extending the screen 2 pixels to the side (and
## offsetting it by 1 pixel to compensate) and averaging the extra columns in
## one segment per LED. These colors are sent through a signal to the Raspberry
## Pi.
##
## This script can be used on any node with the extra size, preferrably as
## high up in the hirerarchy. [b]Only one script should be active at any given
## time![/b]

## Sample columns inside the screen instead of the off-screen edge columns.
@export var ambilight = false
## How many pixels in from each edge to sample when [member ambilight] is on.
@warning_ignore("integer_division")
@export var ambilight_inset: int = Global.screen_width / 4

const LEDS_PER_SIDE = 16
const LED_COUNT = LEDS_PER_SIDE * 2

var leds: Array = Array()

func _init():
	leds.resize(LED_COUNT)
	leds.fill(Color.BLACK)

func _process(_delta):
	var image := get_viewport().get_texture().get_image()
	var inset: int = ambilight_inset if ambilight else 0

	var right := _sample_column(image, image.get_width() - 1 - inset)
	var left := _sample_column(image, inset)

	# The strip runs up the right column and then down the left one
	for i in LEDS_PER_SIDE:
		leds[i] = right[LEDS_PER_SIDE - 1 - i]
		leds[LEDS_PER_SIDE + i] = left[i]

	RpiGpio.emit_signal("LedStripUpdate", leds)

## Averages column [param x] of [param image] into [constant LEDS_PER_SIDE]
## colors, one per equally tall segment, ordered from top to bottom.
func _sample_column(image: Image, x: int) -> Array[Color]:
	var column := image.get_region(Rect2i(x, 0, 1, image.get_height()))
	column.convert(Image.FORMAT_RGBA8)
	var data := column.get_data()
	var height := column.get_height()

	var colors: Array[Color] = []
	for led in LEDS_PER_SIDE:
		@warning_ignore("integer_division")
		var start: int = led * height / LEDS_PER_SIDE
		@warning_ignore("integer_division")
		var end: int = (led + 1) * height / LEDS_PER_SIDE

		var r := 0
		var g := 0
		var b := 0
		for y in range(start, end):
			var offset := y * 4
			r += data[offset]
			g += data[offset + 1]
			b += data[offset + 2]

		var total := float((end - start) * 255)
		colors.append(Color(r / total, g / total, b / total))
	return colors
