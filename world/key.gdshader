shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D page : source_color,filter_linear;
void fragment() {
	vec3 c=texture(page,UV).rgb;
	if(min(c.r,c.b)-c.g>.21 || (c.r>.52 && c.b>.57 && c.g<.35)) discard;
	ALBEDO=c*COLOR.rgb;
}
