shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix;
#define FADE_SPRITE
uniform float opacity = 1.;
#include "res://world/cutout.gdshaderinc"
