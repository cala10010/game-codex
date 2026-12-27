shader_type canvas_item;
render_mode unshaded;
uniform sampler2D frame : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform bool use_focus = true;
uniform float wide_view = 1.;
uniform float night = 0.;
uniform float dusk = 0.;
uniform vec2 center = vec2(.5);
uniform bool lamp = false;
uniform bool cave = false;
void fragment(){
	vec2 uv = SCREEN_UV;
	// A close view brings the back row of residents up to the top of the frame.
	float far_blur = 1. - smoothstep(.0, mix(.086, .32, wide_view), uv.y);
	float near_blur = smoothstep(mix(.90, .706, wide_view), 1., uv.y);
	float lod = use_focus ? 1.36 * far_blur + 2.48 * near_blur : 0.;
	vec3 s = textureLod(frame, uv, lod).rgb;
	vec3 l = textureLod(frame, uv, 3.6).rgb;
	vec3 bleed = max(vec3(0.), l - .40);
	s += bleed * bleed * 1.28;
	s = mix(s, vec3(.051,.085,.164), near_blur * .19);
	s = mix(vec3(.02,.048,.092), s, .988);
	// Only the world is graded. Portraits, dialogue and status bars stay neutral.
	float pool=1.-smoothstep(.03,lamp ? .36 : .19,length((uv-center)*vec2(1.7778,1.)));
	float lit=smoothstep(.39,.87,max(s.r,max(s.g,s.b)));
	float darkness=(cave ? .53 : night)* (1.-.78*lit) * (1.-pool*.76);
	s*=mix(vec3(1.),vec3(.52,.68,.93),darkness);
	s+=vec3(.011,.017,.059)*darkness;
	s+=vec3(.043,.020,.004)*dusk;
	if(lamp) s+=vec3(.112,.081,.038)*pool*max(night,float(cave));
	COLOR = vec4(s, 1.);
}
