shader_type canvas_item;
void fragment(){
	vec4 s=texture(TEXTURE,UV);
	if(s.a<.61 || min(s.r,s.b)-s.g>.24)discard;
	COLOR=vec4(s.rgb,1.);
}
