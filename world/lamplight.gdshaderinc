// The same lamp positions affect decks, hulls, props and passing sprites.
// Coordinates are world X,Z, light height and falloff radius.
uniform int light_count = 0;
uniform vec4 fixtures[12];
uniform vec3 hues[12];
vec3 bounce(vec3 p) {
 vec3 sum=vec3(0.);
 for(int i=0;i<light_count;i++){
  vec4 f=fixtures[i];
  vec3 d=(p.xzy-f.xyz)/f.w;
  float fall=max(0.,1.-dot(d,d));
  sum+=hues[i]*fall*fall;
 }
 return sum;
}
