shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D plate : repeat_enable,filter_linear_mipmap;
uniform bool rain;
uniform int location = 0;
uniform float sun = 1.;
uniform float drizzle = 1.;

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
 vec2 p=world_pos.xz;
 vec2 tex=p/vec2(2.38,1.69);
 // Derivatives on the unquantized UVs keep the mip level stable while walking.
 float grain=texture(plate,tex,.42).r;
 float m=hash21(floor(tex))*.074+.964;
 // Coherent ripples instead of independent 1px random strips.
 float wave=sin(p.y*22. + .6*sin(p.x*5.1))*sin(p.y*7.13+p.x);
 float rough=.58+.115*wave+.044*sin(p.y*38.+p.x*3.2);
 float shift=.065*wave;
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
  if (puddle>.00) color+=vec3(.18,.3,.3)*rough*puddle;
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
 if(location==0 && p.x < -10.) {
  vec2 b = p-vec2(-21., .9);
  color=mix(color,vec3(.22,.13,.19)+.11*vec3(.4,.58,1.)*streak(b,vec2(4.,3.)),smoothstep(10.,15.,-p.x));
  color+=vec3(.73,.31,.08)*rough*streak(b-vec2(0.,.5),vec2(3.8,2.7));
  color+=vec3(.9,.33,.11)*rough*streak(t-vec2(-14.,-.4),vec2(1.1,4.6));
  if(abs(length(b/vec2(1.,1.8))-2.9)<.035)color=vec3(.93,.64,.33);
 }
 if(location==2){
  float plank=floor(p.y*2.7);
  float board=hash21(vec2(floor((p.x+mod(plank,2.))/3.8),plank));
  color=vec3(.235,.17,.145)+vec3(.087,.079,.065)*board+vec3(.09,.155,.186)*rough;
  if(fract(p.y*2.7)<.087 || fract((p.x+mod(plank,2.))/3.8)<.008)color*=.70;
  grain=.43; m=.99;
  color+=vec3(.75,.34,.1)*rough*(streak(t-vec2(-10.,-4.),vec2(.93,4.))+streak(t-vec2(-1.3,-4.),vec2(1.3,3.4))+streak(t-vec2(9.,2.),vec2(.6,4.)));
  if(p.x > -6.85 && p.x<-.01 && p.y>2.45 && p.y<6.41) color=mix(color,vec3(.09,.33,.31),.4);
 }
 if(location==3){color *= vec3(.74,.85,.95);color+=vec3(.88,.14,.01)*rough*streak(t-vec2(4.,.0),vec2(1.25,4.));}
 if(location==4){
  color=vec3(.58,.69,.81)+.10*m+.09*rough;
  if(abs(p.y-2.5)>2.3) color=mix(color,vec3(.17,.29,.49),.72);
  if(abs(abs(p.y-2.5)-2.3)<.075 || abs(length((p-vec2(1.,1.))/vec2(1.,.9))-3.85)<.06) color=vec3(.96,.73,.40);
  color+=(vec3(.4,.45,.55)*streak(t-vec2(2.,2.),vec2(.56,5.))+vec3(.1,.56,.71)*streak(t-vec2(8.,.6),vec2(1.3,4.)))*rough;
 }
 if(location==7) {
  color=vec3(.142,.112,.221)+.084*rough;
  color+=vec3(.82,.31,.13)*rough*streak(t-vec2(-1.,.6),vec2(2.7,6.));
  color+=vec3(.85,.41,.12)*rough*streak(t-vec2(9.1,.3),vec2(2.2,6.));
  color+=vec3(.14,.55,.84)*rough*streak(t-vec2(-8.4,1.3),vec2(1.6,3.));
  if(abs(p.y-5.41)<.05||abs(p.y-5.69)<.03)color=vec3(.94,.68,.36);
 }
 if(location==8) {
  vec2 c = p-vec2(2.55,1.);
  float d = length(c);
  float dial = abs(fract(atan(c.y, c.x+.0001)*9.5492966+.5)-.5);
  grain = mix(grain,.48,.74);
  color=vec3(.072,.155,.239)+.014*rough+.032*cos(d*3.);
  color+=vec3(.32,.25,.16)*streak(t-vec2(0.,-2.2),vec2(1.5,4.6))*rough;
  if(abs(d-4.04)<.058 || abs(d-4.41)<.029 || abs(d-1.08)<.046 || abs(d-1.25)<.027 || (d>3.68 && d<4.03 && dial<.065)){
    color=vec3(.91,.66,.34);
  }
  float alt=abs(fract(atan(c.y, c.x+.0001)*1.909859+.5)-.5);
  if (d>1.25 && d<3.41 && alt*d<.051)color=vec3(.24,.54,.64);
  float dots=min(length(p-vec2(-5.22,-1.72)),min(length(p-vec2(9.63,-1.64)),length(p-vec2(1.96,5.11))));
  if(abs(dots-.84)<.036)color=vec3(.97,.74,.44);
  if(d>4.56)color+=vec3(.064,.20,.24)*rough*(.8+.3*sin(p.y*4.+p.x));
 }
 if(location==5 || location==6){
  vec2 s=t-vec2(2.,.45);
  float d=length(s);
  color=vec3(.10,.08,.18)+vec3(.14,.05,.25)*(sin(p.x*.6)+1.)*.5;
  if(location==6)color=vec3(.025,.076,.127)+vec3(.16,.1,.18)*hash21(floor(p*1.27));
  if(abs(d-3.7)<.04 || abs(d-3.84)<.06)color=vec3(.4,.49,.58);
  color+=vec3(.07,.64,.71)*rough*streak(s,vec2(2.2,4.));
  color+=vec3(.33,.11,.32)*streak(t-vec2(-5.,.42),vec2(2.,3.));
 }
 if(location==1 || location==2 || location==3) { color *= mix(vec3(.65,.77,1.),vec3(1.15,1.11,.99),sun);color+=vec3(.035,.087,.088)*rough*drizzle; }
 if(location==9){
  grain=.45; m=1.;
  vec2 b=vec2(p.x*1.23,p.y*1.52);
  b.x+=.5*mod(floor(b.y),2.);
  vec2 seam=abs(fract(b)-.5);
  float tile=hash21(floor(b));
  color=mix(vec3(.55,.40,.31),vec3(.72,.56,.4),tile);
  if(max(seam.x,seam.y)>.473) color*=.8;
  if(abs(p.y-2.4)<.15 || abs(p.y-2.4)>3.17&&abs(p.y-2.4)<3.33)color=mix(color,vec3(.066,.31,.37),.68);
  float plaza=length(p-vec2(1.18,-.42));
  if(abs(plaza-2.85)<.10||abs(plaza-3.09)<.038)color=vec3(.19,.38,.39);
  if(plaza<2.73)color*=vec3(.92,.94,.9);
  float glow=.43*smoothstep(-1.8,4.,sin(p.x*.83+p.y*.73)+sin(p.x*1.25-p.y*.29));
  color*=.83+glow;
  color+=vec3(.28,.19,.073)*streak(p-vec2(-.87,-2.),vec2(5.3,4.7));
  if(world_pos.y<-.1){
   float ripple=sin(p.y*20.+2.9*sin(p.x*6.+TIME*.55)-TIME*1.73)*sin(p.y*12.+p.x*2.+TIME*.33);
   color=vec3(.04,.29,.35)+vec3(.03,.27,.25)*(.55+.45*ripple);
   if (ripple>.65)color+=vec3(.41,.32,.15);
  }
 }
 if(location==10){
  grain=.50; m=1.;
  vec2 rect=abs(fract(p/vec2(2.9,1.8))-.5);
  color=vec3(.06,.127,.23)+vec3(.05,.11,.15)*streak(p-vec2(-1.,1.),vec2(12.,5.));
  if(max(rect.x,rect.y)>.491)color*=.59;
  float radial=length(p-vec2(2.,-.28));
  color+=vec3(.038,.255,.52)*rough*streak(p-vec2(2.,-2.35),vec2(1.82,6.5));
  if(abs(radial-3.67)<.04||abs(radial-3.24)<.026||abs(abs(p.y-.5)-4.49)<.036)color=vec3(.44,.78,.91);
  if(abs(radial-5.38)<.052)color=vec3(.92,.53,.36);
  color+=vec3(.26,.148,.236)*streak(p-vec2(10.,.15),vec2(1.25,3.26));
 }
 float finish = mix(.59,1.29,grain);
 ALBEDO=edge*color*finish*m+vec3(.022,.042,.056)*rough;
}
