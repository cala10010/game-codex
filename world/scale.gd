extends RefCounted
## 1 metre = 1 world unit. Only billboards need the vertical projection factor.
## Horizontal geometry and floor plans keep real dimensions in XZ.
const PITCH := 32.
const DECK_PITCH := 39.
const VERTICAL := .8480481  # cos(32°)
const ALTITUDE := .5299193  # sin(32°)
const PX_PER_M := 70.
const CAMERA := [12.5, 8.8, 5.7]
const SHIP_BEAM := 7.26
const CAFE_WIDTH := 3.38
const WEST_WALL := -32.
const THEATRE_X := -21.
const STATURE := {
	"lumi":1.61,"selene":1.74,"rian":1.85,
	"ferryman":1.76, "sana":1.73, "post":1.25,
	"hero": 1.71,
	"aya": 1.67,
	"ahe": 1.64,
	"pilot": 1.69,
	"su": 1.5,
	"captain": 1.79,
	"lin": 1.14,
	"tang": 1.15,
	"mian": 1.12,
	"clock": 1.53,
	"eve": 1.55,
	"mia": 1.7,
	"courier": 1.66,
	"singer": 1.73,
	"baili": 1.19,
	"lizi": 1.23,
	"xiaoye": 1.61,
	"yun": 1.70,
	"zhixia": 1.65,
	"cat": .54,
	"drone": 1.27
}


static func height_of(who: String) -> float:
	return STATURE[who] * VERTICAL


static func to_pixels(length_m: float, zoom: float, screen_height := 810.) -> float:
	return length_m * screen_height / zoom
