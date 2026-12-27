uniform sampler2D page : source_color, filter_linear_mipmap;
uniform float tile = 1.;
uniform bool clean_alpha = false;
uniform bool span_clip = false;
uniform float animate = 0.;
uniform vec2 anchor;
uniform vec2 extent;
#include "res://world/lamplight.gdshaderinc"
varying vec3 point;
void vertex(){point=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment() {
	if (span_clip && abs(point.x)>7.13)discard;
	vec2 dims = vec2(textureSize(page, 0));
	vec2 uv = UV * dims;
	vec2 local = (uv - anchor) / max(vec2(1.), extent);
	// Vegetation only sways at the tips. Keep the roots fixed.
	if (animate > 0.) {
		uv.x += extent.x * animate * pow(clamp(1. - local.y, 0., 1.), 2.)
			* sin(TIME*1.86 + local.y*2.1 + local.x*.7);
	} else if (animate < 0.) {
		// Machine wings beat symmetrically around the thorax.
		uv.y += extent.y * sin(TIME*23.) * .089 * smoothstep(.07, .45, abs(local.x-.5));
	}
	float lod = max(0., log2(tile) + .04);
	vec2 coord = (floor(uv / tile) + .5) * tile / dims;
	vec4 texel = textureLod(page, coord, lod);
	vec3 c = texel.rgb;
	if (clean_alpha) {
		if (texel.a < .62) discard;
	} else {
	float spill = min(c.r, c.b) - c.g;
	if (spill > .23 || (c.r > .62 && c.b > .65 && c.g < .39)) discard;
	c.rb -= vec2(max(0., spill - .08)) * .76;
	c.b = min(c.b, max(c.g, c.r) + .31);
	}
	ALBEDO = round(c*42.) / 42. * COLOR.rgb;

#ifdef FADE_SPRITE
	ALPHA = opacity;
#endif
	vec3 light=bounce(point);
	ALBEDO=ALBEDO*(vec3(.954,.975,1.)+.19*light)+.045*light;
}
