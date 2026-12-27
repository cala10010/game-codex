shader_type canvas_item;
uniform float step_size=1.;
void fragment(){
	vec2 xy=(floor(UV/TEXTURE_PIXEL_SIZE/step_size)+.5)*step_size;
	vec4 s=textureLod(TEXTURE,xy*TEXTURE_PIXEL_SIZE,0.);
	if(s.a<.62 || min(s.r,s.b)-s.g>.20)discard;
	COLOR=vec4(round(s.rgb*40.)/40.,1.);
}
