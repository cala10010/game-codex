shader_type canvas_item;
render_mode unshaded;
uniform sampler2D frame : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform bool use_focus = true;
uniform float wide_view = 1.;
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
	COLOR = vec4(s, 1.);
}
