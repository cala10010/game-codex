shader_type spatial;
render_mode unshaded, cull_disabled;
#include "res://world/terrain.gdshaderinc"
#include "res://world/lamplight.gdshaderinc"
uniform bool orbital=false;
varying vec3 wp;
void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 // Slice the near window frame away as the camera climbs through it.
 if(orbital && wp.z>-4.67 && wp.z<-.9 && wp.y>1.54){
  if(CAMERA_POSITION_WORLD.y>30.)discard;
  float deck=CAMERA_POSITION_WORLD.z-25.44;
  if (deck< -5.2 && wp.y>max(1.54,7.5+1.62*(deck+5.2)))discard;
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
 c+=bounce(wp)*(.13+.63*c);
 ALBEDO=mix(c,base,smoothstep(.68,.95,max(base.r,base.g)));
}
