shader_type canvas_item;
render_mode unshaded;
void fragment() {
	vec4 x = texture(TEXTURE,UV);
	float key = min(x.r,x.b)-x.g;
	if (key > .27) discard;
	x.rb -= min(x.rb,vec2(max(key-.09,0.))*.88);
	// Teal medkit for the expedition service.
	if (UV.x>.75 && UV.y>.50 && UV.y<.75 && x.r-x.g>.13 && x.r-x.b>.18) {
		x.rgb = vec3(x.g, x.r*.9, x.r*.8);
	}
	COLOR=x*COLOR;
}
