shader_type spatial;
render_mode unshaded, cull_disabled;
#include "res://world/terrain.gdshaderinc"
#include "res://world/lamplight.gdshaderinc"
#include "res://world/sightline.gdshaderinc"
uniform bool orbital=false;
uniform bool cutaway=false;
uniform bool architecture=false;
uniform vec3 feet;
varying vec3 wp;
void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 if(cutaway && CAMERA_POSITION_WORLD.y<30.){
  vec2 offset=(VIEW_MATRIX*vec4(wp-feet,0.)).xy;
  offset.y-=clamp(offset.y,.09,1.46);
  if(length(offset)<.66)discard;
 }
 // Slice the near window frame away as the camera climbs through it.
 if(orbital && wp.z>-4.87 && wp.z<-.9 && wp.y>1.54){
  if(wp.y>canopy_limit(CAMERA_POSITION_WORLD,INV_VIEW_MATRIX[2].z))discard;
 }
 vec3 base=COLOR.rgb;
 vec2 edge=min(UV,1.-UV)*UV2;
 vec2 p=wp.xz + vec2(.0,-wp.y);
 vec2 uv=(floor(p*36.)+.5)/36.;
 bool wood=base.r>base.b*1.42 && base.r<.72 && base.g>.21;
 vec3 ink=surface(uv/(wood?vec2(3.3,3.6):vec2(3.25,3.15)),vec2(float(wood),0.),1.37);
 float grain=clamp((luma(ink)-.26)*2.75,-.65,.44);
 float key=1.;
 if(UV2.x>.08 && UV2.y>.08){
  key*=.69+.31*smoothstep(.0,.039,min(edge.x,edge.y));
  if(edge.y<.039 && UV.y>.5) key+=.36;
  if(edge.x<.024 && UV.x<.5)key+=.17;
 }
 vec3 c=base*(1.+grain)*key;
 vec3 spill=bounce(wp);
 if(architecture)spill*=.24;
 if(orbital){
  // Matte treads should show the nosing even beside the two landing lamps.
  float steps=step(-8.71,wp.z)*(1.-step(-3.46,wp.z));
  float wing=min(abs(wp.x-11.43),min(abs(wp.x+.62),abs(wp.x+13.51)));
  if(wing<1.49 && steps>.5){
   spill*=.31;
   float tread=smoothstep(.11,.34,base.b);
   c=mix(c,c*vec3(.44,.55,.69)+ink*vec3(.14,.19,.22),tread);
   c*=1.-.42*smoothstep(.71,1.36,wing);
  }
 }
 c+=spill*(.13+.63*c);
 ALBEDO=mix(c,base,smoothstep(.68,.95,max(base.r,base.g)));
}
