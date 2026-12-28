shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_add;
#include "res://world/sightline.gdshaderinc"
uniform bool on_canopy=false;
uniform vec4 light_color : source_color = vec4(1.);
void fragment(){
 float radius=length(UV-.5)*2.;
 float a=pow(max(0.,1.-radius),3.);
 ALBEDO=light_color.rgb;
 float fade=1.;
 if(on_canopy){
  fade=smoothstep(-.015,.55,canopy_limit(CAMERA_POSITION_WORLD,INV_VIEW_MATRIX[2].z)-NODE_POSITION_WORLD.y);
 }
 ALPHA=a*light_color.a*fade;
}
