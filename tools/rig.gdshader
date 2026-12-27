shader_type canvas_item;
varying vec4 tint;
void vertex() {
	tint=COLOR;
}
void fragment(){
	vec4 s=texture(TEXTURE,UV);
	if(min(s.r,s.b)-s.g>.19)discard;
	COLOR=vec4(round(s.rgb*tint.rgb*28.)/28.,1.);
}
