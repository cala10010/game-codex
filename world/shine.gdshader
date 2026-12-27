shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_add;
uniform vec4 light_color : source_color = vec4(1.);
void fragment(){
 float radius=length(UV-.5)*2.;
 float a=pow(max(0.,1.-radius),3.);
 ALBEDO=light_color.rgb;
 ALPHA=a*light_color.a;
}
