shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;
uniform float intensity=0.;
void fragment(){
 vec2 d=abs(UV-.5);
 float core=1.-step(.071,max(d.x,d.y));
 float halo=pow(max(0.,1.-length(d)*2.),3.);
 ALBEDO=mix(vec3(.57,1.,.36),vec3(1.,.98,.69),core);
 ALPHA=intensity*(.79*core+.32*halo);
}
