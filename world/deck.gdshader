shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D plate : repeat_enable,filter_nearest;
uniform bool rain;
uniform float width = 1.0;
varying vec3 world_pos;
float hash21(vec2 p){
 vec3 r=fract(p.xyx*vec3(.1031,.1030,.0973));
 r+=dot(r,r.yzx+33.33);
 return fract((r.x+r.y)*r.z);
}
float streak(vec2 p,vec2 s) {
 vec2 d=p/s;
 return 1.0/(1.0+dot(d,d));
}
void vertex(){
 world_pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
 vec2 p=floor(world_pos.xz*44.)/44.;
 vec2 tex=p/vec2(2.,1.45);
 float grain=texture(plate,tex).r;
 float m=hash21(floor(tex))*.23+.87;
 float fleck=hash21(floor(p*vec2(4.,30.)));
 float rough=.19+.81*fleck;
 float shift=(hash21(vec2(p.y,1.))-.5)*.47;
 vec2 t=p+vec2(shift,0.);
 vec3 color;
 float strip=abs(abs(p.y-1.)-4.6);
 if(rain){
  vec2 b=vec2(mod(p.x+5.,10.)-5.,p.y);
  color=mix(vec3(.055,.108,.15),vec3(.27,.42,.415),.55+.45*sin(p.x*.8+.7));
  color*=.82+m*.18;
  color+=vec3(.21,.34,.32)*rough*streak(b,vec2(1.3,5.));
  float lamp=streak(vec2(abs(t.x)-7.6,t.y+1.3),vec2(.33,4.));
  color+=vec3(.9,.32,.12)*lamp*rough;
  float puddle=sin(.96*p.x+.64*p.y)*cos(.6*p.y-.4*p.x);
  if (puddle>.08) color+=vec3(.18,.3,.3)*rough*puddle;
  if(strip<.12 || abs(abs(p.y-.85)-1.95)<.08) color=mix(color,vec3(.95,.55,.13),step(.38,fract((p.x+p.y)*1.2))*.84);
 }else{
  color=mix(vec3(.085,.117,.205),vec3(.23,.32,.44),.8*smoothstep(-2.,3.,p.y));
  color+=vec3(.13,.24,.32)*streak(p+vec2(.0,3.),vec2(4.,5.));
  vec2 q=t-vec2(-6.7,.35);
  color+=vec3(.66,.27,.05)*streak(q,vec2(3.3,2.7));
  color+=vec3(1.,.51,.13)*rough*(streak(q-vec2(1.6,1.),vec2(.52,3.4))+streak(q-vec2(-1.5,1.),vec2(.4,4.)));
  color+=vec3(.33,.35,.31)*rough*streak(t-vec2(-1.3,-1.),vec2(.65,5.));
  color+=vec3(.06,.54,.78)*rough*streak(t-vec2(7.,0.),vec2(1.,4.));
  float runway=length(p-vec2(6.,-1.));
  if(abs(runway-4.5)<.055 || abs(runway-4.67)<.021)color=mix(color,vec3(.87,.67,.4),.72);
  if(abs(p.y-5.15)<.052||abs(p.y-5.39)<.044||abs(p.y+3.68)<.048)color=vec3(.82,.51,.19);
  if(abs(p.y-5.9)<.21) color=mix(color,vec3(.88,.57,.24),step(.5,fract((p.x+p.y)*1.45))*.75);
 }
 float edge=1.-.52*smoothstep(4.7,7.,p.y);
 if(!rain){
  float ship=length((p-vec2(6.5,-.6))/vec2(3.65,2.14));
  float cafe=length((p-vec2(-6.72,-.49))/vec2(3.,1.76));
  color*=1.-.81*(1.-smoothstep(.42,1.1,ship))-.72*(1.-smoothstep(.57,1.1,cafe));
  color+=vec3(.53,.18,.045)*streak(t-vec2(-6.3,1.54),vec2(1.64,.67))*(.91+.09*sin(TIME*2.4));
  color+=vec3(.061,.21,.38)*streak(t-vec2(6.25,2.54),vec2(.28,2.6))*rough;
 }else{
  color*=1.-.82*(1.-smoothstep(.29,1.1,length((p-vec2(14.98,-.89))/vec2(4.,2.1))));
 }
 ALBEDO=edge*color*mix(.28,1.5,grain)*m+vec3(.032,.06,.08)*rough;
}
