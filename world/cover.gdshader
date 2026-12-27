shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix;
#define FADE_SPRITE
uniform float opacity = 1.;
uniform vec3 anchor_feet;
uniform bool plan_view = false;
#include "res://world/cutout.gdshaderinc"
