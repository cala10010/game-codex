shader_type spatial;
render_mode unshaded, cull_disabled;
#include "res://world/terrain.gdshaderinc"
#include "res://world/rain.gdshaderinc"
#include "res://world/lamplight.gdshaderinc"
uniform bool rain;
uniform sampler2D apron:source_color,filter_linear_mipmap,repeat_disable;
uniform int location = 0;
uniform float sun = 1.;
uniform float drizzle = 1.;

varying vec3 world_pos;
// Contact at the sill stays put while the eave shadow sweeps across the deck.
float shelter_shadow(vec2 relative, float width, float reach){
 float z=max(relative.y,0.);
 float side=abs(relative.x-z*quay_orbit.y);
 float penumbra=.085+.18*z;
 float edge=1.-smoothstep(width-penumbra,width+penumbra,side);
 float shade=.38*(1.-smoothstep(.0,.42,z));
 shade+=.29*quay_orbit.x*(1.-smoothstep(.64*reach,reach,z));
 return edge*shade*smoothstep(-.56,-.13,relative.y);
}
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
 vec2 p=(floor(world_pos.xz*vec2(40.,25.))+.5)/vec2(40.,25.);
 vec3 metal=surface(p/vec2(7.93,8.7)+vec2(.18,.45),vec2(0.),1.48);
 float grain=clamp(.51+1.78*(luma(metal)-.274),.035,.95);
 float m=1.;
 float wave=sin(p.y*16.+sin(p.x*2.8))*cos(p.y*8.8+p.x);
 float rough=.54+.14*wave+.43*(grain-.5);
 vec2 t=p+vec2(.032*wave,0.);
 vec3 color;
 float edge=1.-.52*smoothstep(4.7,7.,p.y);
 vec3 pool=bounce(world_pos);
 if(rain){
  color=vec3(.145,.255,.264)+vec3(.11,.21,.177)*streak(t-vec2(0.,-1.),vec2(5.,4.));
  color+=vec3(.19,.32,.34)*rough*streak(t-vec2(-1.38,-2.),vec2(1.23,4.));
  color+=vec3(.13,.235,.20)*rough*streak(t-vec2(8.,0.),vec2(1.,6.));
  float strip=min(abs(abs(p.y-1.)-4.6),abs(abs(p.y-.85)-1.95));
  float caution=step(.53,fract((p.x+p.y)*1.08));
  if(strip<.096 && abs(p.x)<6.65 && grain>.37)
   color=mix(color,vec3(.82,.52,.21),caution*.6);
  color*=1.-.82*(1.-smoothstep(.29,1.1,length((p-vec2(14.98,-.89))/vec2(4.,2.1))));
  color*=.72+.28*smoothstep(-4.,-1.7,p.y);
 }else{
  color=mix(vec3(.106,.142,.212),vec3(.24,.32,.40),smoothstep(-3.,3.,p.y));
  color+=vec3(.10,.19,.30)*streak(p+vec2(0.,3.),vec2(4.,4.));
  vec2 q=t-vec2(-6.7,1.2);
  color+=vec3(.34,.142,.04)*streak(q,vec2(3.1,2.3));
  color+=vec3(.94,.46,.16)*rough*(streak(q-vec2(1.04,1.),vec2(.44,2.14))+streak(q-vec2(-1.26,.9),vec2(.3,2.75)));
  color+=vec3(.05,.33,.62)*rough*streak(t-vec2(7.,1.),vec2(1.,3.));
  float runway=length(p-vec2(6.,-1.));
  if(abs(runway-4.5)<.056 && grain>.35)color=mix(color,vec3(.91,.65,.32),.49);
  if(abs(p.y-5.24)<.077 && grain>.4)color=mix(color,vec3(.88,.57,.24),.62);
  if(abs(p.y-5.9)<.18 && grain>.36)color=mix(color,vec3(.88,.57,.24),step(.53,fract((p.x+p.y)*1.19))*.51);
  float ship=length((p-vec2(6.5,-.6))/vec2(3.65,2.14));
  float cafe=length((p-vec2(-6.72,-.49))/vec2(3.,1.76));
  color*=1.-.81*(1.-smoothstep(.42,1.1,ship))-.72*(1.-smoothstep(.57,1.1,cafe));
 }
 if(location==0){
  if(p.y < -4.48){
   vec3 planks=surface(p/vec2(7.44,5.65)+vec2(.12,.27),vec2(1.,0.),1.58);
   float rim=1.-smoothstep(-16.52,-14.,p.y);
   color=planks*vec3(.56,.58,.78)+vec3(.02,.036,.09);
   color+=vec3(.046,.152,.32)*pow(rim,1.7);
   color+=vec3(.34,.14,.036)*streak(t-vec2(-17.26,-13.91),vec2(2.78,2.37));
   color+=vec3(.25,.125,.011)*streak(t-vec2(3.2,-11.98),vec2(1.32,3.1));
   color+=vec3(.057,.155,.27)*streak(t-vec2(-6.51,-13.45),vec2(2.73,1.61));
   grain=.50;
  }else if (p.x < -14.){
   vec3 floorboards=surface(p/vec2(7.35,6.7),vec2(1.,0.),1.58);
   color=floorboards*vec3(.54,.46,.58)+vec3(.05,.018,.066);
   color+=vec3(.73,.31,.08)*rough*streak(t-vec2(-21.,.6),vec2(3.8,2.7));
   color+=vec3(.82,.29,.11)*rough*streak(t-vec2(-14.,-.4),vec2(1.1,4.6));
   grain=.5;
  }else{
   // One continuous hand-laid apron. Pin the timber panel to the kitchen
   // and the stencilled circle to its actual landing gear.
   float u = p.x < -6.76 ? mix(.01,.319,(p.x+14.)/7.24) : (p.x<6.71 ? mix(.319,.776,(p.x+6.76)/13.47) : mix(.776,.995,(p.x-6.71)/7.29));
   vec3 plates=textureLod(apron,vec2(u,(p.y+4.44)/11.34),.47).rgb;
   vec2 q=t-vec2(-6.69,1.16);
   vec3 indirect=vec3(.71,.81,.96)+.31*vec3(.42,.74,1.)*streak(p+vec2(0.,2.51),vec2(4.1,5.55));
   color=plates*indirect;
   color+=plates*(.023*wave*rough+.054*(grain-.48));
   color+=vec3(.075,.15,.32)*streak(t-vec2(.11,-2.33),vec2(1.42,4.49))*.66;
   color+=vec3(.32,.13,.044)*streak(q,vec2(2.32,2.67));
   color+=vec3(.57,.325,.16)*rough*(streak(q-vec2(1.02,.87),vec2(.49,2.17))+streak(q-vec2(-1.1,1.04),vec2(.36,2.63)));
   color+=vec3(.028,.27,.61)*rough*streak(t-vec2(6.73,1.35),vec2(1.14,3.2));
   color+=vec3(.03,.24,.49)*rough*streak(t-vec2(3.27,1.26),vec2(.32,2.24));
   color+=vec3(.35,.16,.045)*rough*streak(t-vec2(-3.91,.86),vec2(.53,1.45));
   float ship=length((p-vec2(6.5,-.5))/vec2(4.,2.02));
   float cafe=length((p-vec2(-6.67,-.42))/vec2(3.,1.77));
   color*=1.-.77*(1.-smoothstep(.35,1.17,ship))-.64*(1.-smoothstep(.56,1.2,cafe));
   color*=1.-.21*(1.-smoothstep(.26,1.,length((p-vec2(-3.42,-.28))/vec2(2.,1.21))));
   grain=clamp(.47+.18*(luma(plates)-.24),.22,.68);
  }
 }
 if(location==1){
  vec2 uv=vec2((p.x+20.)/40.,(p.y+4.7)/11.4);
  vec3 concrete=textureLod(apron,uv,.42).rgb;
  vec2 trim=vec2(.63,2.51);
  vec3 reflection=vec3(.047,.27,.29)*streak(t-vec2(-1.26,-2.82),vec2(2.33,2.95));
  reflection+=vec3(.034,.24,.21)*streak(t-vec2(7.64,.41),trim);
  reflection+=vec3(.06,.37,.37)*streak(t-vec2(-7.62,2.61),trim);
  reflection+=vec3(.69,.39,.067)*streak(t-vec2(15.49,.37),vec2(.89,2.78));
  float cloud=.8+.19*sin(.73*sin(p.x*.41)+p.x*.66+.64*p.y+.21*sin(TIME*.46));
  color=concrete*vec3(.79,.94,1.)*cloud+reflection*(.47+.04*wave)+vec3(.016,.052,.063);
  color*=1.-.41*streak(t-vec2(-8.09,2.55),vec2(.89,.46));
  color*=1.-.28*streak(t-vec2(-10.64,-3.16),vec2(.88,.73));
  color+=metal*.047;
  float hull=length((p-vec2(14.74,-.62))/vec2(3.65,1.72));
  float ship=length((p-vec2(-15.34,-1.95))/vec2(4.1,1.71));
  color*=1.-.73*(1.-smoothstep(.44,1.16,ship))-.71*(1.-smoothstep(.28,1.19,hull));
  grain=.50+clamp(.006*wave+(luma(concrete)-.34)*.27,-.15,.15);
 }
 if(location==2){
  vec3 timber=surface(p/vec2(6.7,4.58),vec2(1.,0.),1.38);
  color=timber*vec3(.72,.83,.96)+vec3(.016,.065,.083);
  grain=.48;
  color+=vec3(.75,.34,.1)*rough*(streak(t-vec2(-10.,-4.),vec2(.93,4.))+streak(t-vec2(-1.3,-4.),vec2(1.3,3.4))+streak(t-vec2(9.,2.),vec2(.6,4.)));
  if(p.x > -6.85 && p.x<-.01 && p.y>2.45 && p.y<6.41) color=mix(color,vec3(.09,.33,.31),.4);
 }
 if(location==3){color *= vec3(.74,.85,.95);color+=vec3(.88,.14,.01)*rough*streak(t-vec2(4.,.0),vec2(1.25,4.));}
 if(location==4){
  color=vec3(.48,.56,.66)+.048*m+.059*rough;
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
  grain=mix(grain,.45,.52); m=1.;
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
  grain=mix(grain,.50,.58); m=1.;
  vec2 rect=abs(fract(p/vec2(2.9,1.8))-.5);
  color=vec3(.06,.127,.23)+vec3(.05,.11,.15)*streak(p-vec2(-1.,1.),vec2(12.,5.));
  if(max(rect.x,rect.y)>.491)color*=.59;
  float radial=length(p-vec2(2.,-.28));
  color+=vec3(.038,.255,.52)*rough*streak(p-vec2(2.,-2.35),vec2(1.82,6.5));
  if(abs(radial-3.67)<.04||abs(radial-3.24)<.026||abs(abs(p.y-.5)-4.49)<.036)color=vec3(.44,.78,.91);
  if(abs(radial-5.38)<.052)color=vec3(.92,.53,.36);
  color+=vec3(.26,.148,.236)*streak(p-vec2(10.,.15),vec2(1.25,3.26));
 }
 float finish = mix(.34,1.61,grain);
 if(location==0){
  // Timber gives way to worn metal through a recessed service strip.
  float seam=abs(p.x+14.);
  if(p.y>=-4.48){
   // Reuse the apron's iron-bound plank edge, including its bolt heads.
   // The groove hides the material cut and interrupts the reflected light.
   if(seam<.235){
    vec2 trim=vec2(455.+seam*113.,305.+mod(p.y+4.48,1.96)*57.);
    vec3 binding=textureLod(apron,trim/vec2(textureSize(apron,0)),.55).rgb;
    color=binding*vec3(.82,.79,.76)+vec3(.018,.018,.027);
    pool*=.19;
    finish=.93;
   }else{
    float rim=smoothstep(.22,.58,seam);
    color*=.61+.39*rim;
    pool*=.45+.55*rim;
   }
   color+=streak(t-vec2(-14.3,.7),vec2(1.93,3.67))*vec3(.043,.022,.012);
   color*=1.-.37*streak(t-vec2(-6.73,4.37),vec2(1.42,.47));
   color*=1.-.48*streak(t-vec2(-3.34,-3.06),vec2(1.27,.89));
   color*=1.-.29*streak(t-vec2(-4.2,.19),vec2(.87,.56));
   color*=1.-.31*streak(t-vec2(-11.47,-3.12),vec2(2.12,1.14));
   color+=.047*(metal-vec3(.27));
  }else{
   float east=smoothstep(4.2,6.4,p.x);
   color=mix(color,metal*vec3(.47,.62,.73)+vec3(.022,.05,.084),east);
   color+=vec3(.31,.143,.034)*streak(t-vec2(10.,-10.3),vec2(1.59,2.37))*(.4+rough);
   color*=1.-.53*streak(p-vec2(.7,-15.),vec2(1.41,.74));
  }
  color*=1.-shelter_shadow(p-vec2(-6.76,.72),1.5,1.82);
  color*=1.-shelter_shadow(p-vec2(-11.54,-3.12),1.47,1.35);
  float noon=quay_orbit.x;
  vec3 cool=mix(vec3(.64,.73,.88),vec3(.99,1.01,1.07),noon);
  // Hold the amber pools around the lunch counter through the night.
  float neon=smoothstep(.17,.70,max(color.r,color.b)*.66+color.r*.44);
  color*=mix(cool,vec3(1.),.89*neon);
  float sky=skylight(world_pos);
  color+=sunbeam()*sky*(.062+.095*color);
  pool*=vec3(.58,.59,.62);
 }
 if(location==4) finish=mix(.98,finish,.64);
 if(rain && (location==1 || location==2 || location==3)){
  float exposed=1.;
  if(location==1 && p.x < -11.6 && p.y<2.15) exposed=0.;
  color+=rainfall(p,drizzle*exposed,false)*vec3(.20,.32,.36);
 }
 vec3 indirect=pool*(.16+.088*rough);
 ALBEDO=edge*(color+indirect)*finish*m+vec3(.012,.022,.036);
}
