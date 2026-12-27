shader_type canvas_item;
render_mode unshaded;
void fragment(){
	vec4 c = texture(TEXTURE,UV);
	float key = min(c.r, c.b)-c.g;
	if (key>.28) discard;
	c.rb-=min(c.rb,vec2(max(key-.115,0.))*.79);
	COLOR=vec4(c.rgb*COLOR.rgb,c.a*COLOR.a);
}
