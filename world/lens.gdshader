shader_type canvas_item;
render_mode unshaded;
uniform sampler2D frame : hint_screen_texture, repeat_disable, filter_linear_mipmap;
void fragment(){
	vec2 uv=SCREEN_UV;
	float far_blur=1.-smoothstep(.0,.32,uv.y);
	float near_blur=smoothstep(.706,1.,uv.y);
	vec3 s=textureLod(frame,uv,1.36*far_blur+2.48*near_blur).rgb;
	vec3 l=textureLod(frame,uv,3.6).rgb;
	vec3 bleed=max(vec3(0.),l-.40);
	s+=bleed*bleed*1.28;
	s=mix(s,vec3(.051,.085,.164),near_blur*.19);
	s=mix(vec3(.02,.048,.092),s, .988);
	COLOR=vec4(s,1.);
}
