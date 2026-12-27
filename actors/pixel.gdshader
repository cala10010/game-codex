shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D sheet_tex : source_color, filter_linear_mipmap;
uniform vec2 resolution;
uniform float cell;
uniform bool keyed;
void fragment(){
	vec2 texel = (floor(UV*resolution/cell)+0.5)*cell;
	vec4 p=textureLod(sheet_tex,texel/resolution,max(0.,log2(cell)-.85));
	if (p.a < .58 || (keyed && min(p.r,p.b)-p.g>.19)) discard;
	vec3 c=p.rgb;
	if(keyed) c.b=min(c.b,max(c.r,c.g)+.25);
	ALBEDO=round(c*32.)/32.*COLOR.rgb;
}
