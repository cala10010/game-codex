shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
#include "res://world/lamplight.gdshaderinc"
uniform bool walker=false;
varying vec2 drift;
void vertex(){
 // Follow a moving light gradient without moving the contact patch at the feet.
 vec2 origin=MODEL_MATRIX[3].xz;
 vec2 away=vec2(-.24,.23);
 if(quay_orbit.w>.5)away+=skylight(MODEL_MATRIX[3].xyz)*vec2(quay_orbit.y*2.34,1.26);
 for(int i=0;i<light_count;i++){
  vec2 d=origin-fixtures[i].xy;
  float r=fixtures[i].w;
  away+=d*max(0.,1.-dot(d,d)/(r*r));
 }
 drift=away/max(.84,length(away));
 if(walker)VERTEX.xz*=2.55;
}
void fragment(){
 vec2 local=(UV-.5)*(walker?2.55:1.);
 float foot=1.-smoothstep(.10,.52,length(local));
 float shade=.75*foot;
 if(!walker){
  float base=length(vec2(max(0.,abs(local.x)-.28)*2.1,local.y));
  shade=.52*(1.-smoothstep(.01,.51,base));
 }
 if(walker){
  vec2 axis=normalize(drift+vec2(.0001));
  vec2 offset=vec2(local.x,local.y*.54);
  float along=dot(offset,axis);
  float width=abs(dot(offset,vec2(-axis.y,axis.x)));
  float reach=.35+.35*length(drift);
  float cast=(1.-smoothstep(.01,reach,along))*smoothstep(-.14,.08,along);
  shade+=.42*cast*(1.-smoothstep(.08,.29,width))*(1.-foot);
 }
 ALBEDO=vec3(.009,.016,.039);
 ALPHA=shade;
}
