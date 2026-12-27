// The same lamp positions affect decks, hulls, props and passing sprites.
// Coordinates are world X,Z, light height and falloff radius.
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
 return sum;
}
