// The same lamp positions affect decks, hulls, props and passing sprites.
// Coordinates are world X,Z, light height and falloff radius.
global uniform vec4 quay_orbit;
// Sun projected through two unequal openings, measured on the deck plane.
// Samples on the hull and characters sit in the same penumbra as the floor.
float skylight(vec3 p){
 if(quay_orbit.w<.5)return 0.;
 bool upper=p.z< -7.2;
 float depth=p.z+(upper?16.45:4.45);
 float high=p.y-(upper?1.43:0.);
 float reach=depth+high*.88;
 float x=p.x-quay_orbit.y*reach;
 float penumbra=.62+clamp(depth,0.,12.)*.085;
 float wide=1.-smoothstep(2.43,2.43+penumbra,abs(x-(upper?-1.39:-.48)));
 float narrow=1.-smoothstep(1.18,1.18+penumbra,abs(x-(upper?-17.31:-10.72)));
 float drop=1.-smoothstep(3.6,11.8,reach);
 return max(wide,.62*narrow)*drop*quay_orbit.x;
}
vec3 sunbeam(){
 return mix(vec3(.68,.82,1.),vec3(1.,.58,.24),quay_orbit.z);
}
uniform int light_count = 0;
uniform vec4 fixtures[16];
uniform vec3 hues[16];
vec3 bounce(vec3 p) {
 vec3 sum=vec3(0.);
 for(int i=0;i<light_count;i++){
  vec4 f=fixtures[i];
  vec3 d=(p.xzy-f.xyz)/f.w;
  float fall=max(0.,1.-dot(d,d));
  float warm=step(hues[i].b,hues[i].r);
  float flicker=1.+warm*(.036*sin(3.7*TIME+f.x)+.027*sin(7.6*TIME+f.y));
  sum+=hues[i]*fall*fall*flicker;
 }
 if(quay_orbit.w>.5)sum+=sunbeam()*skylight(p)*.63;
 return sum;
}
