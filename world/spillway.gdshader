shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform float phase = 0.;
varying vec2 floor_pos;
void vertex(){
 floor_pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
}
float grad2(vec2 p){
 vec3 v=fract(p.xyx*vec3(.1184,.1051,.1161));
 v+=dot(v,v.yzx+35.1);
 return fract((v.x+v.y)*v.z);
}
float current(vec2 p){
 vec2 id=floor(p);
 vec2 u=fract(p);
 u=u*u*(3.-2.*u);
 return mix(mix(grad2(id),grad2(id+vec2(1.,0.)),u.x),
            mix(grad2(id+vec2(0.,1.)),grad2(id+vec2(1.)),u.x),u.y);
}
void fragment(){
 vec2 p = floor(floor_pos * vec2(32.,54.)) / vec2(32.,54.);
 float t=phase;
 float z=(p.y-2.43)/4.16;
 float side=abs(p.x)/2.35;
 float lift=smoothstep(4.5,4.88,t);
 if(t<4.5 || side>1.07)discard;
 vec2 speed=vec2(.0,-t*4.31);
 vec2 flow=vec2(p.x,z)+speed;
 float swell=current(flow*vec2(1.76,1.24));
 float lane=current(flow*vec2(1.59,4.2))*.29-.149;
 float streak=current(flow*vec2(14.71,3.57)+.49*swell);
 float front=(t-5.85)*6.2-z+lane*.7;
 float fall=smoothstep(6.70,7.0,t)*(1.-z);
 float amp=smoothstep(-.09,.01,front)*(1.-fall);
 float curl=current(flow*vec2(3.98,16.14)+vec2(-3.*t,swell*1.4));
 float shimmer=current(flow*vec2(2.39,6.91));
 float margins=1.-smoothstep(.90,1.06,side-lane*.27);
 float rim=smoothstep(.87,.96,side)*step(.47,fract(z*6.+.1));
 float red= .5+.5*sin((t-4.5)*11.);
 float flash=(1.-amp)*lift*red;
 vec3 amber=mix(vec3(.85,.25,.054),vec3(1.,.66,.19),rim);
 vec3 surge=mix(vec3(.034,.20,.28),vec3(.05,.54,.61),.38*streak+.62*shimmer);
 float foam=smoothstep(.639,.87,.49*curl+.48*streak+lane*.47+.096*side+.094*swell);
 foam+=1.-smoothstep(.02,.19,abs(front));
 foam+=1.-smoothstep(.02,.21,z+lane*.49);
 surge=mix(surge,vec3(.70,.95,1.),min(1.,foam));
 ALBEDO=mix(amber,surge,amp);
 ALPHA=margins*min(1.,(rim*.85+.21*flash+.09*lift)*(1.-amp)+amp*(.70+.24*foam));
}
