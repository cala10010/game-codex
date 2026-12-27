shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D page : source_color,filter_linear_mipmap;
void fragment() {
	vec3 c=texture(page,UV,-0.48).rgb;
	if(min(c.r,c.b)-c.g>.21 || (c.r>.52 && c.b>.57 && c.g<.35)) discard;
	c.b=min(c.b,max(c.g,c.r)+.26);
 ALBEDO=c*COLOR.rgb;
}
