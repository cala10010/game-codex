shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D sheet_tex : source_color, filter_nearest;
uniform float lift = 0.;
uniform vec2 tile_size = vec2(104., 128.);

#include "res://world/lamplight.gdshaderinc"
varying vec3 point;
void vertex(){point=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment() {
	vec2 res = vec2(textureSize(sheet_tex, 0));
	vec2 p = UV * res;
	float row = mod(p.y, tile_size.y);
	// Insert a line of jacket pixels while inhaling. The head moves as one
	// pixel cluster, and the belt, knees, and boot soles never move.
	p.y += lift * (1. - smoothstep(39., 62., row));
	vec4 c = textureLod(sheet_tex, (floor(p) + .5) / res, 0.);
	if (c.a < .61) discard;
	ALBEDO = c.rgb * COLOR.rgb;
	vec3 light=bounce(point);
	// A little skylight in the midtones keeps dark cloth legible beside lit props.
	ALBEDO+=vec3(.045,.062,.082)*sqrt(max(ALBEDO,vec3(0.)))*(1.-clamp(ALBEDO,vec3(0.),vec3(1.)));
	ALBEDO=ALBEDO*(vec3(.972,.986,1.)+.16*light)+.034*light;
}
